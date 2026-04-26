class Account {
  final String id;
  String name;
  String type; // 'wallet', 'expenses', or 'others'
  double balance;
  DateTime lastUpdated;

  /// For `others` accounts only: debt / credit tracking (does not affect ledger [balance]).
  double iOweThem;
  double theyOweMe;
  /// Cash you are holding on someone else's behalf; moves with money in/out on this account's ledger.
  double holdingForThem;

  Account({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    DateTime? lastUpdated,
    this.iOweThem = 0,
    this.theyOweMe = 0,
    this.holdingForThem = 0,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'balance': balance,
        'lastUpdated': lastUpdated.toIso8601String(),
        'iOweThem': iOweThem,
        'theyOweMe': theyOweMe,
        'holdingForThem': holdingForThem,
      };

  factory Account.fromJson(Map<String, dynamic> j) {
    final id = j['id'] as String;
    final idMs = int.tryParse(id) ?? 0;
    final balance = (j['balance'] as num).toDouble();
    return Account(
      id: id,
      name: j['name'] as String,
      type: j['type'] as String,
      balance: balance,
      lastUpdated: j['lastUpdated'] != null
          ? DateTime.parse(j['lastUpdated'] as String)
          : DateTime.fromMillisecondsSinceEpoch(idMs),
      iOweThem: (j['iOweThem'] as num?)?.toDouble() ?? 0,
      theyOweMe: (j['theyOweMe'] as num?)?.toDouble() ?? 0,
      holdingForThem: (j['holdingForThem'] as num?)?.toDouble() ?? 0,
    );
  }
}

class Transaction {
  final String id;
  final String accountId;
  final String type; // 'in', 'out', 'transfer'
  final double amount;
  final String note;
  final DateTime date;
  final String? linkedAccountId;

  Transaction({
    required this.id,
    required this.accountId,
    required this.type,
    required this.amount,
    required this.note,
    required this.date,
    this.linkedAccountId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'accountId': accountId,
        'type': type,
        'amount': amount,
        'note': note,
        'date': date.toIso8601String(),
        'linkedAccountId': linkedAccountId,
      };

  factory Transaction.fromJson(Map<String, dynamic> j) => Transaction(
        id: j['id'] as String,
        accountId: j['accountId'] as String,
        type: j['type'] as String,
        amount: (j['amount'] as num).toDouble(),
        note: j['note'] as String,
        date: DateTime.parse(j['date'] as String),
        linkedAccountId: j['linkedAccountId'] as String?,
      );
}

/// Logged when debt fields (I owe / They owe) are edited from the debt sheet.
class DebtRecord {
  final String id;
  final String accountId;
  final DateTime date;
  final String note;
  /// `add`, `subtract`, or `set`
  final String mode;
  final double prevIOwe;
  final double prevTheyOwe;
  final double newIOwe;
  final double newTheyOwe;

  DebtRecord({
    required this.id,
    required this.accountId,
    required this.date,
    required this.note,
    required this.mode,
    required this.prevIOwe,
    required this.prevTheyOwe,
    required this.newIOwe,
    required this.newTheyOwe,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'accountId': accountId,
        'date': date.toIso8601String(),
        'note': note,
        'mode': mode,
        'prevIOwe': prevIOwe,
        'prevTheyOwe': prevTheyOwe,
        'newIOwe': newIOwe,
        'newTheyOwe': newTheyOwe,
      };

  factory DebtRecord.fromJson(Map<String, dynamic> j) => DebtRecord(
        id: j['id'] as String,
        accountId: j['accountId'] as String,
        date: DateTime.parse(j['date'] as String),
        note: j['note'] as String? ?? '',
        mode: j['mode'] as String? ?? 'set',
        prevIOwe: (j['prevIOwe'] as num?)?.toDouble() ?? 0,
        prevTheyOwe: (j['prevTheyOwe'] as num?)?.toDouble() ?? 0,
        newIOwe: (j['newIOwe'] as num?)?.toDouble() ?? 0,
        newTheyOwe: (j['newTheyOwe'] as num?)?.toDouble() ?? 0,
      );
}
