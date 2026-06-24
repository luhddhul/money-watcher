// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'مراقب المال';

  @override
  String get lightModeTooltip => 'الوضع الفاتح';

  @override
  String get darkModeTooltip => 'الوضع الداكن';

  @override
  String get switchToEnglishTooltip => 'English';

  @override
  String get switchToArabicTooltip => 'العربية';

  @override
  String get navOverview => 'نظرة عامة';

  @override
  String get navAccounts => 'الحسابات';

  @override
  String get surplusesDeficitsTitle => 'الفوائض / العجز';

  @override
  String get availableMoney => 'المال المتاح';

  @override
  String get othersHoldings => 'محتفظ به للآخرين';

  @override
  String get totalIOweThem => 'إجمالي ما أدين به (للآخرين)';

  @override
  String get totalTheyOweMe => 'إجمالي ما لي عند الآخرين';

  @override
  String get othersIOwe => 'أنا أدين لهم';

  @override
  String get othersTheyOwe => 'هم يدينون لي';

  @override
  String get othersHolding => 'أحتفظ لهم به';

  @override
  String get resetBalanceTooltip => 'إعادة تعيين الرصيد';

  @override
  String get debtButton => 'دين';

  @override
  String get debtSheetTitle => 'الديون';

  @override
  String get debtModeAddTooltip => 'إضافة للقيم الحالية';

  @override
  String get debtModeSubtractTooltip => 'طرح من القيم الحالية';

  @override
  String get newTransactionTooltip => 'تسجيل حركة';

  @override
  String get resetBalanceTitle => 'إعادة تعيين رصيد الحساب';

  @override
  String get resetBalanceHint => 'الرصيد الجديد';

  @override
  String get resetBalanceApply => 'تطبيق';

  @override
  String get balanceAdjustment => 'إعادة تعيين الرصيد';

  @override
  String get myExpenses => 'مصاريفي';

  @override
  String get totalSurplusesDeficits => 'إجمالي الفوائض / العجز';

  @override
  String get recentTransactions => 'أحدث الحركات';

  @override
  String get debtRecordsTab => 'سجل الدين';

  @override
  String get transactionRecordsTab => 'سجل الحركات';

  @override
  String get noDebtRecordsYet => 'لا توجد سجلات دين بعد';

  @override
  String get debtRecordUntitled => 'تحديث دين';

  @override
  String get debtRecordModeAdd => 'إضافة';

  @override
  String get debtRecordModeSubtract => 'طرح';

  @override
  String get debtRecordModeSet => 'تعيين';

  @override
  String get debtRecordDetailTitle => 'سجل دين';

  @override
  String get debtRecordFieldMode => 'نوع التغيير';

  @override
  String get debtRecordFieldIOwe => 'أنا أدين لهم';

  @override
  String get debtRecordFieldTheyOwe => 'هم يدينون لي';

  @override
  String debtRecordArrow(String from, String to) {
    return '$from → $to';
  }

  @override
  String get deleteDebtRecordTitle => 'حذف سجل الدين';

  @override
  String get deleteDebtRecordBody =>
      'إزالة هذا السجل من السجل؟ أرصدة الحسابات لن تتغير.';

  @override
  String get noTransactionsYet => 'لا توجد حركات بعد';

  @override
  String get validationAccountNameRequired => 'أدخل اسم الحساب';

  @override
  String get validationOpeningBalanceInvalid =>
      'أدخل رقمًا صالحًا للرصيد الافتتاحي';

  @override
  String get validationAmountRequired => 'أدخل المبلغ';

  @override
  String get validationAmountPositive => 'يجب أن يكون المبلغ أكبر من صفر';

  @override
  String get validationNumberInvalid => 'أدخل رقمًا صالحًا';

  @override
  String get validationTransferNeedsAccount => 'أضف حسابًا آخر قبل التحويل';

  @override
  String get myAccounts => 'حساباتي';

  @override
  String get newButton => 'جديد';

  @override
  String get searchAccountsHint => 'البحث في الحسابات';

  @override
  String get noAccountsYet => 'لا توجد حسابات بعد. أضف حسابًا!';

  @override
  String get noAccounts => 'لا توجد حسابات';

  @override
  String noAccountsMatch(String query) {
    return 'لا يوجد حساب يطابق \"$query\"';
  }

  @override
  String transactionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حركات',
      zero: 'لا حركات',
      one: 'حركة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get badgeWallet => 'محفظة';

  @override
  String get badgeMyExpenses => 'مصاريفي';

  @override
  String get badgeOthers => 'الآخرون';

  @override
  String get accountTypeWallet => 'محفظة';

  @override
  String get accountTypeMyExpenses => 'مصاريفي';

  @override
  String get accountTypeOthersMoney => 'مال الآخرين';

  @override
  String txnCountShort(int count) {
    return '$count حركة';
  }

  @override
  String get renameAccountMenu => 'إعادة تسمية الحساب';

  @override
  String get renameAccountTitle => 'إعادة تسمية الحساب';

  @override
  String get deleteAccountMenu => 'حذف الحساب';

  @override
  String get deleteAccountTitle => 'حذف الحساب';

  @override
  String get deleteAccountBody => 'سيُحذف كل الحركات أيضًا. المتابعة؟';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get delete => 'حذف';

  @override
  String get deleteTransactionTitle => 'حذف الحركة';

  @override
  String get deleteTransactionBody => 'هل أنت متأكد؟';

  @override
  String get newAccountTitle => 'حساب جديد';

  @override
  String get accountNameHint => 'اسم الحساب';

  @override
  String get typeWallet => 'محفظة';

  @override
  String get typeMyExpenses => 'مصاريفي';

  @override
  String get typeOthersMoney => 'مال الآخرين';

  @override
  String get openingBalanceHint => 'الرصيد الافتتاحي';

  @override
  String get create => 'إنشاء';

  @override
  String newTransactionTitle(String name) {
    return 'حركة جديدة — $name';
  }

  @override
  String get amountHint => 'المبلغ';

  @override
  String get noteOptionalHint => 'ملاحظة (اختياري)';

  @override
  String get transferToHint => 'تحويل إلى';

  @override
  String get add => 'إضافة';

  @override
  String get txnIn => 'وارد';

  @override
  String get txnOut => 'صادر';

  @override
  String get txnTransfer => 'تحويل';

  @override
  String get detailMoneyIn => 'مال وارد';

  @override
  String get detailMoneyOut => 'مال صادر';

  @override
  String get detailTransfer => 'تحويل';

  @override
  String get noteLabel => 'ملاحظة';

  @override
  String get noNoteAdded => 'لا توجد ملاحظة';

  @override
  String get fieldAccount => 'الحساب';

  @override
  String get fieldDate => 'التاريخ';

  @override
  String get fieldTo => 'إلى';

  @override
  String get fieldFrom => 'من';

  @override
  String get fieldLinkedAccount => 'حساب مرتبط';

  @override
  String get openingBalance => 'الرصيد الافتتاحي';

  @override
  String get moneyIn => 'مال وارد';

  @override
  String get moneyOut => 'مال صادر';

  @override
  String transferToName(String name) {
    return 'تحويل إلى $name';
  }

  @override
  String transferFromName(String name) {
    return 'تحويل من $name';
  }

  @override
  String get backupTitle => 'النسخ الاحتياطي والمزامنة';

  @override
  String get backupOnline => 'متصل';

  @override
  String get backupOffline => 'غير متصل';

  @override
  String get backupOfflineBanner => 'أنت غير متصل — التغييرات محفوظة محلياً';

  @override
  String get backupOnlineBanner =>
      'عدت للاتصال! قم بتصدير النسخة الاحتياطية للحفاظ عليها.';

  @override
  String get backupLastAutoBackup => 'آخر حفظ تلقائي';

  @override
  String get backupLastExport => 'آخر تصدير';

  @override
  String get backupNever => 'لم يتم بعد';

  @override
  String get backupJustNow => 'الآن';

  @override
  String backupMinutesAgo(int count) {
    return 'منذ $count دقيقة';
  }

  @override
  String backupHoursAgo(int count) {
    return 'منذ $count ساعة';
  }

  @override
  String backupDaysAgo(int count) {
    return 'منذ $count يوم';
  }

  @override
  String get backupExport => 'تصدير النسخة الاحتياطية';

  @override
  String get backupImport => 'استيراد نسخة احتياطية';

  @override
  String get backupPending => 'تغييرات بانتظار التصدير';

  @override
  String get backupUpToDate => 'النسخة الاحتياطية محدّثة';

  @override
  String get backupExportSuccess => 'تم تصدير النسخة الاحتياطية بنجاح';

  @override
  String backupImportSuccess(int accounts, int transactions) {
    return 'تم استيراد النسخة الاحتياطية بنجاح — $accounts حسابات، $transactions حركات';
  }

  @override
  String get backupImportError => 'فشل استيراد النسخة الاحتياطية: ملف غير صالح';

  @override
  String get backupImportErrorEmpty => 'الملف فارغ.';

  @override
  String get backupImportErrorInvalidJson => 'الملف ليس بصيغة JSON صالحة.';

  @override
  String get backupImportErrorNotOurFile =>
      'هذا الملف ليس نسخة احتياطية من مراقب المال.';

  @override
  String get backupImportErrorCorrupt =>
      'النسخة الاحتياطية تبدو تالفة أو غير مكتملة.';

  @override
  String get backupImportWarningTitle => 'استيراد نسخة احتياطية';

  @override
  String get backupImportWarningBody =>
      'سيؤدي هذا إلى استبدال جميع البيانات الحالية. هل أنت متأكد؟';

  @override
  String get backupImportConfirm => 'استيراد';

  @override
  String get backupTooltip => 'النسخ الاحتياطي والمزامنة';

  @override
  String get backupSlotInfo => '٣ نسخ احتياطية دوّارة مع فحص سلامة';

  @override
  String get backupShare => 'مشاركة النسخة الاحتياطية';

  @override
  String get backupShareSuccess => 'تمت مشاركة النسخة الاحتياطية بنجاح';

  @override
  String backupRestoredFromSlot(int slot) {
    return 'تمت الاستعادة من النسخة الاحتياطية $slot';
  }
}
