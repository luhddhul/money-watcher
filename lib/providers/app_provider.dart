import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../services/backup_service.dart';

class AppProvider extends ChangeNotifier {
  static const _prefTheme = 'theme_mode';
  static const _prefLocale = 'locale_code';
  static const _prefLastExportTime = 'last_export_time';
  static const _prefNextSlot = 'backup_next_slot';

  static List<String> get _slotKeys =>
      List.generate(BackupSlot.slotCount, (i) => 'auto_backup_slot_$i');
  static List<String> get _slotTimeKeys =>
      List.generate(BackupSlot.slotCount, (i) => 'auto_backup_slot_${i}_time');

  List<Account> accounts = [];
  List<Transaction> transactions = [];
  List<DebtRecord> debtRecords = [];
  ThemeMode _themeMode = ThemeMode.dark;
  ThemeMode get themeMode => _themeMode;
  Locale _locale = const Locale('ar');
  Locale get locale => _locale;

  bool _isOnline = true;
  bool get isOnline => _isOnline;

  DateTime? _lastAutoBackupTime;
  DateTime? get lastAutoBackupTime => _lastAutoBackupTime;

  DateTime? _lastExportTime;
  DateTime? get lastExportTime => _lastExportTime;

  bool _pendingOnlineNotification = false;
  bool get pendingOnlineNotification => _pendingOnlineNotification;

  bool get hasPendingBackup =>
      _lastAutoBackupTime != null &&
      (_lastExportTime == null || _lastAutoBackupTime!.isAfter(_lastExportTime!));

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;

  int _nextSlot = 0;

  void clearOnlineNotification() {
    _pendingOnlineNotification = false;
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final themeStr = prefs.getString(_prefTheme);
    _themeMode = themeStr == 'light' ? ThemeMode.light : ThemeMode.dark;
    final locCode = prefs.getString(_prefLocale);
    _locale = locCode == 'en' ? const Locale('en') : const Locale('ar');
    final accData = prefs.getString('accounts');
    final txnData = prefs.getString('transactions');
    final debtData = prefs.getString('debt_records');
    if (accData != null) {
      accounts = (jsonDecode(accData) as List).map((e) => Account.fromJson(e as Map<String, dynamic>)).toList();
    }
    if (txnData != null) {
      transactions = (jsonDecode(txnData) as List).map((e) => Transaction.fromJson(e as Map<String, dynamic>)).toList();
    }
    if (debtData != null) {
      debtRecords =
          (jsonDecode(debtData) as List).map((e) => DebtRecord.fromJson(e as Map<String, dynamic>)).toList();
    }
    var migrated = false;
    for (final a in accounts) {
      if (a.type == 'own') {
        a.type = 'expenses';
        migrated = true;
      }
    }
    for (final a in accounts) {
      if (a.type == 'others') {
        final hasBreakdown = a.iOweThem != 0 || a.theyOweMe != 0 || a.holdingForThem != 0;
        if (!hasBreakdown && a.balance != 0) {
          a.holdingForThem = a.balance;
          migrated = true;
        }
      }
    }
    for (final a in accounts) {
      final forAcc = transactions.where((t) => t.accountId == a.id);
      if (forAcc.isEmpty) continue;
      final latestTxn = forAcc.map((t) => t.date).reduce((u, v) => u.isAfter(v) ? u : v);
      if (latestTxn.isAfter(a.lastUpdated)) {
        a.lastUpdated = latestTxn;
        migrated = true;
      }
    }

    final bestSlot = BackupSlot.loadBest(
      (key) => prefs.getString(key),
      _slotKeys,
      _slotTimeKeys,
    );
    if (bestSlot != null) {
      final timeStr = prefs.getString(_slotTimeKeys[bestSlot.slot]);
      _lastAutoBackupTime = timeStr != null ? DateTime.tryParse(timeStr) : null;
    }

    _nextSlot = prefs.getInt(_prefNextSlot) ?? 0;

    final lastExportTimeStr = prefs.getString(_prefLastExportTime);
    if (lastExportTimeStr != null) {
      _lastExportTime = DateTime.tryParse(lastExportTimeStr);
    }

    if (migrated) {
      await _save();
    }

    _initConnectivity();
    notifyListeners();
  }

  Future<void> _initConnectivity() async {
    try {
      final results = await Connectivity().checkConnectivity();
      _isOnline = results.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      _isOnline = true;
    }
    _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
      final nowOnline = results.any((r) => r != ConnectivityResult.none);
      final wasOffline = !_isOnline;
      _isOnline = nowOnline;
      if (wasOffline && nowOnline && hasPendingBackup) {
        _pendingOnlineNotification = true;
      }
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    super.dispose();
  }

  Future<void> toggleTheme() async {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefTheme, _themeMode == ThemeMode.light ? 'light' : 'dark');
    notifyListeners();
  }

  Future<void> toggleLocale() async {
    _locale = _locale.languageCode == 'ar' ? const Locale('en') : const Locale('ar');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefLocale, _locale.languageCode);
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('accounts', jsonEncode(accounts.map((e) => e.toJson()).toList()));
    await prefs.setString('transactions', jsonEncode(transactions.map((e) => e.toJson()).toList()));
    await prefs.setString('debt_records', jsonEncode(debtRecords.map((e) => e.toJson()).toList()));
    await _autoBackup(prefs);
  }

  Future<void> _autoBackup(SharedPreferences prefs) async {
    final backup = BackupData(
      createdAt: DateTime.now(),
      themeMode: _themeMode == ThemeMode.light ? 'light' : 'dark',
      localeCode: _locale.languageCode,
      accounts: accounts,
      transactions: transactions,
      debtRecords: debtRecords,
    );
    final payloadJson = backup.encode();
    final wrapped = BackupSlot.wrap(payloadJson);
    final slot = _nextSlot % BackupSlot.slotCount;

    _lastAutoBackupTime = DateTime.now();
    final timeStr = _lastAutoBackupTime!.toIso8601String();

    await prefs.setString(_slotKeys[slot], wrapped);
    await prefs.setString(_slotTimeKeys[slot], timeStr);

    _nextSlot = (slot + 1) % BackupSlot.slotCount;
    await prefs.setInt(_prefNextSlot, _nextSlot);
  }

  String generateBackupJson() {
    return BackupData(
      createdAt: DateTime.now(),
      themeMode: _themeMode == ThemeMode.light ? 'light' : 'dark',
      localeCode: _locale.languageCode,
      accounts: accounts,
      transactions: transactions,
      debtRecords: debtRecords,
    ).encode();
  }

  /// Returns `null` on success, or a [BackupImportFailure] if the file was not applied.
  Future<BackupImportFailure?> importBackup(String jsonStr) async {
    final parsed = BackupParseResult.parse(jsonStr);
    if (!parsed.isSuccess) return parsed.failure;
    final data = parsed.data!;
    accounts = data.accounts;
    transactions = data.transactions;
    debtRecords = data.debtRecords;
    _themeMode = data.themeMode == 'light' ? ThemeMode.light : ThemeMode.dark;
    _locale = data.localeCode == 'en' ? const Locale('en') : const Locale('ar');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefTheme, data.themeMode);
    await prefs.setString(_prefLocale, data.localeCode);
    await _save();
    notifyListeners();
    return null;
  }

  Future<void> markBackupExported() async {
    final prefs = await SharedPreferences.getInstance();
    _lastExportTime = DateTime.now();
    await prefs.setString(_prefLastExportTime, _lastExportTime!.toIso8601String());
    notifyListeners();
  }

  double get availableMoney => accounts.where((a) => a.type == 'wallet').fold(0.0, (s, a) => s + a.balance);

  /// Cash held for others (excludes debt fields — not part of "money in hand" vs debt).
  double get othersHoldingsTotal =>
      accounts.where((a) => a.type == 'others').fold(0.0, (s, a) => s + a.holdingForThem);

  double get totalIOweThem =>
      accounts.where((a) => a.type == 'others').fold(0.0, (s, a) => s + a.iOweThem);

  double get totalTheyOweMe =>
      accounts.where((a) => a.type == 'others').fold(0.0, (s, a) => s + a.theyOweMe);

  double get expensesTotal => accounts.where((a) => a.type == 'expenses').fold(0.0, (s, a) => s + a.balance);
  double get surplusesDeficits => availableMoney - othersHoldingsTotal;
  double get totalSurplusesDeficits => surplusesDeficits - expensesTotal;

  List<Transaction> get recentTransactions {
    final sorted = [...transactions]..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(20).toList();
  }

  List<Transaction> transactionsForAccount(String accountId) {
    final list = transactions.where((t) => t.accountId == accountId).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<DebtRecord> get recentDebtRecords {
    final sorted = [...debtRecords]..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(20).toList();
  }

  List<DebtRecord> debtRecordsForAccount(String accountId) {
    final list = debtRecords.where((d) => d.accountId == accountId).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<void> addDebtRecord(DebtRecord r) async {
    debtRecords.add(r);
    _bumpAccount(r.accountId);
    await _save();
    notifyListeners();
  }

  Future<void> deleteDebtRecord(String id) async {
    debtRecords.removeWhere((d) => d.id == id);
    await _save();
    notifyListeners();
  }

  void _bumpAccount(String accountId) {
    for (final a in accounts) {
      if (a.id == accountId) {
        a.lastUpdated = DateTime.now();
        return;
      }
    }
  }

  /// For `others` accounts, cash in/out on the ledger moves what you are holding for them.
  void _adjustOthersHoldingForCash(Account acc, double delta) {
    if (acc.type != 'others') return;
    acc.holdingForThem = math.max(0.0, acc.holdingForThem + delta);
  }

  Future<void> addAccount(String name, String type, double openingBalance) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final acc = Account(
      id: id,
      name: name,
      type: type,
      balance: openingBalance,
      holdingForThem: type == 'others' && openingBalance != 0 ? openingBalance : 0,
    );
    accounts.add(acc);
    if (openingBalance != 0) {
      transactions.add(Transaction(
        id: '$id-ob',
        accountId: id,
        type: 'in',
        amount: openingBalance,
        note: 'Opening Balance',
        date: DateTime.now(),
      ));
    }
    _bumpAccount(id);
    await _save();
    notifyListeners();
  }

  Future<void> renameAccount(String accountId, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    final acc = accounts.firstWhere((a) => a.id == accountId);
    acc.name = trimmed;
    _bumpAccount(accountId);
    await _save();
    notifyListeners();
  }

  Future<void> deleteAccount(String accountId) async {
    accounts.removeWhere((a) => a.id == accountId);
    transactions.removeWhere((t) => t.accountId == accountId || t.linkedAccountId == accountId);
    debtRecords.removeWhere((d) => d.accountId == accountId);
    await _save();
    notifyListeners();
  }

  Future<void> addTransaction(String accountId, String type, double amount, String note, {String? transferToId}) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final acc = accounts.firstWhere((a) => a.id == accountId);
    final noteTrim = note.trim();

    if (type == 'in') {
      acc.balance += amount;
      _adjustOthersHoldingForCash(acc, amount);
      transactions.add(Transaction(
        id: id,
        accountId: accountId,
        type: 'in',
        amount: amount,
        note: noteTrim.isEmpty ? 'Money In' : noteTrim,
        date: DateTime.now(),
      ));
      _bumpAccount(accountId);
    } else if (type == 'out') {
      acc.balance -= amount;
      _adjustOthersHoldingForCash(acc, -amount);
      transactions.add(Transaction(
        id: id,
        accountId: accountId,
        type: 'out',
        amount: amount,
        note: noteTrim.isEmpty ? 'Money Out' : noteTrim,
        date: DateTime.now(),
      ));
      _bumpAccount(accountId);
    } else if (type == 'transfer' && transferToId != null) {
      final toAcc = accounts.firstWhere((a) => a.id == transferToId);
      acc.balance -= amount;
      toAcc.balance += amount;
      _adjustOthersHoldingForCash(acc, -amount);
      _adjustOthersHoldingForCash(toAcc, amount);
      final outNote = noteTrim.isNotEmpty ? noteTrim : 'Transfer to ${toAcc.name}';
      final inNote = noteTrim.isNotEmpty ? noteTrim : 'Transfer from ${acc.name}';
      transactions.add(Transaction(
        id: '$id-a',
        accountId: accountId,
        type: 'transfer',
        amount: amount,
        note: outNote,
        date: DateTime.now(),
        linkedAccountId: transferToId,
      ));
      transactions.add(Transaction(
        id: '$id-b',
        accountId: transferToId,
        type: 'in',
        amount: amount,
        note: inNote,
        date: DateTime.now(),
        linkedAccountId: accountId,
      ));
      _bumpAccount(accountId);
      _bumpAccount(transferToId);
    }
    await _save();
    notifyListeners();
  }

  Future<void> resetAccountBalance(String accountId, double newBalance) async {
    final acc = accounts.firstWhere((a) => a.id == accountId);
    final delta = newBalance - acc.balance;
    if (delta == 0) return;
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    if (delta > 0) {
      acc.balance += delta;
      _adjustOthersHoldingForCash(acc, delta);
      transactions.add(Transaction(
        id: id,
        accountId: accountId,
        type: 'in',
        amount: delta,
        note: 'Balance reset',
        date: DateTime.now(),
      ));
    } else {
      final out = -delta;
      acc.balance -= out;
      _adjustOthersHoldingForCash(acc, -out);
      transactions.add(Transaction(
        id: id,
        accountId: accountId,
        type: 'out',
        amount: out,
        note: 'Balance reset',
        date: DateTime.now(),
      ));
    }
    _bumpAccount(accountId);
    await _save();
    notifyListeners();
  }

  Future<void> updateOthersBreakdown(
    String accountId, {
    required double iOweThem,
    required double theyOweMe,
    required double holdingForThem,
  }) async {
    final acc = accounts.firstWhere((a) => a.id == accountId);
    if (acc.type != 'others') return;
    acc.iOweThem = iOweThem;
    acc.theyOweMe = theyOweMe;
    acc.holdingForThem = holdingForThem;
    _bumpAccount(accountId);
    await _save();
    notifyListeners();
  }

  Future<void> resetOthersDebt(String accountId) async {
    final acc = accounts.firstWhere((a) => a.id == accountId);
    if (acc.type != 'others') return;
    acc.iOweThem = 0;
    acc.theyOweMe = 0;
    _bumpAccount(accountId);
    await _save();
    notifyListeners();
  }

  Transaction? _txnById(String id) {
    for (final t in transactions) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Transfer legs use ids `"{base}-a"` (outgoing) and `"{base}-b"` (incoming).
  String? _transferSiblingId(String txnId) {
    final m = RegExp(r'^(.+)-([ab])$').firstMatch(txnId);
    if (m == null) return null;
    final base = m.group(1)!;
    return m.group(2) == 'a' ? '$base-b' : '$base-a';
  }

  Future<void> deleteTransaction(String txnId) async {
    final txn = transactions.firstWhere((t) => t.id == txnId);
    final siblingId = _transferSiblingId(txnId);
    final siblingTxn = siblingId != null ? _txnById(siblingId) : null;

    if (siblingTxn != null && txn.linkedAccountId != null && siblingTxn.linkedAccountId != null) {
      if (txn.type == 'transfer' && siblingTxn.type == 'in') {
        final fromAcc = accounts.firstWhere((a) => a.id == txn.accountId);
        final toAcc = accounts.firstWhere((a) => a.id == siblingTxn.accountId);
        fromAcc.balance += txn.amount;
        toAcc.balance -= siblingTxn.amount;
        _adjustOthersHoldingForCash(fromAcc, txn.amount);
        _adjustOthersHoldingForCash(toAcc, -siblingTxn.amount);
        _bumpAccount(fromAcc.id);
        _bumpAccount(toAcc.id);
      } else if (txn.type == 'in' && siblingTxn.type == 'transfer') {
        final toAcc = accounts.firstWhere((a) => a.id == txn.accountId);
        final fromAcc = accounts.firstWhere((a) => a.id == siblingTxn.accountId);
        toAcc.balance -= txn.amount;
        fromAcc.balance += siblingTxn.amount;
        _adjustOthersHoldingForCash(toAcc, -txn.amount);
        _adjustOthersHoldingForCash(fromAcc, siblingTxn.amount);
        _bumpAccount(toAcc.id);
        _bumpAccount(fromAcc.id);
      }
      transactions.removeWhere((t) => t.id == txnId || t.id == siblingId);
      await _save();
      notifyListeners();
      return;
    }

    final acc = accounts.firstWhere((a) => a.id == txn.accountId);
    if (txn.type == 'in') {
      acc.balance -= txn.amount;
      _adjustOthersHoldingForCash(acc, -txn.amount);
    } else if (txn.type == 'out') {
      acc.balance += txn.amount;
      _adjustOthersHoldingForCash(acc, txn.amount);
    } else if (txn.type == 'transfer') {
      acc.balance += txn.amount;
      _adjustOthersHoldingForCash(acc, txn.amount);
      if (siblingTxn == null) {
        final linked = transactions.where((t) => t.linkedAccountId == acc.id && t.id != txn.id).toList();
        if (linked.isNotEmpty) {
          final linkedTxn = linked.first;
          final linkedAcc = accounts.firstWhere((a) => a.id == linkedTxn.accountId);
          linkedAcc.balance -= txn.amount;
          _adjustOthersHoldingForCash(linkedAcc, -txn.amount);
          _bumpAccount(linkedAcc.id);
          transactions.removeWhere((t) => t.id == linkedTxn.id);
        }
      }
    }
    _bumpAccount(acc.id);

    transactions.removeWhere((t) => t.id == txnId);
    await _save();
    notifyListeners();
  }
}
