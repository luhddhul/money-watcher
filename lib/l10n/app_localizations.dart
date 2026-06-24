import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Money Watcher'**
  String get appTitle;

  /// No description provided for @lightModeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Light mode'**
  String get lightModeTooltip;

  /// No description provided for @darkModeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get darkModeTooltip;

  /// No description provided for @switchToEnglishTooltip.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get switchToEnglishTooltip;

  /// No description provided for @switchToArabicTooltip.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get switchToArabicTooltip;

  /// No description provided for @navOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get navOverview;

  /// No description provided for @navAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get navAccounts;

  /// No description provided for @surplusesDeficitsTitle.
  ///
  /// In en, this message translates to:
  /// **'SURPLUSES / DEFICITS'**
  String get surplusesDeficitsTitle;

  /// No description provided for @availableMoney.
  ///
  /// In en, this message translates to:
  /// **'Available Money'**
  String get availableMoney;

  /// No description provided for @othersHoldings.
  ///
  /// In en, this message translates to:
  /// **'Held for others'**
  String get othersHoldings;

  /// No description provided for @totalIOweThem.
  ///
  /// In en, this message translates to:
  /// **'Total I owe (others)'**
  String get totalIOweThem;

  /// No description provided for @totalTheyOweMe.
  ///
  /// In en, this message translates to:
  /// **'Total owed to me (others)'**
  String get totalTheyOweMe;

  /// No description provided for @othersIOwe.
  ///
  /// In en, this message translates to:
  /// **'I owe them'**
  String get othersIOwe;

  /// No description provided for @othersTheyOwe.
  ///
  /// In en, this message translates to:
  /// **'They owe me'**
  String get othersTheyOwe;

  /// No description provided for @othersHolding.
  ///
  /// In en, this message translates to:
  /// **'I\'m holding for them'**
  String get othersHolding;

  /// No description provided for @resetBalanceTooltip.
  ///
  /// In en, this message translates to:
  /// **'Reset balance'**
  String get resetBalanceTooltip;

  /// No description provided for @debtButton.
  ///
  /// In en, this message translates to:
  /// **'Debt'**
  String get debtButton;

  /// No description provided for @debtSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Debt'**
  String get debtSheetTitle;

  /// No description provided for @debtModeAddTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add to current amounts'**
  String get debtModeAddTooltip;

  /// No description provided for @debtModeSubtractTooltip.
  ///
  /// In en, this message translates to:
  /// **'Subtract from current amounts'**
  String get debtModeSubtractTooltip;

  /// No description provided for @newTransactionTooltip.
  ///
  /// In en, this message translates to:
  /// **'Record transaction'**
  String get newTransactionTooltip;

  /// No description provided for @resetBalanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset account balance'**
  String get resetBalanceTitle;

  /// No description provided for @resetBalanceHint.
  ///
  /// In en, this message translates to:
  /// **'New balance'**
  String get resetBalanceHint;

  /// No description provided for @resetBalanceApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get resetBalanceApply;

  /// No description provided for @balanceAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Balance reset'**
  String get balanceAdjustment;

  /// No description provided for @myExpenses.
  ///
  /// In en, this message translates to:
  /// **'My Expenses'**
  String get myExpenses;

  /// No description provided for @totalSurplusesDeficits.
  ///
  /// In en, this message translates to:
  /// **'Total Surpluses / Deficits'**
  String get totalSurplusesDeficits;

  /// No description provided for @recentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent Transactions'**
  String get recentTransactions;

  /// No description provided for @debtRecordsTab.
  ///
  /// In en, this message translates to:
  /// **'Debt records'**
  String get debtRecordsTab;

  /// No description provided for @transactionRecordsTab.
  ///
  /// In en, this message translates to:
  /// **'Transaction records'**
  String get transactionRecordsTab;

  /// No description provided for @noDebtRecordsYet.
  ///
  /// In en, this message translates to:
  /// **'No debt records yet'**
  String get noDebtRecordsYet;

  /// No description provided for @debtRecordUntitled.
  ///
  /// In en, this message translates to:
  /// **'Debt update'**
  String get debtRecordUntitled;

  /// No description provided for @debtRecordModeAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get debtRecordModeAdd;

  /// No description provided for @debtRecordModeSubtract.
  ///
  /// In en, this message translates to:
  /// **'Subtract'**
  String get debtRecordModeSubtract;

  /// No description provided for @debtRecordModeSet.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get debtRecordModeSet;

  /// No description provided for @debtRecordDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Debt record'**
  String get debtRecordDetailTitle;

  /// No description provided for @debtRecordFieldMode.
  ///
  /// In en, this message translates to:
  /// **'Change type'**
  String get debtRecordFieldMode;

  /// No description provided for @debtRecordFieldIOwe.
  ///
  /// In en, this message translates to:
  /// **'I owe them'**
  String get debtRecordFieldIOwe;

  /// No description provided for @debtRecordFieldTheyOwe.
  ///
  /// In en, this message translates to:
  /// **'They owe me'**
  String get debtRecordFieldTheyOwe;

  /// No description provided for @debtRecordArrow.
  ///
  /// In en, this message translates to:
  /// **'{from} → {to}'**
  String debtRecordArrow(String from, String to);

  /// No description provided for @deleteDebtRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete debt record'**
  String get deleteDebtRecordTitle;

  /// No description provided for @deleteDebtRecordBody.
  ///
  /// In en, this message translates to:
  /// **'Remove this record from the log? Account balances will not change.'**
  String get deleteDebtRecordBody;

  /// No description provided for @noTransactionsYet.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get noTransactionsYet;

  /// No description provided for @validationAccountNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an account name'**
  String get validationAccountNameRequired;

  /// No description provided for @validationOpeningBalanceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number for opening balance'**
  String get validationOpeningBalanceInvalid;

  /// No description provided for @validationAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount'**
  String get validationAmountRequired;

  /// No description provided for @validationAmountPositive.
  ///
  /// In en, this message translates to:
  /// **'Amount must be greater than zero'**
  String get validationAmountPositive;

  /// No description provided for @validationNumberInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get validationNumberInvalid;

  /// No description provided for @validationTransferNeedsAccount.
  ///
  /// In en, this message translates to:
  /// **'Add another account before transferring'**
  String get validationTransferNeedsAccount;

  /// No description provided for @myAccounts.
  ///
  /// In en, this message translates to:
  /// **'My Accounts'**
  String get myAccounts;

  /// No description provided for @newButton.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newButton;

  /// No description provided for @searchAccountsHint.
  ///
  /// In en, this message translates to:
  /// **'Search accounts'**
  String get searchAccountsHint;

  /// No description provided for @noAccountsYet.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet. Add one!'**
  String get noAccountsYet;

  /// No description provided for @noAccounts.
  ///
  /// In en, this message translates to:
  /// **'No accounts'**
  String get noAccounts;

  /// No description provided for @noAccountsMatch.
  ///
  /// In en, this message translates to:
  /// **'No accounts match \"{query}\"'**
  String noAccountsMatch(String query);

  /// No description provided for @transactionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction} other{{count} transactions}}'**
  String transactionCount(int count);

  /// No description provided for @badgeWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get badgeWallet;

  /// No description provided for @badgeMyExpenses.
  ///
  /// In en, this message translates to:
  /// **'My Expenses'**
  String get badgeMyExpenses;

  /// No description provided for @badgeOthers.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get badgeOthers;

  /// No description provided for @accountTypeWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get accountTypeWallet;

  /// No description provided for @accountTypeMyExpenses.
  ///
  /// In en, this message translates to:
  /// **'My Expenses'**
  String get accountTypeMyExpenses;

  /// No description provided for @accountTypeOthersMoney.
  ///
  /// In en, this message translates to:
  /// **'Others Money'**
  String get accountTypeOthersMoney;

  /// No description provided for @txnCountShort.
  ///
  /// In en, this message translates to:
  /// **'{count} txns'**
  String txnCountShort(int count);

  /// No description provided for @renameAccountMenu.
  ///
  /// In en, this message translates to:
  /// **'Rename account'**
  String get renameAccountMenu;

  /// No description provided for @renameAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename account'**
  String get renameAccountTitle;

  /// No description provided for @deleteAccountMenu.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccountMenu;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'This will delete all transactions too. Continue?'**
  String get deleteAccountBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Transaction'**
  String get deleteTransactionTitle;

  /// No description provided for @deleteTransactionBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get deleteTransactionBody;

  /// No description provided for @newAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'New Account'**
  String get newAccountTitle;

  /// No description provided for @accountNameHint.
  ///
  /// In en, this message translates to:
  /// **'Account Name'**
  String get accountNameHint;

  /// No description provided for @typeWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get typeWallet;

  /// No description provided for @typeMyExpenses.
  ///
  /// In en, this message translates to:
  /// **'My Expenses'**
  String get typeMyExpenses;

  /// No description provided for @typeOthersMoney.
  ///
  /// In en, this message translates to:
  /// **'Others Money'**
  String get typeOthersMoney;

  /// No description provided for @openingBalanceHint.
  ///
  /// In en, this message translates to:
  /// **'Opening Balance'**
  String get openingBalanceHint;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @newTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'New Transaction — {name}'**
  String newTransactionTitle(String name);

  /// No description provided for @amountHint.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountHint;

  /// No description provided for @noteOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptionalHint;

  /// No description provided for @transferToHint.
  ///
  /// In en, this message translates to:
  /// **'Transfer To'**
  String get transferToHint;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @txnIn.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get txnIn;

  /// No description provided for @txnOut.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get txnOut;

  /// No description provided for @txnTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get txnTransfer;

  /// No description provided for @detailMoneyIn.
  ///
  /// In en, this message translates to:
  /// **'Money in'**
  String get detailMoneyIn;

  /// No description provided for @detailMoneyOut.
  ///
  /// In en, this message translates to:
  /// **'Money out'**
  String get detailMoneyOut;

  /// No description provided for @detailTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get detailTransfer;

  /// No description provided for @noteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get noteLabel;

  /// No description provided for @noNoteAdded.
  ///
  /// In en, this message translates to:
  /// **'No note added'**
  String get noNoteAdded;

  /// No description provided for @fieldAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get fieldAccount;

  /// No description provided for @fieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get fieldDate;

  /// No description provided for @fieldTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get fieldTo;

  /// No description provided for @fieldFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fieldFrom;

  /// No description provided for @fieldLinkedAccount.
  ///
  /// In en, this message translates to:
  /// **'Linked account'**
  String get fieldLinkedAccount;

  /// No description provided for @openingBalance.
  ///
  /// In en, this message translates to:
  /// **'Opening Balance'**
  String get openingBalance;

  /// No description provided for @moneyIn.
  ///
  /// In en, this message translates to:
  /// **'Money In'**
  String get moneyIn;

  /// No description provided for @moneyOut.
  ///
  /// In en, this message translates to:
  /// **'Money Out'**
  String get moneyOut;

  /// No description provided for @transferToName.
  ///
  /// In en, this message translates to:
  /// **'Transfer to {name}'**
  String transferToName(String name);

  /// No description provided for @transferFromName.
  ///
  /// In en, this message translates to:
  /// **'Transfer from {name}'**
  String transferFromName(String name);

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup & Sync'**
  String get backupTitle;

  /// No description provided for @backupOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get backupOnline;

  /// No description provided for @backupOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get backupOffline;

  /// No description provided for @backupOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline — changes are saved locally'**
  String get backupOfflineBanner;

  /// No description provided for @backupOnlineBanner.
  ///
  /// In en, this message translates to:
  /// **'You\'re back online! Export your backup to keep it safe.'**
  String get backupOnlineBanner;

  /// No description provided for @backupLastAutoBackup.
  ///
  /// In en, this message translates to:
  /// **'Last auto-save'**
  String get backupLastAutoBackup;

  /// No description provided for @backupLastExport.
  ///
  /// In en, this message translates to:
  /// **'Last export'**
  String get backupLastExport;

  /// No description provided for @backupNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get backupNever;

  /// No description provided for @backupJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get backupJustNow;

  /// No description provided for @backupMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String backupMinutesAgo(int count);

  /// No description provided for @backupHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}h ago'**
  String backupHoursAgo(int count);

  /// No description provided for @backupDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}d ago'**
  String backupDaysAgo(int count);

  /// No description provided for @backupExport.
  ///
  /// In en, this message translates to:
  /// **'Export Backup'**
  String get backupExport;

  /// No description provided for @backupImport.
  ///
  /// In en, this message translates to:
  /// **'Import Backup'**
  String get backupImport;

  /// No description provided for @backupPending.
  ///
  /// In en, this message translates to:
  /// **'Changes pending export'**
  String get backupPending;

  /// No description provided for @backupUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Backup up to date'**
  String get backupUpToDate;

  /// No description provided for @backupExportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup exported successfully'**
  String get backupExportSuccess;

  /// No description provided for @backupImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup imported successfully — {accounts} accounts, {transactions} transactions restored'**
  String backupImportSuccess(int accounts, int transactions);

  /// No description provided for @backupImportError.
  ///
  /// In en, this message translates to:
  /// **'Failed to import backup: invalid file'**
  String get backupImportError;

  /// No description provided for @backupImportErrorEmpty.
  ///
  /// In en, this message translates to:
  /// **'This file is empty.'**
  String get backupImportErrorEmpty;

  /// No description provided for @backupImportErrorInvalidJson.
  ///
  /// In en, this message translates to:
  /// **'This file is not valid JSON.'**
  String get backupImportErrorInvalidJson;

  /// No description provided for @backupImportErrorNotOurFile.
  ///
  /// In en, this message translates to:
  /// **'This file is not a Money Watcher backup.'**
  String get backupImportErrorNotOurFile;

  /// No description provided for @backupImportErrorCorrupt.
  ///
  /// In en, this message translates to:
  /// **'This backup looks damaged or incomplete.'**
  String get backupImportErrorCorrupt;

  /// No description provided for @backupImportWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Backup'**
  String get backupImportWarningTitle;

  /// No description provided for @backupImportWarningBody.
  ///
  /// In en, this message translates to:
  /// **'This will replace ALL current data. Are you sure?'**
  String get backupImportWarningBody;

  /// No description provided for @backupImportConfirm.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get backupImportConfirm;

  /// No description provided for @backupTooltip.
  ///
  /// In en, this message translates to:
  /// **'Backup & Sync'**
  String get backupTooltip;

  /// No description provided for @backupSlotInfo.
  ///
  /// In en, this message translates to:
  /// **'3 rotating backup slots with integrity checks'**
  String get backupSlotInfo;

  /// No description provided for @backupShare.
  ///
  /// In en, this message translates to:
  /// **'Share Backup'**
  String get backupShare;

  /// No description provided for @backupShareSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup shared successfully'**
  String get backupShareSuccess;

  /// No description provided for @backupRestoredFromSlot.
  ///
  /// In en, this message translates to:
  /// **'Restored from backup slot {slot}'**
  String backupRestoredFromSlot(int slot);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
