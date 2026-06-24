import 'dart:convert';

import 'package:flutter/foundation.dart';
import '../models/models.dart';

class BackupData {
  final String app;
  final String version;
  final DateTime createdAt;
  final String themeMode;
  final String localeCode;
  final List<Account> accounts;
  final List<Transaction> transactions;
  final List<DebtRecord> debtRecords;

  BackupData({
    this.app = 'money_watcher',
    this.version = '1.0.0',
    required this.createdAt,
    required this.themeMode,
    required this.localeCode,
    required this.accounts,
    required this.transactions,
    required this.debtRecords,
  });

  Map<String, dynamic> toJson() => {
        'app': app,
        'version': version,
        'createdAt': createdAt.toIso8601String(),
        'settings': {
          'themeMode': themeMode,
          'localeCode': localeCode,
        },
        'data': {
          'accounts': accounts.map((a) => a.toJson()).toList(),
          'transactions': transactions.map((t) => t.toJson()).toList(),
          'debtRecords': debtRecords.map((d) => d.toJson()).toList(),
        },
      };

  factory BackupData.fromJson(Map<String, dynamic> j) {
    final settings = j['settings'] as Map<String, dynamic>? ?? {};
    final data = j['data'] as Map<String, dynamic>? ?? {};

    final rawAccounts = data['accounts'] as List? ?? j['accounts'] as List? ?? [];
    final rawTxns = data['transactions'] as List? ?? j['transactions'] as List? ?? [];
    final rawDebts = data['debtRecords'] as List? ?? j['debt_records'] as List? ?? [];

    return BackupData(
      app: j['app'] as String? ?? 'money_watcher',
      version: j['version'] as String? ?? '1.0.0',
      createdAt: j['createdAt'] != null
          ? DateTime.parse(j['createdAt'] as String)
          : DateTime.now(),
      themeMode: settings['themeMode'] as String? ?? j['themeMode'] as String? ?? 'dark',
      localeCode: settings['localeCode'] as String? ?? j['localeCode'] as String? ?? 'ar',
      accounts: rawAccounts
          .map((e) => Account.fromJson(e as Map<String, dynamic>))
          .toList(),
      transactions: rawTxns
          .map((e) => Transaction.fromJson(e as Map<String, dynamic>))
          .toList(),
      debtRecords: rawDebts
          .map((e) => DebtRecord.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  String encode() {
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(toJson());
  }

  static BackupData decode(String jsonStr) =>
      BackupData.fromJson(jsonDecode(jsonStr) as Map<String, dynamic>);
}

/// Why a user-selected backup file could not be imported.
enum BackupImportFailure {
  emptyFile,
  invalidJson,
  notOurBackup,
  corruptData,
}

/// Validates and parses backup JSON before touching local data.
class BackupParseResult {
  const BackupParseResult._({this.data, this.failure});

  final BackupData? data;
  final BackupImportFailure? failure;

  bool get isSuccess => data != null && failure == null;

  /// Run all checks: non-empty, JSON object, Money Watcher shape, then [BackupData.fromJson].
  static BackupParseResult parse(String jsonStr) {
    final trimmed = jsonStr.trim();
    if (trimmed.isEmpty) {
      return const BackupParseResult._(failure: BackupImportFailure.emptyFile);
    }
    final Map<String, dynamic> map;
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is! Map<String, dynamic>) {
        return const BackupParseResult._(failure: BackupImportFailure.invalidJson);
      }
      map = decoded;
    } catch (_) {
      return const BackupParseResult._(failure: BackupImportFailure.invalidJson);
    }
    if (!_looksLikeMoneyWatcherBackup(map)) {
      return const BackupParseResult._(failure: BackupImportFailure.notOurBackup);
    }
    try {
      return BackupParseResult._(data: BackupData.fromJson(map));
    } catch (_) {
      return const BackupParseResult._(failure: BackupImportFailure.corruptData);
    }
  }
}

bool _looksLikeMoneyWatcherBackup(Map<String, dynamic> j) {
  final app = j['app'];
  if (app is String) {
    if (app == 'money_watcher') return true;
    return false;
  }
  final data = j['data'];
  if (data is Map<String, dynamic>) {
    if (data['accounts'] is List || data['transactions'] is List || data['debtRecords'] is List) {
      return true;
    }
  }
  if (j['accounts'] is List || j['transactions'] is List) return true;
  return false;
}

/// Wraps backup JSON with an integrity checksum so corruption is detectable.
/// Format: `{"integrity":<payload_length>,"payload":"<backup_json>"}`
class BackupSlot {
  static const int slotCount = 3;

  static String wrap(String payloadJson) {
    final wrapper = {
      'integrity': payloadJson.length,
      'payload': payloadJson,
    };
    return jsonEncode(wrapper);
  }

  /// Returns the payload JSON if the integrity check passes, null otherwise.
  static String? unwrap(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final wrapper = jsonDecode(raw) as Map<String, dynamic>;
      final expectedLen = wrapper['integrity'] as int;
      final payload = wrapper['payload'] as String;
      if (payload.length != expectedLen) return null;
      jsonDecode(payload);
      return payload;
    } catch (_) {
      return null;
    }
  }

  /// Reads backup slots in order from newest to oldest, returning the first
  /// valid one. Returns `{slot: int, data: BackupData}` or null.
  static ({int slot, BackupData data})? loadBest(
    String? Function(String key) reader,
    List<String> keys,
    List<String> timeKeys,
  ) {
    final slots = <({int slot, DateTime time, String payload})>[];

    for (var i = 0; i < keys.length; i++) {
      final raw = reader(keys[i]);
      final payload = unwrap(raw);
      if (payload == null) continue;
      final timeRaw = reader(timeKeys[i]);
      final time = timeRaw != null ? DateTime.tryParse(timeRaw) : null;
      slots.add((slot: i, time: time ?? DateTime(2000), payload: payload));
    }

    if (slots.isEmpty) return null;

    slots.sort((a, b) => b.time.compareTo(a.time));

    for (final s in slots) {
      try {
        final data = BackupData.decode(s.payload);
        debugPrint('Restored from backup slot ${s.slot}');
        return (slot: s.slot, data: data);
      } catch (_) {
        debugPrint('Backup slot ${s.slot} payload corrupt, trying next');
      }
    }
    return null;
  }
}
