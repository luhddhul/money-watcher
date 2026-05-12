import 'dart:convert';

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
