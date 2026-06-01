import 'app_locale.dart';

/// Centralized, bilingual UI strings. Use `AppStrings.xxx` throughout the app.
class AppStrings {
  AppStrings._();

  // ═══════════════════════════════════════════════════════════════════════════
  // Payment Methods & Instructions
  // ═══════════════════════════════════════════════════════════════════════════

  static String get vodafoneCashTitle =>
      app.t('تحويل فودافون كاش', 'Transfer to Vodafone Cash');
  static String get vodafoneCashInstructions => app.t(
    'انقل المبلغ لفودافون كاش 01025264005\nثم أدخل رقم المرجع وأرفع الإيصال',
    'Transfer the amount and upload receipt. Then enter reference and upload receipt',
  );

  static String get instaPayTitle => app.t('إنستابيه', 'Pay via InstaPay');
  static String get instaPayInstructions => app.t(
    'ادفع عبر إنستابيه\n01025264007',
    'Pay via InstaPay to 01025264007',
  );

  static String get fawryTitle => app.t('فودي', 'Fawry');
  static String get fawryInstructions => app.t(
    'ادفع عبر فودي برمز الخدمة: GOUNI\nثم أدخل رقم المرجع',
    'Pay at Fawry with service code: GOUNI. Then enter transaction reference',
  );

  static String get cardPaymentInstructions => app.t(
    'أدخل رقم البطاقة و CVV ثم تأكيد مع البنك',
    'Enter card number and CVV, then confirm with bank OTP',
  );

  // ═══════════════════════════════════════════════════════════════════════════
  // Payment Form
  // ═══════════════════════════════════════════════════════════════════════════

  static String get transactionReference =>
      app.t('رقم المرجع', 'Transaction reference');

  static String get enterTransactionReference =>
      app.t('أدخل رقم المرجع', 'Enter transaction reference');

  static String get uploadReceiptImage =>
      app.t('أرفع صورة الإيصال', 'Upload receipt image');

  // ═══════════════════════════════════════════════════════════════════════════
  // Universities & Majors
  // ═══════════════════════════════════════════════════════════════════════════

  static String get universitiesMatchingScore =>
      app.t('الجامعات المطابقة لدرجتي', 'Universities matching my score');

  static String get chooseInstitutionType => app.t(
    'اختر نوع التعليم لتصفح الجامعات المطابقة',
    'Choose an institution type to browse matching universities',
  );

  static String get privateUniversitiesCoverage => app.t(
    'تغطية شاملة لجميع الجامعات الخاصة في مصر مع الرسوم والمميزات',
    'Full coverage of private universities in Egypt with fees and highlights.',
  );

  // ═══════════════════════════════════════════════════════════════════════════
  // Applications & Documents
  // ═══════════════════════════════════════════════════════════════════════════

  static String get preparingRequiredDocuments => app.t(
    'جاري تحضير المستندات المطلوبة...',
    'Preparing required documents...',
  );

  static String get requiredDocumentsList => app.t(
    'شهادة ميلاد، صورة، بطاقة هوية، بطاقة ولي الأمر، شهادة الثانوية',
    'Birth cert, photo, ID, guardian ID, high school certificate',
  );

  static String get multipleApplicationsNote => app.t(
    'يمكن للطالب التقديم لعدة جامعات في التطبيق. الحقول أدناه اختيارية للتقديم الأولي.',
    'Students can apply to multiple universities in the app. Fields below are optional for an initial application.',
  );

  // ═══════════════════════════════════════════════════════════════════════════
  // FAQ
  // ═══════════════════════════════════════════════════════════════════════════

  static String get faqHowToUploadDocuments =>
      app.t('كيف أرفع المستندات؟', 'How do I upload documents?');

  static String get faqUploadAnswer => app.t(
    'افتح "مستنداتي"، اختر عنصراً، ثم اضغط على "رفع صورة".',
    'Open My Documents, pick an item, tap Upload photo.',
  );

  static String get faqHowToTrackApplication =>
      app.t('كيف أتابع طلبي؟', 'How do I track my application?');

  static String get faqTrackAnswer => app.t(
    'استخدم "تتبع الطلب" أو تفاصيل الطلب لمعرفة الخطوات والمواعيد.',
    'Use Application track or application details for steps and dates.',
  );

  static String get faqHowToContactOffice =>
      app.t('كيف أتواصل مع المكتب؟', 'How do I contact the office?');

  static String get faqContactAnswer => app.t(
    'استخدم "الدردشة" لمراسلة فريق المكتب.',
    'Use Chat to message the office team.',
  );

  static String get faqHowToPayFees =>
      app.t('كيف أدفع الرسوم؟', 'How do I pay fees?');

  static String get faqPayFeesAnswer => app.t(
    'افتح "الدفع" واتبع التعليمات (بوابة الدفع الإلكترونية قريباً).',
    'Open Payments and follow instructions (online gateway coming soon).',
  );

  // ═══════════════════════════════════════════════════════════════════════════
  // Authentication & Errors
  // ═══════════════════════════════════════════════════════════════════════════

  static String get notAuthenticated =>
      app.t('غير مصرح له', 'Not authenticated');

  // ═══════════════════════════════════════════════════════════════════════════
  // Common UI Terms
  // ═══════════════════════════════════════════════════════════════════════════

  static String get save => app.t('حفظ', 'Save');
  static String get cancel => app.t('إلغاء', 'Cancel');
  static String get delete => app.t('حذف', 'Delete');
  static String get edit => app.t('تعديل', 'Edit');
  static String get add => app.t('إضافة', 'Add');
  static String get next => app.t('التالي', 'Next');
  static String get previous => app.t('السابق', 'Previous');
  static String get submit => app.t('إرسال', 'Submit');
  static String get close => app.t('إغلاق', 'Close');
  static String get loading => app.t('جاري التحميل...', 'Loading...');
  static String get error => app.t('خطأ', 'Error');
  static String get success => app.t('نجح', 'Success');
}
