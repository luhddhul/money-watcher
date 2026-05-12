// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Money Watcher';

  @override
  String get lightModeTooltip => 'Light mode';

  @override
  String get darkModeTooltip => 'Dark mode';

  @override
  String get switchToEnglishTooltip => 'English';

  @override
  String get switchToArabicTooltip => 'العربية';

  @override
  String get navOverview => 'Overview';

  @override
  String get navAccounts => 'Accounts';

  @override
  String get surplusesDeficitsTitle => 'SURPLUSES / DEFICITS';

  @override
  String get availableMoney => 'Available Money';

  @override
  String get othersHoldings => 'Held for others';

  @override
  String get totalIOweThem => 'Total I owe (others)';

  @override
  String get totalTheyOweMe => 'Total owed to me (others)';

  @override
  String get othersIOwe => 'I owe them';

  @override
  String get othersTheyOwe => 'They owe me';

  @override
  String get othersHolding => 'I\'m holding for them';

  @override
  String get resetBalanceTooltip => 'Reset balance';

  @override
  String get debtButton => 'Debt';

  @override
  String get debtSheetTitle => 'Debt';

  @override
  String get debtModeAddTooltip => 'Add to current amounts';

  @override
  String get debtModeSubtractTooltip => 'Subtract from current amounts';

  @override
  String get newTransactionTooltip => 'Record transaction';

  @override
  String get resetBalanceTitle => 'Reset account balance';

  @override
  String get resetBalanceHint => 'New balance';

  @override
  String get resetBalanceApply => 'Apply';

  @override
  String get balanceAdjustment => 'Balance reset';

  @override
  String get myExpenses => 'My Expenses';

  @override
  String get totalSurplusesDeficits => 'Total Surpluses / Deficits';

  @override
  String get recentTransactions => 'Recent Transactions';

  @override
  String get debtRecordsTab => 'Debt records';

  @override
  String get transactionRecordsTab => 'Transaction records';

  @override
  String get noDebtRecordsYet => 'No debt records yet';

  @override
  String get debtRecordUntitled => 'Debt update';

  @override
  String get debtRecordModeAdd => 'Add';

  @override
  String get debtRecordModeSubtract => 'Subtract';

  @override
  String get debtRecordModeSet => 'Set';

  @override
  String get debtRecordDetailTitle => 'Debt record';

  @override
  String get debtRecordFieldMode => 'Change type';

  @override
  String get debtRecordFieldIOwe => 'I owe them';

  @override
  String get debtRecordFieldTheyOwe => 'They owe me';

  @override
  String debtRecordArrow(String from, String to) {
    return '$from → $to';
  }

  @override
  String get deleteDebtRecordTitle => 'Delete debt record';

  @override
  String get deleteDebtRecordBody =>
      'Remove this record from the log? Account balances will not change.';

  @override
  String get noTransactionsYet => 'No transactions yet';

  @override
  String get validationAccountNameRequired => 'Enter an account name';

  @override
  String get validationOpeningBalanceInvalid =>
      'Enter a valid number for opening balance';

  @override
  String get validationAmountRequired => 'Enter an amount';

  @override
  String get validationAmountPositive => 'Amount must be greater than zero';

  @override
  String get validationNumberInvalid => 'Enter a valid number';

  @override
  String get validationTransferNeedsAccount =>
      'Add another account before transferring';

  @override
  String get myAccounts => 'My Accounts';

  @override
  String get newButton => 'New';

  @override
  String get searchAccountsHint => 'Search accounts';

  @override
  String get noAccountsYet => 'No accounts yet. Add one!';

  @override
  String get noAccounts => 'No accounts';

  @override
  String noAccountsMatch(String query) {
    return 'No accounts match \"$query\"';
  }

  @override
  String transactionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return '$_temp0';
  }

  @override
  String get badgeWallet => 'Wallet';

  @override
  String get badgeMyExpenses => 'My Expenses';

  @override
  String get badgeOthers => 'Others';

  @override
  String get accountTypeWallet => 'Wallet';

  @override
  String get accountTypeMyExpenses => 'My Expenses';

  @override
  String get accountTypeOthersMoney => 'Others Money';

  @override
  String txnCountShort(int count) {
    return '$count txns';
  }

  @override
  String get renameAccountMenu => 'Rename account';

  @override
  String get renameAccountTitle => 'Rename account';

  @override
  String get deleteAccountMenu => 'Delete Account';

  @override
  String get deleteAccountTitle => 'Delete Account';

  @override
  String get deleteAccountBody =>
      'This will delete all transactions too. Continue?';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get deleteTransactionTitle => 'Delete Transaction';

  @override
  String get deleteTransactionBody => 'Are you sure?';

  @override
  String get newAccountTitle => 'New Account';

  @override
  String get accountNameHint => 'Account Name';

  @override
  String get typeWallet => 'Wallet';

  @override
  String get typeMyExpenses => 'My Expenses';

  @override
  String get typeOthersMoney => 'Others Money';

  @override
  String get openingBalanceHint => 'Opening Balance';

  @override
  String get create => 'Create';

  @override
  String newTransactionTitle(String name) {
    return 'New Transaction — $name';
  }

  @override
  String get amountHint => 'Amount';

  @override
  String get noteOptionalHint => 'Note (optional)';

  @override
  String get transferToHint => 'Transfer To';

  @override
  String get add => 'Add';

  @override
  String get txnIn => 'In';

  @override
  String get txnOut => 'Out';

  @override
  String get txnTransfer => 'Transfer';

  @override
  String get detailMoneyIn => 'Money in';

  @override
  String get detailMoneyOut => 'Money out';

  @override
  String get detailTransfer => 'Transfer';

  @override
  String get noteLabel => 'Note';

  @override
  String get noNoteAdded => 'No note added';

  @override
  String get fieldAccount => 'Account';

  @override
  String get fieldDate => 'Date';

  @override
  String get fieldTo => 'To';

  @override
  String get fieldFrom => 'From';

  @override
  String get fieldLinkedAccount => 'Linked account';

  @override
  String get openingBalance => 'Opening Balance';

  @override
  String get moneyIn => 'Money In';

  @override
  String get moneyOut => 'Money Out';

  @override
  String transferToName(String name) {
    return 'Transfer to $name';
  }

  @override
  String transferFromName(String name) {
    return 'Transfer from $name';
  }

  @override
  String get backupTitle => 'Backup & Sync';

  @override
  String get backupOnline => 'Online';

  @override
  String get backupOffline => 'Offline';

  @override
  String get backupOfflineBanner =>
      'You\'re offline — changes are saved locally';

  @override
  String get backupOnlineBanner =>
      'You\'re back online! Export your backup to keep it safe.';

  @override
  String get backupLastAutoBackup => 'Last auto-save';

  @override
  String get backupLastExport => 'Last export';

  @override
  String get backupNever => 'Never';

  @override
  String get backupJustNow => 'Just now';

  @override
  String backupMinutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String backupHoursAgo(int count) {
    return '${count}h ago';
  }

  @override
  String backupDaysAgo(int count) {
    return '${count}d ago';
  }

  @override
  String get backupExport => 'Export Backup';

  @override
  String get backupImport => 'Import Backup';

  @override
  String get backupPending => 'Changes pending export';

  @override
  String get backupUpToDate => 'Backup up to date';

  @override
  String get backupExportSuccess => 'Backup exported successfully';

  @override
  String backupImportSuccess(int accounts, int transactions) {
    return 'Backup imported successfully — $accounts accounts, $transactions transactions restored';
  }

  @override
  String get backupImportError => 'Failed to import backup: invalid file';

  @override
  String get backupImportErrorEmpty => 'This file is empty.';

  @override
  String get backupImportErrorInvalidJson => 'This file is not valid JSON.';

  @override
  String get backupImportErrorNotOurFile =>
      'This file is not a Money Watcher backup.';

  @override
  String get backupImportErrorCorrupt =>
      'This backup looks damaged or incomplete.';

  @override
  String get backupImportWarningTitle => 'Import Backup';

  @override
  String get backupImportWarningBody =>
      'This will replace ALL current data. Are you sure?';

  @override
  String get backupImportConfirm => 'Import';

  @override
  String get backupTooltip => 'Backup & Sync';

  @override
  String get backupSlotInfo => '3 rotating backup slots with integrity checks';

  @override
  String get backupShare => 'Share Backup';

  @override
  String get backupShareSuccess => 'Backup shared successfully';

  @override
  String backupRestoredFromSlot(int slot) {
    return 'Restored from backup slot $slot';
  }
}
