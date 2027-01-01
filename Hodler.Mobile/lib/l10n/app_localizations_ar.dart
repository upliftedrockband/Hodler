// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Hodler';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get emailHint => 'example@mail.com';

  @override
  String get passwordHint => '********';

  @override
  String get createNewAccount => 'إنشاء حساب جديد';

  @override
  String get registrationClosedHint =>
      'التسجيل مغلق في هذه النسخة. اطلب حسابًا من مالكها.';

  @override
  String get validationErrorInvalid => 'للأسف، هذا غير كافٍ..';

  @override
  String get passwordValidation => 'يجب أن تكون كلمة المرور 6 أحرف على الأقل';

  @override
  String get passwordPolicyRequirements =>
      'استخدم 8 أحرف على الأقل، تتضمن حرفًا كبيرًا وحرفًا صغيرًا ورقمًا ورمزًا.';

  @override
  String get emailValidation => 'الرجاء إدخال بريد إلكتروني صالح';

  @override
  String get loading => 'جار التحميل...';

  @override
  String get settings => 'الإعدادات';

  @override
  String get personalInformation => 'المعلومات الشخصية';

  @override
  String get profileDetails => 'تفاصيل الملف الشخصي';

  @override
  String get security => 'الأمان';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get twoFactorAuth => 'المصادقة الثنائية';

  @override
  String get biometricLogin => 'تسجيل الدخول البيومتري';

  @override
  String get biometricLoginDescription => 'افتح التطبيق ببصمة إصبعك أو وجهك.';

  @override
  String get biometricLoginUnavailable =>
      'تسجيل الدخول البيومتري غير متاح على هذا الجهاز.';

  @override
  String get biometricLoginEnableReason =>
      'أكّد هويتك لتفعيل تسجيل الدخول البيومتري';

  @override
  String get biometricLoginEnabled => 'تم تفعيل تسجيل الدخول البيومتري';

  @override
  String get biometricLoginDisabled => 'تم تعطيل تسجيل الدخول البيومتري';

  @override
  String get biometricLoginFailed =>
      'فشلت المصادقة البيومترية. يرجى المحاولة مرة أخرى.';

  @override
  String get biometricUnlockTitle => 'فتح Hodler';

  @override
  String get biometricUnlockReason => 'أكّد هويتك للوصول إلى محفظتك';

  @override
  String get biometricUnlockButton => 'فتح باستخدام البصمة';

  @override
  String get appPreferences => 'تفضيلات التطبيق';

  @override
  String get appearance => 'المظهر';

  @override
  String get language => 'اللغة';

  @override
  String get displayCurrency => 'عملة العرض';

  @override
  String get supportAndLegal => 'الدعم والقانونية';

  @override
  String get helpCenter => 'مركز المساعدة';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get appVersion => 'إصدار التطبيق';

  @override
  String get openLandingPage => 'فتح الصفحة الرئيسية';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get searchLanguages => 'البحث عن اللغات';

  @override
  String get noLanguagesFound => 'لم يتم العثور على لغات';

  @override
  String get noCurrenciesFound => 'لم يتم العثور على عملات';

  @override
  String get languageUpdated => 'تم تحديث اللغة بنجاح';

  @override
  String get currencyUpdated => 'تم تحديث العملة بنجاح';

  @override
  String get failedToChangeDisplayCurrency => 'فشل تغيير عملة العرض';

  @override
  String get themeUpdated => 'تم تحديث المظهر بنجاح';

  @override
  String get profileUpdated => 'تم تحديث الملف الشخصي بنجاح';

  @override
  String get passwordChanged => 'تم تغيير كلمة المرور بنجاح';

  @override
  String error(String message) {
    return 'خطأ: $message';
  }

  @override
  String get settingsServiceNotAvailable => 'خدمة الإعدادات غير متوفرة';

  @override
  String get portfolioValue => 'قيمة المحفظة';

  @override
  String get portfolioOverview => 'نظرة عامة على المحفظة';

  @override
  String get lastUpdated => 'آخر تحديث';

  @override
  String get today => 'اليوم';

  @override
  String get transactions => 'المعاملات';

  @override
  String get noTransactions => 'لا توجد معاملات';

  @override
  String get addTransaction => 'إضافة معاملة';

  @override
  String get updateTransaction => 'تحديث المعاملة';

  @override
  String get deleteTransaction => 'حذف المعاملة';

  @override
  String get confirmDeletion => 'تأكيد الحذف';

  @override
  String get deleteTransactionConfirm =>
      'هل أنت متأكد من أنك تريد حذف هذه المعاملة؟';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get save => 'حفظ';

  @override
  String get edit => 'تعديل';

  @override
  String get editNote => 'تعديل الملاحظة';

  @override
  String get editWallet => 'تعديل المحفظة';

  @override
  String get notes => 'ملاحظات';

  @override
  String get next => 'التالي';

  @override
  String get back => 'رجوع';

  @override
  String get connect => 'اتصال';

  @override
  String get disconnect => 'فصل';

  @override
  String get transactionDetails => 'تفاصيل المعاملة';

  @override
  String get fiatPrice => 'سعر العملة الورقية';

  @override
  String get confirmDeleteTransaction =>
      'هل أنت متأكد أنك تريد حذف هذه المعاملة؟';

  @override
  String get connectBitcoinWallet => 'ربط محفظة بيتكوين';

  @override
  String get syncFromBitcoinWallet => 'المزامنة من محفظة البيتكوين';

  @override
  String get importFromExchange => 'الاستيراد من البورصة';

  @override
  String get selectExchangeHint =>
      'حدد البورصة التي ترغب في توصيلها لمزامنة معاملاتك تلقائيًا.';

  @override
  String get noWalletsConnected => 'لا توجد محافظ متصلة بعد.';

  @override
  String get connectFirstWallet => 'قم بتوصيل محفظتك الأولى للبدء!';

  @override
  String get noExchangesConnected => 'لا توجد بورصات متصلة بعد.';

  @override
  String get disconnectWallet => 'فصل المحفظة';

  @override
  String get disconnectExchange => 'فصل البورصة';

  @override
  String get copied => 'تم النسخ!';

  @override
  String get addressCopied => 'تم نسخ العنوان!';

  @override
  String labelCopied(String label) {
    return 'تم نسخ $label!';
  }

  @override
  String get pleaseEnterAddressAndName => 'الرجاء إدخال كل من العنوان والاسم';

  @override
  String get tapToChooseAvatar => 'انقر لاختيار صورة رمزية للمحفظة';

  @override
  String get saveAvatar => 'حفظ الصورة الرمزية';

  @override
  String get bitcoinPriceCatalog => 'كتالوج أسعار البيتكوين';

  @override
  String get waitingForPriceUpdates => 'في انتظار تحديثات الأسعار...';

  @override
  String get sort => 'فرز';

  @override
  String get remove => 'إزالة';

  @override
  String get removeAllTransactions => 'إزالة جميع المعاملات من هذا المصدر';

  @override
  String get helpCenterComingSoon => 'مركز المساعدة - قريبًا';

  @override
  String get privacyPolicyComingSoon => 'سياسة الخصوصية - قريبًا';

  @override
  String get twoFactorAuthComingSoon => 'المصادقة الثنائية - قريبًا';

  @override
  String get dark => 'داكن';

  @override
  String get light => 'فاتح';

  @override
  String get system => 'النظام';

  @override
  String get noTransactionsTitle => 'لا توجد معاملات';

  @override
  String get noTransactionsDescription =>
      'لم تقم بإضافة أي معاملات بعد. ابدأ بإضافتها يدويًا عبر زر الإضافة أدناه أو استوردها تلقائيًا من محفظة العملات المشفرة أو البورصة!';

  @override
  String get connectedWallets => 'المحافظ المتصلة';

  @override
  String get connectedExchanges => 'البورصات المتصلة';

  @override
  String get connectedExchange => 'البورصة المتصلة';

  @override
  String get active => 'نشط';

  @override
  String get connectExchangeToSync =>
      'قم بتوصيل بورصة لمزامنة معاملاتك تلقائيًا!';

  @override
  String get exchangeConnectedSuccess => 'تم توصيل البورصة بنجاح!';

  @override
  String get dashboard => 'لوحة التحكم';

  @override
  String get account => 'الحساب';

  @override
  String get name => 'الاسم';

  @override
  String get balance => 'الرصيد';

  @override
  String get pleaseEnterBothAddressAndName =>
      'الرجاء إدخال كل من العنوان والاسم';

  @override
  String get areYouSureDisconnectWallet =>
      'هل أنت متأكد من أنك تريد فصل هذه المحفظة؟';

  @override
  String connectedSince(String date) {
    return 'متصل منذ $date';
  }

  @override
  String get filter => 'تصفية';

  @override
  String get sortBy => 'ترتيب حسب';

  @override
  String get date => 'التاريخ';

  @override
  String get amount => 'المبلغ';

  @override
  String get type => 'النوع';

  @override
  String get ascending => 'تصاعدي';

  @override
  String get descending => 'تنازلي';

  @override
  String get apply => 'تطبيق';

  @override
  String get reset => 'إعادة تعيين';

  @override
  String get filterTransactions => 'تصفية المعاملات';

  @override
  String get transactionType => 'نوع المعاملة';

  @override
  String get buy => 'شراء';

  @override
  String get sell => 'بيع';

  @override
  String get sent => 'إرسال';

  @override
  String get received => 'استلام';

  @override
  String get all => 'الكل';

  @override
  String get dateRange => 'نطاق التاريخ';

  @override
  String get from => 'من';

  @override
  String get to => 'إلى';

  @override
  String get source => 'المصدر';

  @override
  String get wallet => 'المحفظة';

  @override
  String get exchange => 'البورصة';

  @override
  String get manual => 'يدوي';

  @override
  String get editTransaction => 'تحرير المعاملة';

  @override
  String get bitcoinAmount => 'كمية البيتكوين';

  @override
  String get fiatAmount => 'المبلغ النقدي';

  @override
  String get fiatCurrency => 'العملة النقدية';

  @override
  String get sourceType => 'نوع المصدر';

  @override
  String get walletName => 'اسم المحفظة';

  @override
  String get walletAddress => 'عنوان المحفظة';

  @override
  String get exchangeName => 'اسم البورصة';

  @override
  String get transactionAdded => 'تمت إضافة المعاملة بنجاح';

  @override
  String get savingTransaction => 'جارٍ الحفظ…';

  @override
  String get optionalNotesHint => 'ملاحظات اختيارية…';

  @override
  String get transactionSaveSlow =>
      'يستغرق الخادم وقتًا أطول من المعتاد. انتظر قليلًا.';

  @override
  String get transactionSaveTimedOut =>
      'لم يؤكد الخادم في الوقت المناسب. قد لا تكون المعاملة قد حُفظت — راجع السجل قبل إضافتها مرة أخرى.';

  @override
  String get transactionSaveFailed =>
      'تعذّر حفظ المعاملة. ما أدخلته ما زال موجودًا — حاول مرة أخرى.';

  @override
  String get transactionUpdated => 'تم تحديث المعاملة بنجاح';

  @override
  String get transactionDeleted => 'تم حذف المعاملة بنجاح';

  @override
  String get exportTransactions => 'تصدير';

  @override
  String get transactionsExportSuccess => 'تم تصدير المعاملات بنجاح';

  @override
  String get transactionsExportError => 'فشل تصدير المعاملات';

  @override
  String get pleaseSelectTransactionType => 'الرجاء تحديد نوع المعاملة';

  @override
  String get pleaseEnterBitcoinAmount => 'الرجاء إدخال كمية البيتكوين';

  @override
  String get pleaseEnterFiatAmount => 'الرجاء إدخال المبلغ النقدي';

  @override
  String get pleaseSelectSourceType => 'الرجاء تحديد نوع المصدر';

  @override
  String get total => 'المجموع';

  @override
  String get details => 'التفاصيل';

  @override
  String get timestamp => 'الطابع الزمني';

  @override
  String get confirmDelete => 'تأكيد الحذف';

  @override
  String get areYouSureDeleteTransaction =>
      'هل أنت متأكد من أنك تريد حذف هذه المعاملة؟';

  @override
  String get metrics => 'المقاييس';

  @override
  String get overview => 'نظرة عامة';

  @override
  String get totalValue => 'القيمة الإجمالية';

  @override
  String get returnLabel => 'العودة';

  @override
  String get roi => 'عائد الاستثمار';

  @override
  String get connectExchange => 'توصيل بورصة';

  @override
  String get connectWallet => 'توصيل محفظة';

  @override
  String get enterWalletAddress => 'أدخل عنوان المحفظة';

  @override
  String get enterWalletName => 'أدخل اسم المحفظة';

  @override
  String get finish => 'إنهاء';

  @override
  String step(int current, int total) {
    return 'الخطوة $current من $total';
  }

  @override
  String get selectExchange => 'اختر البورصة';

  @override
  String get enterApiKey => 'أدخل مفتاح API';

  @override
  String get enterApiKeyHint =>
      'يمكنك العثور على مفاتيح API الخاصة بك في إعدادات حساب البورصة الخاص بك.';

  @override
  String get apiKeyRequired => 'مفتاح API مطلوب';

  @override
  String get enterApiSecret => 'أدخل سر API';

  @override
  String get apiSecretRequired => 'سر API مطلوب';

  @override
  String get apiKey => 'مفتاح API';

  @override
  String get apiSecret => 'سر API';

  @override
  String get enterPassphrase => 'أدخل عبارة المرور أو المذكرة';

  @override
  String get passphraseRequired => 'عبارة المرور مطلوبة';

  @override
  String get passphrase => 'عبارة المرور';

  @override
  String get verifying => 'جار التحقق...';

  @override
  String get verified => 'تم التحقق';

  @override
  String get connectionFailed => 'فشل الاتصال';

  @override
  String get weekly => 'أسبوعيًا';

  @override
  String get yearly => 'سنويًا';

  @override
  String get monthly => 'شهريًا';

  @override
  String get january => 'يناير';

  @override
  String get february => 'فبراير';

  @override
  String get march => 'مارس';

  @override
  String get april => 'أبريل';

  @override
  String get may => 'مايو';

  @override
  String get june => 'يونيو';

  @override
  String get july => 'يوليو';

  @override
  String get august => 'أغسطس';

  @override
  String get september => 'سبتمبر';

  @override
  String get october => 'أكتوبر';

  @override
  String get november => 'نوفمبر';

  @override
  String get december => 'ديسمبر';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get noData => 'لا توجد بيانات متاحة';

  @override
  String get refresh => 'تحديث';

  @override
  String get search => 'بحث';

  @override
  String get searchCurrencies => '...البحث عن العملات';

  @override
  String get searchCurrenciesHint => 'ابدأ بالكتابة للعثور على العملة';

  @override
  String get optional => 'اختياري';

  @override
  String get fiatAmountRange => 'نطاق المبلغ النقدي';

  @override
  String get bitcoinAmountRange => 'نطاق مبلغ البيتكوين';

  @override
  String filterWithCount(int count) {
    return 'تصفية ($count)';
  }

  @override
  String get netFiatSpent => 'صافي النقد المنفق';

  @override
  String get noTransactionsMatchFilters =>
      'لا توجد معاملات تطابق المرشحات الخاصة بك';

  @override
  String get tryAdjustingFilters => 'حاول ضبط معايير التصفية';

  @override
  String get transactionSource => 'مصدر المعاملة';

  @override
  String get dateTime => 'التاريخ والوقت';

  @override
  String get whenDidYouBuySell => 'متى اشتريت/بعت؟';

  @override
  String get howMuchBitcoin => 'كم بيتكوين؟';

  @override
  String get howMuchFiat => 'كم نقد؟';

  @override
  String get walletNameOptional => 'اسم المحفظة (اختياري)';

  @override
  String get connectedWalletOptional => 'المحفظة المتصلة (اختياري)';

  @override
  String get sortTransactions => 'ترتيب المعاملات';

  @override
  String get pleaseEnterValidNumber => 'الرجاء إدخال رقم صالح';

  @override
  String get connected => 'متصل';

  @override
  String get notSyncedYet => 'لم تتم المزامنة بعد';

  @override
  String get exchangeNotSupported => 'غير مدعومة من هودلر';

  @override
  String get confirmDisconnectWallet =>
      'هل أنت متأكد من أنك تريد قطع اتصال هذه المحفظة؟';

  @override
  String get confirmDisconnectExchange =>
      'هل أنت متأكد من أنك تريد قطع اتصال هذه البورصة؟';

  @override
  String get removeAllTransactionsFromSource =>
      'إزالة جميع المعاملات من هذا المصدر';

  @override
  String get lastSynced => 'آخر تزامن';

  @override
  String get chooseExchange => 'اختر البورصة';

  @override
  String get enterApiKeys => 'أدخل مفاتيح API';

  @override
  String get choose => 'اختر';

  @override
  String get configure => 'تهيئة';

  @override
  String get enterAddressAndName => 'أدخل العنوان والاسم';

  @override
  String get treatTransactionsAsInvestments => 'اعتبار المعاملات كاستثمارات';

  @override
  String get treatTransactionsAsInvestmentsInfo =>
      'تُحسب المعاملات الواردة كعمليات شراء والصادرة كعمليات بيع، لذا تُضمن نشاط هذه المحفظة في قيمة المحفظة الاستثمارية وعائدها.';

  @override
  String get walletDetails => 'تفاصيل المحفظة';

  @override
  String get recentTransactions => 'المعاملات الأخيرة';

  @override
  String get address => 'العنوان';

  @override
  String get copy => 'نسخ';

  @override
  String get explore => 'استكشاف';

  @override
  String get copyAddress => 'نسخ العنوان';

  @override
  String get timePeriod => 'الفترة الزمنية';

  @override
  String get selectDateRange => 'اختر نطاق التاريخ';

  @override
  String get resetFilters => 'إعادة تعيين الفلاتر';

  @override
  String get chain => 'السلسلة';

  @override
  String get status => 'الحالة';

  @override
  String get transactionHash => 'تجزئة المعاملة';

  @override
  String get pricePerCoin => 'السعر لكل وحدة';

  @override
  String get fee => 'الرسوم';

  @override
  String get noFee => 'لا رسوم';

  @override
  String get marketPrice => 'سعر السوق';

  @override
  String get currency => 'العملة';

  @override
  String get transactionId => 'معرّف المعاملة';

  @override
  String get selectServer => 'اختر الخادم';

  @override
  String get selectServerSubtitle => 'أدخل عنوان خادم Hodler الخاص بك للاتصال.';

  @override
  String get serverAddress => 'عنوان الخادم';

  @override
  String get serverAddressHint => 'https://your-server.com';

  @override
  String get changeServer => 'تغيير الخادم';

  @override
  String get serverUrlValidationRequired => 'عنوان الخادم مطلوب.';

  @override
  String get serverUrlValidationInvalid =>
      'أدخل عنوان URL صالحًا يبدأ بـ http:// أو https://.';

  @override
  String get dataManagement => 'إدارة البيانات';

  @override
  String get taxExemptionPeriod => 'فترة الإعفاء الضريبي';

  @override
  String get taxExemptionAlwaysTaxable => 'خاضع للضريبة دائمًا';

  @override
  String get taxExemptionPeriodDescription =>
      'اختر المدة التي يجب أن تحتفظ فيها بالبيتكوين قبل بيعه معفى من الضريبة. اختر «خاضع للضريبة دائمًا» إذا كانت الأرباح في بلدك غير معفاة أبدًا، أو 0 لعدم وجود فترة دنيا، أو عددًا من السنوات.';

  @override
  String taxExemptionPeriodYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سنة',
      many: '$count سنة',
      few: '$count سنوات',
      two: 'سنتان',
      one: 'سنة واحدة',
      zero: 'لا يوجد حد أدنى',
    );
    return '$_temp0';
  }

  @override
  String get taxExemptionPeriodUpdated => 'تم تحديث فترة الإعفاء الضريبي';

  @override
  String get failedToChangeTaxExemptionPeriod =>
      'تعذّر تغيير فترة الإعفاء الضريبي. يرجى المحاولة مرة أخرى.';

  @override
  String get backupPortfolio => 'نسخ احتياطي للمحفظة';

  @override
  String get backupPortfolioInfo => 'احفظ نسخة من بيانات محفظتك كملف JSON';

  @override
  String get restorePortfolio => 'استعادة المحفظة';

  @override
  String get restorePortfolioInfo =>
      'استعد محفظتك من ملف نسخ احتياطي محفوظ مسبقًا';

  @override
  String get restoreFromBackup => 'الاستعادة من نسخة احتياطية';

  @override
  String get portfolioBackupSuccess => 'تم حفظ النسخة الاحتياطية للمحفظة بنجاح';

  @override
  String get portfolioRestoreSuccess => 'تمت استعادة المحفظة بنجاح';

  @override
  String get portfolioBackupError => 'فشل نسخ المحفظة احتياطيًا';

  @override
  String get backupWithoutEncryptionTitle => 'هل تريد التصدير بدون تشفير؟';

  @override
  String get backupWithoutEncryptionBody =>
      'سيحتوي الملف على سجل معاملاتك الكامل بنص واضح. يمكن لأي شخص يفتحه قراءته. هل تريد المتابعة؟';

  @override
  String get backupWithoutEncryptionConfirm => 'تصدير بدون تشفير';

  @override
  String get portfolioRestoreError => 'فشل استعادة المحفظة';

  @override
  String get encryptionKey => 'مفتاح التشفير';

  @override
  String get encryptionKeyHint =>
      'اختياري - استخدمه إذا كانت النسخة الاحتياطية مشفرة';

  @override
  String get selectBackupFile => 'اختر ملف النسخة الاحتياطية';

  @override
  String get backupFileName => 'portfolio-backup.json';

  @override
  String get failedToLoadProfile => 'فشل تحميل الملف الشخصي';

  @override
  String get failedToUpdateProfile => 'فشل تحديث الملف الشخصي';

  @override
  String get failedToChangePassword => 'فشل تغيير كلمة المرور';

  @override
  String get failedToUploadAvatar => 'فشل رفع الصورة الرمزية';

  @override
  String get currentPassword => 'كلمة المرور الحالية';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get confirmNewPassword => 'تأكيد كلمة المرور الجديدة';

  @override
  String get displayName => 'اسم العرض';

  @override
  String get changeAvatar => 'تغيير الصورة الرمزية';

  @override
  String get connectWalletOrExchange =>
      'قم بتوصيل محفظة أو بورصة لبدء تتبع محفظتك الاستثمارية';

  @override
  String get helpAboutTitle => 'حول Hodler';

  @override
  String get helpAboutBody =>
      'Hodler هو متتبع محافظ بيتكوين يركز على الخصوصية، ويساعدك على مراقبة استثماراتك عبر المحافظ والبورصات. تتبع رصيد BTC لديك، واحسب الأرباح والخسائر، وابقَ مطلعًا على محفظتك.';

  @override
  String get helpCenterIntro =>
      'إجابات عن الأسئلة الأكثر شيوعًا حول Hodler والمحافظ والبورصات ومحفظتك الاستثمارية. إذا لم تجد ما تبحث عنه، فافتح issue على GitHub.';

  @override
  String get helpWalletsTitle => 'ربط المحافظ';

  @override
  String get helpWalletsBody =>
      'لربط محفظة بيتكوين:\n1. اضغط زر + في لوحة التحكم\n2. اختر محفظة\n3. اختر محفظة عتادية أو برمجية واتبع الإرشادات، أو الصق عنوان البيتكوين يدويًا\n4. امنح محفظتك اسمًا واختر صورة رمزية\nسيتم مزامنة رصيد المحفظة والمعاملات تلقائيًا.';

  @override
  String get helpExchangesTitle => 'ربط البورصات';

  @override
  String get helpExchangesBody =>
      'لربط بورصة عملات رقمية:\n1. اضغط زر + في لوحة التحكم\n2. اختر بورصة\n3. اختر البورصة من القائمة\n4. أدخل مفتاح API والسر\nستتم مزامنة معاملات البورصة تلقائيًا.';

  @override
  String get helpDashboardTitle => 'فهم لوحة التحكم';

  @override
  String get helpDashboardBody =>
      'تمنحك لوحة التحكم نظرة كاملة على محفظة البيتكوين:\nقيمة المحفظة - القيمة الإجمالية لمقتنيات BTC\nالربح/الخسارة - الربح أو الخسارة للفترة المحددة\nالمخطط - يوضح قيمة المحفظة عبر الوقت\nالمقاييس - إحصاءات مهمة مثل إجمالي BTC ومتوسط السعر وصافي الاستثمار\nالأداء السنوي - مخطط الأرباح والخسائر السنوية';

  @override
  String get helpTransactionsTitle => 'المعاملات';

  @override
  String get helpTransactionsBody =>
      'اعرض جميع معاملات البيتكوين في صفحة المعاملات. يمكنك التصفية حسب النوع ونطاق التاريخ والمبلغ والمصدر. ويمكنك الفرز حسب التاريخ أو المبلغ. أضف معاملات يدويًا. اسحب للحذف أو التعديل.';

  @override
  String get helpPrivacyTitle => 'الخصوصية والأمان';

  @override
  String get helpPrivacyBody =>
      'Hodler يأخذ خصوصيتك بجدية:\nيتم تخزين مفاتيح API الخاصة بك بشكل آمن ومشفر\nيتم نقل جميع البيانات عبر HTTPS\nنحن لا نتتبع أو نشارك بيانات محفظتك\nتحتفظ بالتحكم الكامل في أموالك - Hodler للقراءة فقط';

  @override
  String get helpSupportTitle => 'هل تحتاج إلى مزيد من المساعدة؟';

  @override
  String get helpSupportBody => 'للحصول على دعم إضافي، تواصل معنا عبر GitHub.';

  @override
  String get privacyLastUpdated => 'آخر تحديث: نوفمبر ٢٠٢٦';

  @override
  String get privacyIntro =>
      'يلتزم Hodler بحماية خصوصيتك. توضح سياسة الخصوصية هذه كيفية جمع معلوماتك واستخدامها وحمايتها.';

  @override
  String get privacyCollectTitle => 'المعلومات التي نجمعها';

  @override
  String get privacyCollectBody =>
      'نجمع الحد الأدنى فقط من المعلومات الضرورية:\nمعلومات الحساب: البريد الإلكتروني وكلمة المرور للمصادقة\nبيانات المحفظة: عناوين بيتكوين وسجل المعاملات ومفاتيح API للبورصات\nالتفضيلات: عملة العرض وتفضيل السمة واختيار اللغة\nنحن لا نجمع معلومات تعريف شخصية أو بيانات الموقع أو معرفات الجهاز أو تحليلات الاستخدام.';

  @override
  String get privacyUseTitle => 'كيف نستخدم معلوماتك';

  @override
  String get privacyUseBody =>
      'تُستخدم معلوماتك فقط لتوفير تتبع المحفظة وعرضها، ومزامنة بيانات المعاملات من البورصات المتصلة، وتخصيص تجربتك داخل التطبيق. نحن لا نبيع أو نتاجر أو نشارك معلوماتك الشخصية مع أي طرف ثالث.';

  @override
  String get privacySecurityTitle => 'تخزين البيانات والأمان';

  @override
  String get privacySecurityBody =>
      'نطبق إجراءات أمان بمعايير الصناعة تشمل التشفير من طرف إلى طرف للبيانات الحساسة أثناء النقل، وتخزينًا مشفرًا لمفاتيح API والأسرار، ومصادقة آمنة باستخدام رموز JWT، وتدقيقات أمنية منتظمة.';

  @override
  String get privacyThirdPartyTitle => 'خدمات الجهات الخارجية';

  @override
  String get privacyThirdPartyBody =>
      'يتكامل Hodler مع بورصات العملات الرقمية التابعة لجهات خارجية فقط بناءً على طلبك. يتطلب كل تكامل تفويضًا صريحًا عبر مفاتيح API. لدينا وصول للقراءة فقط إلى بيانات معاملاتك.';

  @override
  String get privacyExternalTitle => 'الروابط الخارجية والدعم';

  @override
  String get privacyExternalBody =>
      'يتضمن Hodler روابط إلى مواقع خارجية، بما فيها مستودع GitHub الخاص بالمشروع ومنصة Buy Me a Coffee. عند فتح أحد هذه الروابط، تغادر Hodler وتنطبق سياسة الخصوصية الخاصة بمقدم الخدمة المعني. لا ينقل Hodler أي بيانات شخصية إلى هؤلاء المقدمين؛ بل يتصل متصفحك أو جهازك بهم مباشرة. ولا نتحكم في محتوى هذه المواقع التابعة لجهات خارجية أو في معالجة بياناتها.';

  @override
  String get privacyRightsTitle => 'حقوقك';

  @override
  String get privacyRightsBody =>
      'بموجب اللائحة العامة لحماية البيانات GDPR وقوانين الخصوصية المعمول بها، لديك الحق في الوصول إلى بياناتك الشخصية أو تصحيحها أو حذفها، وتصدير بياناتك، والاعتراض على معالجة البيانات. لممارسة هذه الحقوق، تواصل معنا عبر مستودع GitHub الخاص بنا.';

  @override
  String get privacyChangesTitle => 'التغييرات على هذه السياسة';

  @override
  String get privacyChangesBody =>
      'قد نقوم بتحديث سياسة الخصوصية هذه من وقت لآخر. سنُبلغك بأي تغييرات من خلال نشر السياسة الجديدة داخل التطبيق. استمرار استخدام Hodler بعد التغييرات يُعد قبولًا منك.';

  @override
  String get privacyContactTitle => 'التواصل';

  @override
  String get privacyContactBody =>
      'للأسئلة حول سياسة الخصوصية هذه، يرجى فتح issue في مستودع GitHub الخاص بنا.';

  @override
  String get currentPasswordHint => 'أدخل كلمة المرور الحالية';

  @override
  String get newPasswordHint => 'أدخل كلمة المرور الجديدة';

  @override
  String get confirmNewPasswordHint => 'أكد كلمة المرور الجديدة';

  @override
  String get pleaseEnterCurrentPassword => 'يرجى إدخال كلمة المرور الحالية';

  @override
  String get pleaseEnterNewPassword => 'يرجى إدخال كلمة مرور جديدة';

  @override
  String get passwordAtLeast8Characters =>
      'يجب أن تكون كلمة المرور 8 أحرف على الأقل';

  @override
  String get pleaseConfirmNewPassword => 'يرجى تأكيد كلمة المرور الجديدة';

  @override
  String get passwordsDoNotMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get enterDisplayName => 'أدخل اسم العرض';

  @override
  String get pleaseEnterDisplayName => 'يرجى إدخال اسم عرض';

  @override
  String get avatarUploadComingSoon => 'رفع الصورة الرمزية قريبًا';

  @override
  String get yearlyPerformance => 'الأداء السنوي';

  @override
  String get netGainsLossesPerYear => 'صافي الأرباح/الخسائر لكل سنة';

  @override
  String get portfolioTitle => 'المحفظة';

  @override
  String get online => 'متصل';

  @override
  String get offline => 'غير متصل';

  @override
  String get live => 'مباشر';

  @override
  String get totalBitcoin => 'إجمالي البيتكوين';

  @override
  String get totalPL => 'إجمالي الربح/الخسارة';

  @override
  String get btcPrice => 'سعر BTC';

  @override
  String get avgCost => 'متوسط التكلفة';

  @override
  String get netInvested => 'صافي الاستثمار';

  @override
  String get taxFreeAmount => 'المبلغ المعفى من الضرائب';

  @override
  String get totalBitcoinTooltip =>
      'البيتكوين الذي حصلت عليه عبر عمليات الشراء ناقص البيتكوين المبيع. لا تُحتسب معاملات المحفظة إلا إذا كانت المحفظة محددة كاستثمار.';

  @override
  String get totalPlTooltip =>
      'قيمة المحفظة الحالية ناقص صافي المبلغ المستثمر. النسبة هي العائد مقارنةً بصافي المستثمر.';

  @override
  String get btcPriceTooltip =>
      'سعر السوق الحالي لبيتكوين واحد بعملة العرض الخاصة بك.';

  @override
  String get avgCostTooltip =>
      'متوسط تكلفتك المرجّح: صافي الاستثمار مقسومًا على البيتكوين الذي لا تزال تملكه. هذا هو سعر التعادل الخاص بك.';

  @override
  String get netInvestedTooltip =>
      'العملة الورقية المنفقة على الشراء ناقص العملة المستلمة من البيع.';

  @override
  String get taxFreeAmountTooltip =>
      'المبلغ النقدي الذي يمكنك سحبه معفى من الضريبة اليوم ببيع البيتكوين الذي احتفظت به أطول من فترة الإعفاء الضريبي.';

  @override
  String get netBtcTooltip =>
      'صافي البيتكوين المكتسب عبر الشراء والبيع. لا تُحتسب تحويلات المحفظة إلا إذا كانت المحفظة محددة كاستثمار.';

  @override
  String get netFiatTooltip =>
      'صافي العملة الورقية المستثمرة: الشراء ناقص البيع.';

  @override
  String get portfolioValueTooltip =>
      'القيمة السوقية لبيتكوين الخاص بك بالسعر الحالي.';

  @override
  String get gain => 'ربح';

  @override
  String get loss => 'خسارة';

  @override
  String get viewLedger => 'عرض السجل';

  @override
  String get browseLedgerDescription =>
      'تصفح السجل الكامل لعمليات الشراء والبيع والتحويل عبر جميع المصادر.';

  @override
  String yearPerformanceTitle(int year) {
    return 'أداء سنة $year';
  }

  @override
  String get netGain => 'صافي الربح';

  @override
  String get netLoss => 'صافي الخسارة';

  @override
  String get fiscalYear => 'السنة المالية';

  @override
  String get portfolioValueMonthly => 'قيمة المحفظة · شهرياً';

  @override
  String get chartMonthlySubtitle => 'ما يعادل سعر الإغلاق لـ 12 شهراً في ';

  @override
  String transactionsInYear(Object year) {
    return 'المعاملات في $year';
  }

  @override
  String get transactionsInYearSubtitle =>
      'جميع عمليات الشراء والبيع والتحويل المسجلة في هذه السنة المالية.';

  @override
  String get fiatPriceLabel => 'السعر النقدي:';

  @override
  String get synced => 'متزامن';

  @override
  String get syncing => 'جارٍ المزامنة';

  @override
  String get syncFailed => 'فشلت المزامنة';

  @override
  String get invalidWalletAddress => 'عنوان محفظة غير صالح';

  @override
  String get retrySync => 'إعادة محاولة المزامنة';

  @override
  String get syncFailedGeneric =>
      'تعذرت مزامنة المحفظة. تحقق من الاتصال بخادم Esplora/mempool وحاول مرة أخرى.';

  @override
  String get syncFailedProvider =>
      'تعذر على Hodler مزامنة هذه المحفظة. تحقق من أن العنوان صالح وأن خادم Esplora/mempool متاح، ثم حاول مرة أخرى.';

  @override
  String get syncFailedInvalidAddress =>
      'هذا ليس عنوان بيتكوين صالحًا. أزل هذه المحفظة وأعد توصيلها بالعنوان الصحيح.';

  @override
  String get syncFailedHistoryMismatch =>
      'لا تتطابق المعاملات المستوردة مع رصيد المحفظة. حاول المزامنة مرة أخرى.';

  @override
  String get retryRequestFailed =>
      'تعذر بدء محاولة مزامنة جديدة. حاول مرة أخرى بعد قليل.';

  @override
  String get watchOnly => 'للمراقبة فقط';

  @override
  String get publicAddress => 'العنوان العام';

  @override
  String get publicAddresses => 'العناوين العامة';

  @override
  String addressesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنواناً',
      two: 'عنوانان',
      one: 'عنوان واحد',
    );
    return '$_temp0';
  }

  @override
  String get showAllAddresses => 'عرض جميع العناوين';

  @override
  String get primaryAddress => 'أساسي';

  @override
  String get noAddresses => 'لا يوجد عنوان مسجل';

  @override
  String get showQrCode => 'إظهار رمز QR';

  @override
  String get network_label => 'الشبكة';

  @override
  String get derivation => 'الاشتقاق';

  @override
  String get recentActivity => 'النشاط الأخير';

  @override
  String get ledger => 'دفتر';

  @override
  String get transactionLedgerDescription =>
      'سجل موحد لكل عملية شراء وبيع وحركة على السلسلة عبر جميع مصادرك المتصلة.';

  @override
  String get netBtc => 'صافي BTC';

  @override
  String get netFiat => 'صافي العملة الورقية';

  @override
  String get searchTransactionsHint => 'بحث عن معرف، مصدر، تجزئة...';

  @override
  String get transactionColumn => 'المعاملة';

  @override
  String get valueColumn => 'القيمة';

  @override
  String showingTransactionsCount(int count, int total) {
    return 'عرض $count من $total معاملة';
  }

  @override
  String get statusOK => 'موافق';

  @override
  String get totalProceeds => 'إجمالي العوائد';

  @override
  String get totalCost => 'إجمالي التكلفة';

  @override
  String get netMoved => 'صافي المنقول';

  @override
  String get unitPrice => 'سعر الوحدة';

  @override
  String get onChain => 'على السلسلة';

  @override
  String get txHash => 'تجزئة المعاملة';

  @override
  String get copiedToClipboard => 'تم النسخ إلى الحافظة';

  @override
  String get viewOnExplorer => 'عرض في المستكشف';

  @override
  String get verifiedAgainstSourceLedger => 'تم التحقق مقابل دفتر المصدر';

  @override
  String get closeAction => 'إغلاق';

  @override
  String get newest => 'الأحدث';

  @override
  String get oldest => 'الأقدم';

  @override
  String get highAmount => 'الأعلى';

  @override
  String get lowAmount => 'الأدنى';

  @override
  String get amountSection => 'المبلغ';

  @override
  String get openIssueOnGithub => 'فتح issue على GitHub';

  @override
  String get communityAndSupport => 'المجتمع والدعم';

  @override
  String get githubStarTitle => 'أضف نجمة إلى Hodler على GitHub';

  @override
  String get githubStarSubtitle =>
      'Hodler مجاني ومفتوح المصدر. إضافة نجمة تساعد الآخرين على اكتشاف المشروع وتحفز التطوير المستمر.';

  @override
  String get githubStarButton => 'إضافة نجمة على GitHub';

  @override
  String get donateTitle => 'ادعم Hodler';

  @override
  String get donateSubtitle =>
      'إذا كان Hodler يساعدك في متابعة محفظتك، يمكنك شكره بالطريقة التي تناسبك.';

  @override
  String get donationLegalNote =>
      'دعم تطوعي فقط. هذا ليس تبرعًا معفى من الضرائب ولا يمنح الحق في أي سلع أو خدمات. يظل Hodler مجانيًا ويعمل بكامل وظائفه دون دعم. تفتح أزرار القهوة وKo-fi وPatreon وLiberapay مواقع buymeacoffee.com (Buy Me a Coffee، الولايات المتحدة) أو ko-fi.com (Ko-fi) أو patreon.com (Patreon) أو liberapay.com (Liberapay) في متصفحك، حيث تنطبق سياسة الخصوصية وشروط ذلك المزود. يعرض زر البيتكوين عنوان السلسلة لهذه النسخة في نافذة حوار؛ ولا يعالج Hodler الدفع.';

  @override
  String get externalLinkOpenFailed =>
      'تعذر فتح الرابط. يرجى المحاولة مرة أخرى.';

  @override
  String get genericErrorMessage => 'حدث خطأ ما. يُرجى المحاولة مرة أخرى.';

  @override
  String get serverUrlHint =>
      'يمكن للخوادم المستضافة ذاتيًا استخدام http:// على شبكتك المحلية. ويجب استخدام https:// للعناوين العامة.';

  @override
  String get close => 'إغلاق';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get syncTransactions => 'مزامنة المعاملات';

  @override
  String get selectDate => 'اختيار التاريخ';

  @override
  String get pasteAddress => 'لصق العنوان';

  @override
  String get avatarColorOption => 'لون الصورة الرمزية';

  @override
  String get avatarIconOption => 'رمز الصورة الرمزية';

  @override
  String get useWalletLogo => 'استخدام شعار المحفظة';

  @override
  String get discardChangesTitle => 'هل تريد تجاهل التغييرات؟';

  @override
  String get discard => 'تجاهل';

  @override
  String get selectWalletHint => 'اختر كيفية ربط محفظة البيتكوين.';

  @override
  String get walletTypeBitbox => 'BitBox';

  @override
  String get walletTypeLedger => 'Ledger';

  @override
  String get walletTypeTrezor => 'Trezor';

  @override
  String get walletTypeColdcard => 'Coldcard';

  @override
  String get walletTypeKeystone => 'Keystone';

  @override
  String get walletTypeLiana => 'Liana';

  @override
  String get walletTypeCake => 'Cake';

  @override
  String get walletTypeTrust => 'Trust';

  @override
  String get walletMethodBitbox => 'Descriptor من تطبيق BitBox';

  @override
  String get walletMethodColdcard => 'Descriptor من الجهاز مباشرة';

  @override
  String get walletMethodCoordinator => 'xpub عبر منسّق';

  @override
  String get walletMethodKeystone => 'xpub عبر QR أو microSD';

  @override
  String get walletMethodLiana => 'ملف Descriptor بصيغة Miniscript';

  @override
  String get walletMethodManual => 'الصق عنوان استلام';

  @override
  String get walletTypeManual => 'إدخال يدوي';

  @override
  String get enterAddressManually => 'أدخل عنوان المحفظة يدويًا';

  @override
  String get walletManualHint =>
      'انسخ عنوان الاستلام من تطبيق المحفظة والصقه أدناه.';

  @override
  String get bitboxDefaultWalletName => 'محفظة BitBox';

  @override
  String get walletDescriptorLabel => 'Descriptor (wpkh) أو xpub';

  @override
  String get walletDescriptorHint =>
      'الصق Descriptor أو xpub الخاص بهذه المحفظة';

  @override
  String get walletDescriptorHelper =>
      'استخدم Descriptor Native SegWit (يبدأ بـ wpkh) أو المفتاح العام الموسّع. للقراءة فقط: يقرأ Hodler الأرصدة ولا يمكنه إنفاق الأموال.';

  @override
  String get walletInstructionsTitle => 'أين تجده';

  @override
  String get bitboxInstructions =>
      'في تطبيق BitBox، اختر حساب البيتكوين، وافتح Account info → View account details، ثم انسخ Descriptor (wpkh) أو Extended public key. يتيح هذا المفتاح للقراءة فقط لـ Hodler قراءة الأرصدة والعناوين دون الجهاز، ولا يمكنه إنفاق الأموال.';

  @override
  String get coldcardInstructions =>
      'على الجهاز، افتح Advanced/Tools → Export Wallet → Descriptor، واختر حسابك ثم Segwit P2WPKH، وصدّر إلى بطاقة SD أو قرص افتراضي أو QR. الصق سلسلة wpkh() الكاملة مع checksum.';

  @override
  String get ledgerInstructions =>
      'لا يصدر Ledger سوى xpub الخاص بالحساب. صِله بمنسّق مثل Sparrow أو Specter أو Entropy Lab، وصدّر xpub عند m/84\'/0\'/0\' ووافق عليه على الجهاز. الصق Descriptor الذي يبنيه المنسّق أو xpub نفسه.';

  @override
  String get trezorInstructions =>
      'صِل Trezor بمنسّق مثل Sparrow أو Specter لتصدير xpub عند m/84\'/0\'/0\'، أو نفّذ trezorctl btc get-descriptor -t wpkh -n 0. الصق Descriptor أو xpub وأكّد التصدير على الجهاز.';

  @override
  String get keystoneInstructions =>
      'في Keystone، افتح Receive BTC → […] → Export xPub لعرض xpub كرمز QR، أو صدّره إلى microSD. الصق xpub أو Descriptor بصيغة wpkh() الذي يبنيه منسّق مثل Sparrow أو Specter أو Nunchuk.';

  @override
  String get lianaInstructions =>
      'في Liana، افتح Settings → Wallet → Export descriptor واحفظ الملف. الصق محتواه. محافظ Liana ذات مسار استرداد تصدّر Miniscript؛ استورد Descriptor بصيغة wpkh() لمحفظة بمفتاح واحد.';

  @override
  String get changeWallet => 'تغيير المحفظة';

  @override
  String get netOfBuysAndTransfers => 'صافي عمليات الشراء والتحويلات';

  @override
  String get aes256Encrypted => 'مشفّر بـ AES-256';

  @override
  String get backToLogin => 'العودة إلى تسجيل الدخول';

  @override
  String get twoFactorRequiredTitle => 'المصادقة الثنائية';

  @override
  String get twoFactorRequiredDescription =>
      'أدخل الرمز المكوّن من 6 أرقام من تطبيق المصادقة لإكمال تسجيل الدخول.';

  @override
  String get twoFactorEnterCode => 'رمز المصادقة';

  @override
  String get twoFactorRecoveryCode => 'رمز الاسترداد';

  @override
  String get twoFactorVerify => 'تحقق';

  @override
  String get twoFactorUseRecoveryCode => 'استخدام رمز استرداد';

  @override
  String get twoFactorUseTotpCode => 'استخدام رمز من تطبيق المصادقة';

  @override
  String get twoFactorInvalidCode =>
      'هذا الرمز غير صالح. يرجى المحاولة مرة أخرى.';

  @override
  String get twoFactorChallengeExpired =>
      'انتهت جلسة التحقق. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get twoFactorTooManyAttempts =>
      'محاولات كثيرة جدًا. يرجى الانتظار قليلًا والمحاولة مرة أخرى.';

  @override
  String get twoFactorDisabled => 'المصادقة الثنائية معطّلة';

  @override
  String get twoFactorNotEnabledDescription =>
      'احمِ حسابك بتطبيق مصادقة. ستتلقى أيضًا رموز استرداد تُستخدم مرة واحدة.';

  @override
  String get twoFactorSetUp => 'إعداد تطبيق المصادقة';

  @override
  String get twoFactorSetupTitle => 'أعدّ تطبيق المصادقة الخاص بك';

  @override
  String get twoFactorSetupDescription =>
      'امسح رمز QR بتطبيق المصادقة، ثم أدخل الرمز المكوّن من 6 أرقام الذي يعرضه.';

  @override
  String get twoFactorScanQr => 'امسح رمز QR هذا بتطبيق المصادقة.';

  @override
  String get twoFactorManualKey => 'لا يمكنك المسح؟ أدخل هذا المفتاح يدويًا:';

  @override
  String get twoFactorCopyKey => 'نسخ المفتاح';

  @override
  String get twoFactorConfirmCode => 'الرمز المكوّن من 6 أرقام';

  @override
  String get twoFactorEnable => 'تفعيل المصادقة الثنائية';

  @override
  String get twoFactorRecoveryCodesTitle => 'احفظ رموز الاسترداد';

  @override
  String get twoFactorRegenerateRecoveryCodes => 'إعادة إنشاء رموز الاسترداد';

  @override
  String get twoFactorRecoveryCodesWarning =>
      'يمكن استخدام كل من هذه الرموز مرة واحدة لتسجيل الدخول إذا فقدت الوصول إلى تطبيق المصادقة.';

  @override
  String get twoFactorCopyAll => 'نسخ جميع الرموز';

  @override
  String get twoFactorRecoveryCodesShownOnce =>
      'تُعرض هذه الرموز مرة واحدة فقط. احفظها في مكان آمن.';

  @override
  String get twoFactorDone => 'تم';

  @override
  String get twoFactorEnabled => 'المصادقة الثنائية مفعّلة';

  @override
  String get twoFactorEnabledDescription =>
      'سيُطلب منك رمز من تطبيق المصادقة عند تسجيل الدخول.';

  @override
  String get twoFactorRecoveryCodesRemaining => 'رموز الاسترداد المتبقية';

  @override
  String get twoFactorDisableTitle => 'تعطيل المصادقة الثنائية';

  @override
  String get twoFactorDisableConfirm => 'تعطيل';

  @override
  String get twoFactorDisableDialogDescription =>
      'بعد الآن ستسجّل الدخول بكلمة المرور فقط. أكّد كلمة المرور ورمز المصادقة الحالي المكوّن من 6 أرقام.';

  @override
  String get twoFactorPasswordToDisable => 'كلمة المرور';

  @override
  String get twoFactorCodeToDisable => 'رمز المصادقة';

  @override
  String get twoFactorRegenerateDialogDescription =>
      'أدخل رمز مصادقة أو استرداد حالي لاستبدال رموز الاسترداد.';

  @override
  String get twoFactorCurrentCode => 'الرمز الحالي';

  @override
  String get twoFactorSetupFailed =>
      'تعذّر بدء إعداد المصادقة الثنائية. يرجى المحاولة مرة أخرى.';

  @override
  String get twoFactorEnableFailed =>
      'تعذّر تفعيل المصادقة الثنائية. يرجى المحاولة مرة أخرى.';

  @override
  String get twoFactorDisableFailed =>
      'تعذّر تعطيل المصادقة الثنائية. يرجى المحاولة مرة أخرى.';

  @override
  String get twoFactorRecoveryCodesFailed =>
      'تعذّر تحديث رموز الاسترداد. يرجى المحاولة مرة أخرى.';

  @override
  String get twoFactorInvalidPassword => 'كلمة المرور هذه غير صحيحة.';

  @override
  String get authInvalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get authLoginFailed =>
      'تعذّر تسجيل الدخول. يرجى التحقق من بيانات الاعتماد والمحاولة مرة أخرى.';

  @override
  String get authRegistrationFailed => 'تعذّر التسجيل. يرجى المحاولة مرة أخرى.';

  @override
  String get authTwoFactorStartFailed =>
      'تعذّر بدء المصادقة الثنائية. يرجى المحاولة مرة أخرى.';

  @override
  String get authUnexpectedError =>
      'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';

  @override
  String get authRequestTimeout =>
      'انتهت مهلة الطلب. يرجى التحقق من اتصالك بالإنترنت والمحاولة مرة أخرى.';

  @override
  String get authServerUnreachable =>
      'تعذّر الوصول إلى الخادم. تحقّق من اتصالك بالإنترنت أو عنوان الخادم وحاول مرة أخرى.';

  @override
  String get authServerUnavailable =>
      'الخادم غير متاح مؤقتًا. يرجى المحاولة مرة أخرى لاحقًا.';

  @override
  String get authResourceNotFound =>
      'لم يتم العثور على المورد. يرجى المحاولة مرة أخرى لاحقًا.';

  @override
  String get authRequestCancelled => 'تم إلغاء الطلب. يرجى المحاولة مرة أخرى.';

  @override
  String get authTooManyAttempts =>
      'محاولات كثيرة جدًا. يرجى الانتظار قليلًا ثم المحاولة مرة أخرى.';

  @override
  String get authUserCreated => 'تم تسجيل المستخدم بنجاح!';

  @override
  String get hideValues => 'إخفاء القيم';

  @override
  String get showValues => 'إظهار القيم';

  @override
  String get valuesHidden => 'القيم مخفية';

  @override
  String get landingNavProduct => 'المنتج';

  @override
  String get landingNavPrivacy => 'الخصوصية';

  @override
  String get landingNavIntegrations => 'التكاملات';

  @override
  String get landingNavFaq => 'الأسئلة الشائعة';

  @override
  String get landingOpenApp => 'افتح Hodler';

  @override
  String get landingOpenAppShort => 'افتح التطبيق';

  @override
  String get landingViewGithub => 'عرض على GitHub';

  @override
  String get landingHeroTitleLead => 'بيتكوينك.';

  @override
  String get landingHeroTitleAccent => 'في منظور واضح.';

  @override
  String get landingHeroBody =>
      'تابع كل محفظة ومنصة في محفظة استثمارية خاصة واحدة. اعرف ما تملك، وكم كلّفك، وما يمكنك بيعه دون ضرائب — من دون تسليم أرقامك إلى مزوّد.';

  @override
  String get landingTrustSelfHosted => 'قابل للاستضافة الذاتية';

  @override
  String get landingTrustWatchOnly => 'للقراءة فقط';

  @override
  String get landingTrustOpenSource => 'مفتوح المصدر';

  @override
  String get landingIllustrative =>
      'بيانات توضيحية — أرقامك الحقيقية تأتي من خادمك.';

  @override
  String get landingWallets => 'المحافظ';

  @override
  String get landingIntegrationsTitle => 'محافظك ومنصاتك. اربطها كما هي.';

  @override
  String get landingIntegrationsBody =>
      'اربط المحافظ للقراءة فقط، وأضف أي عنوان بيتكوين، أو اربط حساب منصة بمفاتيح API للقراءة فقط. لا يطلب Hodler أبدًا عبارة استرداد أو مفتاحًا خاصًا أو توقيعًا.';

  @override
  String get landingIntegrationsPrev => 'التكاملات السابقة';

  @override
  String get landingIntegrationsNext => 'التكاملات التالية';

  @override
  String get landingAnyAddress => 'أي عنوان بيتكوين';

  @override
  String get landingHowConnectionsWork => 'كيف تعمل الاتصالات';

  @override
  String get landingFeaturesTitle => 'وضوح أكبر في كل خطوة.';

  @override
  String get landingFeature1Title => 'كل ساتوشي. صورة واحدة واضحة.';

  @override
  String get landingFeature1Body =>
      'الرصيد، ومتوسط التكلفة، والربح والخسارة، وصافي الاستثمار، والأداء السنوي، كلها في بطاقة واحدة تتابع السعر المباشر.';

  @override
  String get landingFeature1Point1 =>
      'قيمة المحفظة والربح/الخسارة، مع النسبة بجانب المبلغ';

  @override
  String get landingFeature1Point2 =>
      'متوسط التكلفة وصافي الاستثمار للمحفظة بأكملها';

  @override
  String get landingFeature1Point3 => 'الربح والخسارة لكل سنة، سنة بعد سنة';

  @override
  String get landingFeature2Title => 'السجل كاملًا. من كل مصدر.';

  @override
  String get landingFeature2Body =>
      'الإدخالات اليدوية، وتداولات المنصات، ونشاط المحافظ على السلسلة في سجل واحد قابل للتصفية. افتح أي صف لرؤية التفاصيل أو ملاحظة أو مستكشف الكتل.';

  @override
  String get landingFeature2Point1 => 'صفِّ حسب السنة أو النوع أو المنصة';

  @override
  String get landingFeature2Point2 =>
      'تبقى صفوف السلسلة للقراءة فقط ما دامت المحفظة متصلة';

  @override
  String get landingFeature2Point3 =>
      'عدّل ملاحظات المحفظة من دون تحويل صف على السلسلة إلى صفقة يدوية';

  @override
  String get landingFeature3Title => 'اعرف ما يمكنك بيعه معفى من الضرائب.';

  @override
  String get landingFeature3Body =>
      'حدّد فترة الاحتفاظ المعتمدة في بلدك. يطبّقها Hodler على سجلك ويعرض المبلغ بالعملة الورقية الذي يمكنك صرفه اليوم معفى من الضرائب.';

  @override
  String get landingFeature3Point1 =>
      'سنة واحدة، أو خمس سنوات، أو بلا حد أدنى، أو خاضع للضريبة دائمًا';

  @override
  String get landingFeature3Point2 =>
      'يتبع المبلغ المعفى سعر البيتكوين المباشر';

  @override
  String get landingFeature3Point3 =>
      'نقرة واحدة تخفي كل أرقام محفظتك في التطبيق';

  @override
  String get landingEverywhereTitleLead => 'محفظة واحدة.';

  @override
  String get landingEverywhereTitleAccent => 'كل شاشة.';

  @override
  String get landingEverywhereBody =>
      'على مكتبك أو أثناء التنقل. كل شاشة تقرأ من الخادم نفسه، فلا يختلف السجل أو الرسم البياني أو الرقم الضريبي أبدًا.';

  @override
  String get landingEverywhereWeb => 'تطبيق الويب (PWA)';

  @override
  String get landingEverywhereAndroid => 'أندرويد (APK)';

  @override
  String get landingEverywhereAlt =>
      'المحفظة نفسها على الحاسوب واللوحي والهاتف.';

  @override
  String get landingTaxFreeAmount => 'المبلغ المعفى من الضرائب';

  @override
  String get landingHoldingPeriod => 'فترة الاحتفاظ';

  @override
  String get landingHoldingNone => 'بلا حد أدنى';

  @override
  String get landingHoldingOneYear => 'سنة واحدة';

  @override
  String get landingHoldingFiveYears => 'خمس سنوات';

  @override
  String get landingOfPortfolio => 'من المحفظة';

  @override
  String get landingPrivacyToggle => 'تبديل وضع الخصوصية';

  @override
  String get landingPrivacyDemo =>
      'جرّبه — وضع الخصوصية على بعد نقرة واحدة في التطبيق.';

  @override
  String get landingPrivacyTitle => 'خادمك. مفاتيحك. أرقامك.';

  @override
  String get landingPrivacyBody =>
      'لا يملك Hodler حسابًا لدينا، ولا إعلانات ولا جدار دفع. يطلب عنوان واجهة Hodler API ثم يتحدث مع ذلك الخادم فقط. شغّل نسختك الخاصة أو استخدم نسخة تثق بها.';

  @override
  String get landingPrivacyPoint1Title => 'للقراءة فقط بالتصميم';

  @override
  String get landingPrivacyPoint1Body =>
      'وصفات عامة ومفاتيح عامة موسعة وعناوين فقط. بلا توقيع وبلا عبارات استرداد.';

  @override
  String get landingPrivacyPoint2Title => 'استضافة ذاتية عندما تريد';

  @override
  String get landingPrivacyPoint2Body =>
      'تُنشر نسخة الويب كصورة Docker. ويقبل تطبيق Android أي عنوان خادم.';

  @override
  String get landingPrivacyPoint3Title => 'خاص افتراضيًا';

  @override
  String get landingPrivacyPoint3Body =>
      'وضع الخصوصية يخفي أرقام محفظتك ورسومها البيانية وشارات الربح/الخسارة في التطبيق.';

  @override
  String get landingReadSource => 'اقرأ الكود';

  @override
  String get landingLanguagesTitle => 'اثنتا عشرة عملة. خمس لغات. بيتكوين واحد.';

  @override
  String get landingLanguagesBody =>
      'اقرأ كل رقم بالعملة الورقية التي تفكر بها. الواجهة متاحة بالإنجليزية والألمانية والإسبانية والفارسية والعربية، مع تخطيط كامل من اليمين إلى اليسار.';

  @override
  String get landingCurrencies => 'العملات';

  @override
  String get landingLanguages => 'اللغات';

  @override
  String get landingLanguageNote => 'يتابع التطبيق كله اللغة التي تختارها هنا.';

  @override
  String get landingFaqTitle => 'أمور قليلة تستحق المعرفة.';

  @override
  String get landingFaqConnectionsQ => 'كيف تعمل الاتصالات؟';

  @override
  String get landingFaqConnectionsA =>
      'اختر محفظة أو بورصة، ثم الصق ما تمنحك إياه: وصف المحفظة أو مفتاحها العام الموسع، أو أي عنوان بيتكوين، أو مفاتيح API للقراءة فقط لمنصة مدعومة. يمرر Hodler ذلك إلى خادمك، الذي يقرأ الأرصدة والسجل من السلسلة أو من البورصة.\n\nلا يمر عبر Hodler أي شيء قادر على إنفاق عملة: لا عبارة استرداد، ولا مفتاح خاص، ولا توقيع. احذف أي اتصال وقتما تشاء، وألغِ مفتاح البورصة هناك لقطعه من المصدر.';

  @override
  String get landingFaq1Q => 'هل يجب أن أشغّل خادمي الخاص؟';

  @override
  String get landingFaq1A =>
      'يحتاج Hodler إلى واجهة Hodler API. وجّه التطبيق إلى نسخة تديرها أو تثق بها؛ لا يوجد حساب معنا، ولا يُرسل شيء إلى أي مكان آخر.';

  @override
  String get landingFaq2Q => 'هل يرى Hodler مفاتيحي يومًا؟';

  @override
  String get landingFaq2A =>
      'لا. اتصالات المحافظ للقراءة فقط: وصف أو مفتاح عام موسع أو عنوان واحد. لا يطلب Hodler أبدًا عبارة استرداد أو مفتاحًا خاصًا أو توقيعًا.';

  @override
  String get landingFaq3Q => 'كم يكلف؟';

  @override
  String get landingFaq3A =>
      'لا شيء. Hodler مجاني ومفتوح المصدر. إذا استضفته بنفسك، فأنت تدفع فقط ثمن الجهاز.';

  @override
  String get landingFaq4Q => 'هل رقم الضريبة نصيحة ضريبية؟';

  @override
  String get landingFaq4A =>
      'لا. يتابع Hodler فترات الاحتفاظ ويعرض المبلغ الذي يمكنك بيعه معفى من الضرائب وفق الفترة التي تحددها. راجع قواعد بلدك مع مستشار مؤهل.';

  @override
  String get landingFaq5Q => 'أي العملات مدعومة؟';

  @override
  String get landingFaq5A =>
      'بيتكوين. بيتكوين فقط. بلا عملات بديلة أو رموز أو لوحة «كريبتو».';

  @override
  String get landingGithubTitle => 'مفتوح المصدر من البداية إلى النهاية.';

  @override
  String get landingGithubBody =>
      'اقرأ كل سطر قبل أن تأتمنه على رقم. يُطوَّر Hodler في العلن؛ المشكلات وطلبات الدمج مرحّب بها.';

  @override
  String get landingStarGithub => 'أضف نجمة على GitHub';

  @override
  String get landingReportIssue => 'أبلغ عن مشكلة';

  @override
  String get landingSupportTitle => 'ادعم المشروع';

  @override
  String get landingSupportBody =>
      'هودلر مجاني ومفتوح المصدر، بلا إعلانات ولا حساب ولا جدار دفع. إن وفّر عليك الوقت، فإن إكرامية لمرة واحدة تُبقي العمل مستمرًا. ولا شيء في التطبيق مقفل خلفها.';

  @override
  String get supportCoffeeButton => 'ادعمني بقهوة';

  @override
  String get landingSupportKofi => 'Ko-fi';

  @override
  String get supportBitcoinButton => 'تبرع';

  @override
  String get supportBitcoinTooltip => 'تبرع بالبيتكوين';

  @override
  String get donateBitcoinIntro =>
      'امسح رمز QR أو افتح محفظة البيتكوين. يمكنك اختياريًا تعبئة مبلغ أدناه.';

  @override
  String get donateBitcoinSendWith => 'أرسل بالبيتكوين';

  @override
  String get donateBitcoinOnly => 'بيتكوين فقط · على السلسلة';

  @override
  String get donateBitcoinOpenInWallet => 'افتح في المحفظة';

  @override
  String get donateBitcoinCopyAddress => 'نسخ العنوان';

  @override
  String get donateBitcoinPrefillAmount => 'تعبئة مبلغ (اختياري)';

  @override
  String get donateBitcoinBtcAmount => 'مبلغ BTC';

  @override
  String get donateBitcoinQrLabel => 'رمز QR لعنوان التبرع بالبيتكوين';

  @override
  String donateBitcoinPresetBtc(String btc) {
    return '≈ $btc BTC';
  }

  @override
  String get supportKofiButton => 'ادعمني على Ko-fi';

  @override
  String get supportPatreonButton => 'ادعمني على Patreon';

  @override
  String get supportLiberapayButton => 'ادعمني على Liberapay';

  @override
  String get supportWaysButton => 'طرق الدعم';

  @override
  String get landingFinalTitle => 'شاهد البيتكوين بوضوح أكبر.';

  @override
  String get landingFinalBody =>
      'افتح Hodler، ووجّهه إلى خادمك، واستعد أرقامك.';

  @override
  String get landingFinalCta => 'افتح Hodler';

  @override
  String get landingGetCta => 'احصل على Hodler';

  @override
  String get landingGetTitle => 'شغّله بطريقتك.';

  @override
  String get landingGetBody =>
      'ثبّت تطبيق أندرويد على هاتفك، أو شغّل خادمًا بنقرة واحدة، أو ثبّت Hodler من متجر تطبيقات خادمك المنزلي. كل الطرق تشغّل الشيفرة المفتوحة المصدر نفسها.';

  @override
  String get landingGetMobileTitle => 'احصل على تطبيق الجوال';

  @override
  String get landingGetMobileBody =>
      'تطبيق أندرويد للهواتف والأجهزة اللوحية. نزّل ملف APK من GitHub، أو دع Obtainium يثبّته ويحدّثه من الإصدارات نفسها.';

  @override
  String get landingGetDeployTitle => 'انشر بنقرة واحدة';

  @override
  String get landingGetDeployBody =>
      'تشغّل منصة استضافة خادم Hodler الخاص بك مع قاعدة البيانات والمفاتيح جاهزة. النسخة ملكك؛ والمنصة تدير الجهاز فقط.';

  @override
  String get landingGetStoresTitle => 'متوفر على';

  @override
  String get landingGetStoresBody =>
      'هل لديك خادم منزلي؟ ثبّت Hodler من متجر تطبيقاته المجتمعي واحتفظ بأرقامك على أجهزة تملكها.';

  @override
  String get landingDesktopTitle => 'احصل على تطبيق سطح المكتب';

  @override
  String get landingDesktopBody =>
      'مثبّتات لنظامي Windows وmacOS وLinux. تتضمن نسخة All-in-One خادمها المحلي وقاعدة بياناتها؛ يتصل Client بخادم تشغّله بالفعل.';

  @override
  String landingDesktopLatestVersion(String version) {
    return 'أحدث إصدار $version';
  }

  @override
  String get landingDesktopLatestRelease => 'أحدث إصدار على GitHub';

  @override
  String get landingDesktopWindows => 'Windows';

  @override
  String get landingDesktopMacos => 'macOS';

  @override
  String get landingDesktopLinux => 'Linux';

  @override
  String get landingDesktopAllInOneTitle => 'All-in-One';

  @override
  String get landingDesktopRecommended => 'موصى به';

  @override
  String get landingDesktopAllInOneBody =>
      'تطبيق Hodler لسطح المكتب مع خادمه المحلي وقاعدة بيانات PostgreSQL الخاصة به. يبقى ملفك على هذا الجهاز.';

  @override
  String get landingDesktopClientTitle => 'عميل سطح المكتب';

  @override
  String get landingDesktopClientBody =>
      'تطبيق سطح المكتب فقط. صله بخادم Hodler تشغّله بالفعل.';

  @override
  String get landingDesktopArchX64 => 'x64';

  @override
  String get landingDesktopArchArm64 => 'ARM64';

  @override
  String landingDesktopDownload(String format) {
    return 'تنزيل $format';
  }

  @override
  String get landingDesktopChecksums => 'مجاميع SHA256';

  @override
  String get landingDesktopAllReleases => 'جميع الإصدارات';

  @override
  String get landingBadgeGetItOn => 'احصل عليه من';

  @override
  String get landingBadgeDeployOn => 'انشره على';

  @override
  String get landingBadgeAvailableOn => 'متوفر على';

  @override
  String get landingBadgeComingSoon => 'قريبًا';

  @override
  String get landingBadgeVoteFor => 'صوّت لـ';

  @override
  String get landingSiteFinalBody =>
      'ثبّت التطبيق، وشغّل خادمك الخاص، واستعد أرقامك.';

  @override
  String get landingFooterSource => 'المصدر';

  @override
  String get landingFooterBitcoinOnly => 'بيتكوين فقط.';

  @override
  String get landingFooterImpressum => 'بيانات قانونية';

  @override
  String get landingFooterTerms => 'شروط الاستخدام';

  @override
  String get impressumTitle => 'بيانات قانونية';

  @override
  String get impressumIntro => 'بيانات المشغّل لهذه النسخة من Hodler.';

  @override
  String get impressumOperatorLabel => 'المشغّل';

  @override
  String get impressumAddressLabel => 'العنوان';

  @override
  String get impressumContactLabel => 'التواصل';

  @override
  String get insights => 'رؤى';

  @override
  String get insightsHeadline => 'افهم ما يحرّك البيتكوين';

  @override
  String get insightsIntro =>
      'شرح مبسّط للرقم الذي تراه في لوحتك: أين يقف السعر، وكيف تكون مشاعر السوق، وما هي الساتوشي، ولماذا ينخفض المعروض كل أربع سنوات، وما يعنيه ذلك لممتلكاتك.';

  @override
  String get insightsPromoTitle => 'التعلّم والرؤى';

  @override
  String get insightsPromoBody =>
      'افهم بيتكوين من خلال أدلة واضحة وسياق السوق وإجابات على أسئلتك.';

  @override
  String get insightsPromoAction => 'استكشف الرؤى';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get insightsPriceNow => 'سعر البيتكوين الآن';

  @override
  String get insightsChange7d => '٧ أيام';

  @override
  String get insightsChange30d => '٣٠ يومًا';

  @override
  String get insightsChange1y => 'سنة واحدة';

  @override
  String get insightsPriceChartLabel => 'مخطط سعر البيتكوين';

  @override
  String get insightsPriceHistoryUnavailable => 'سجل الأسعار غير متاح';

  @override
  String get insightsSentimentTitle => 'الخوف والطمع';

  @override
  String get insightsSentimentIntro =>
      'أين يقف جمهور البيتكوين اليوم بين الخوف والطمع.';

  @override
  String get insightsSentimentNote => 'المصدر: alternative.me';

  @override
  String get insightsSentimentUnavailable =>
      'لا توجد قراءة الآن. تعود مع التحديث اليومي القادم.';

  @override
  String get insightsSentimentMeasured => 'آخر تحديث';

  @override
  String get insightsSentimentContrarian =>
      'يصف الجمهور لا السعر، وليس إشارة للتداول.';

  @override
  String get insightsSentimentExtremeFear => 'خوف شديد';

  @override
  String get insightsSentimentFear => 'خوف';

  @override
  String get insightsSentimentNeutral => 'محايد';

  @override
  String get insightsSentimentGreed => 'طمع';

  @override
  String get insightsSentimentExtremeGreed => 'طمع شديد';

  @override
  String get insightsSentimentExtremeFearMeaning =>
      'المستثمرون خائفون ويبيعون. يبلغ الخوف ذروته حين تنخفض الأسعار.';

  @override
  String get insightsSentimentFearMeaning =>
      'المستثمرون حذرون ويشترون أقل. الثقة في السوق ضعيفة.';

  @override
  String get insightsSentimentNeutralMeaning =>
      'المستثمرون منقسمون، فلا تميل المشاعر إلى أي جانب.';

  @override
  String get insightsSentimentGreedMeaning =>
      'المستثمرون واثقون ويشترون. يبلغ الطمع ذروته حين ترتفع الأسعار.';

  @override
  String get insightsSentimentExtremeGreedMeaning =>
      'المستثمرون في نشوة ويتدفقون للشراء بعد صعود طويل.';

  @override
  String get insightsNewsTitle => 'أخبار بيتكوين';

  @override
  String get insightsNewsIntro =>
      'عناوين من خلاصات بيتكوين التي تتابعها هذه النسخة، تُدمج وتُحدَّث هنا.';

  @override
  String get insightsNewsEmpty =>
      'لا توجد عناوين الآن. ستمتلئ هذه البطاقة فور الوصول إلى أي خلاصة.';

  @override
  String get insightsYourHoldings => 'ممتلكاتك';

  @override
  String get insightsAverageCost => 'متوسط التكلفة';

  @override
  String get insightsHoldingsAtPriceTitle => 'ممتلكاتك عند أي سعر';

  @override
  String get insightsHoldingsAtPriceIntro =>
      'اسحب لترى قيمة بيتكوينك بسعر آخر.';

  @override
  String insightsAtPrice(String price) {
    return 'بيتكوين عند $price';
  }

  @override
  String insightsNetInvestedNote(String amount) {
    return 'أودعت $amount.';
  }

  @override
  String get insightsHypotheticalNote =>
      'افتراض وليس تنبؤًا أو نصيحة. قد ينخفض البيتكوين كما يرتفع.';

  @override
  String get insightsSatsTitle => 'محوّل BTC ↔ ساتوشي';

  @override
  String get insightsSatsIntro =>
      '1 BTC = 100,000,000 ساتوشي. اعتبر الساتوشي بمثابة سنتات البيتكوين.';

  @override
  String get insightsSatsBitcoinLabel => 'بيتكوين';

  @override
  String get insightsSatsLabel => 'ساتوشي';

  @override
  String get insightsSatsFiatLabel => 'القيمة';

  @override
  String insightsSatsFiatLabelCurrency(String currency) {
    return 'القيمة بـ$currency';
  }

  @override
  String get insightsHalvingTitle => 'دورة الهالفينغ';

  @override
  String get insightsHalvingIntro =>
      'كل ٢١٠٬٠٠٠ كتلة — نحو أربع سنوات — يُنصَّف البيتكوين المدفوع للمعدّنين. المعروض الجديد ينكمش وفق جدول لا يمكن لأحد تعديله.';

  @override
  String get insightsHalvingReward => 'المكافأة';

  @override
  String get insightsHalvingPriceThen => 'السعر حينها';

  @override
  String get insightsHalvingPriceAfter => 'بعد ١٢ شهرًا';

  @override
  String get insightsNextHalving => 'الهالفينغ القادم';

  @override
  String get insightsNextHalvingValue => '≈ ٢٠٢٨ · الكتلة ١٬٠٥٠٬٠٠٠';

  @override
  String get insightsConceptsTitle => 'باختصار';

  @override
  String get insightsConceptPriceTitle => 'لماذا يتحرك السعر';

  @override
  String get insightsConceptPriceBody =>
      'لا تملك بيتكوين أرباحًا ولا إدارة. سعرها يأتي من العرض (سقفه ٢١ مليون عملة)، والطلب (صناديق المؤشرات والبورصات والمعدّنون والحائزون)، والسيولة (أسعار الفائدة والدولار)، والانتباه (الأخبار والتنظيم والمشاعر). معظم الحركات الحادة سببها الطلب والرفع المالي، لا جدول العرض.';

  @override
  String get insightsConceptSatoshiTitle => 'ما هي الساتوشي؟';

  @override
  String get insightsConceptSatoshiBody =>
      'أصغر وحدة من البيتكوين: ٠٫٠٠٠٠٠٠٠١ بيتكوين، سُمّيت على اسم ساتوشي ناكاموتو. الأسعار تُقتبس للعملة الكاملة، لكن يمكنك امتلاك وإرسال وتجميع كسور — ومعظم الناس لا يملكون بيتكوين كاملًا أبدًا.';

  @override
  String get insightsConceptHalvingTitle => 'ما هو الهالفينغ؟';

  @override
  String get insightsConceptHalvingBody =>
      'كل ٢١٠٬٠٠٠ كتلة تُنصَّف مكافأة إنتاج الكتلة، فيدخل بيتكوين جديد إلى التداول بوتيرة أبطأ في كل دورة. هذا كود لا سياسة: لا حكومة ولا شركة تستطيع تغيير الجدول.';

  @override
  String get insightsConceptSupplyTitle => 'لماذا ٢١ مليونًا؟';

  @override
  String get insightsConceptSupplyBody =>
      'السقف مكتوب في البروتوكول ويفرضه كل عقدة. إنه ندرة لا يستطيع أي بنك مركزي مجاراتها — لكن الندرة لا تعني الاستقرار، وقليل من الأسواق يحدد سعرها عدد قليل من البائعين.';

  @override
  String get insightsConceptSentimentTitle => 'ما هو مؤشر الخوف والطمع؟';

  @override
  String get insightsConceptSentimentBody =>
      'درجة من ٠ إلى ١٠٠ لمزاج جمهور البيتكوين. الدرجة المنخفضة تعني الخوف والبيع، والمرتفعة تعني الثقة والشراء. تقول كيف يشعر الجمهور، لا إلى أين يتجه السعر.';

  @override
  String get insightsConceptDashboardTitle => 'كيف تقرأ لوحتك';

  @override
  String get insightsConceptDashboardBody =>
      'قيمة المحفظة هي ما يساويه بيتكوينك بالسعر الحالي. صافي المستثمر هو ما دفعته شاملًا الرسوم. الأداء السنوي يقارن القيمة بين السنوات، لذا تؤثر فيه عمليات الشراء والبيع أيضًا. المبلغ المعفى من الضريبة هو الجزء الذي يمكنك بيعه دون ضريبة بعد مدة الاحتفاظ.';

  @override
  String get insightsDisclaimer =>
      'محتوى تعليمي فقط. هودلر ليس مستشارًا للاستثمار ولا يتنبأ بالأسعار.';

  @override
  String get insightsAllWalletsHint =>
      'كل ما هو متصل بهذه المحفظة. اسحب المحفظة لتعديلها أو فصلها.';

  @override
  String get insightsAllExchangesHint =>
      'كل ما هو متصل بهذه المحفظة. اسحب المنصة لفصلها.';

  @override
  String insightsBreakEven(String price) {
    return 'نقطة التعادل عند $price';
  }

  @override
  String get insightsSatsQuick => 'جرّب مبالغ سريعة';

  @override
  String get privacyDocTitle => 'سياسة الخصوصية';

  @override
  String get privacyDocLastUpdated => 'آخر تحديث: ديسمبر 2026';

  @override
  String get privacyDocIntro =>
      'Hodler متتبع لمحفظة البيتكوين مفتوح المصدر ويمكنك استضافته بنفسك. توضح هذه السياسة أي بيانات شخصية يعالجها تطبيق Hodler للويب وواجهة API، ولأي غرض، وما الحقوق التي تخولها لك اللائحة العامة لحماية البيانات (GDPR) في الاتحاد الأوروبي.';

  @override
  String get privacyDocContents => 'المحتوى';

  @override
  String get privacyDocScopeTitle => 'من هو المسؤول';

  @override
  String get privacyDocScopeBody =>
      'يعالج البيانات الشخصية مشغّل نسخة Hodler التي تستخدمها. وهو من يقرر أغراض المعالجة ووسائلها ويُعدّ المسؤول عن المعالجة بالمعنى المقصود في المادة 4(7) من GDPR.\n\nتُدار صفحة الهبوط العامة ومستودع المصدر المفتوح من قِبل القائم على المشروع. وإذا كنت تشغّل نسخة Hodler خاصة بك، فأنت المسؤول عن البيانات المخزنة فيها.';

  @override
  String get privacyDocWebsiteTitle => 'عند زيارة هذا الموقع';

  @override
  String get privacyDocWebsiteBody =>
      'يعالج خادم الويب الذي يقدّم Hodler تلقائيًا البيانات التي يرسلها متصفحك: عنوان IP، وتاريخ الطلب ووقته، والملف أو الواجهة المطلوبة، والصفحة المحيلة، والمتصفح ونظام التشغيل. وتسجّل واجهة API أيضًا بيانات وصفية عن الطلبات لاكتشاف إساءة الاستخدام.\n\nنستخدم هذه البيانات لتقديم الصفحة والحفاظ على أمن الخدمة وتشخيص الأعطال. الأساس القانوني هو المادة 6(1)(f) من GDPR (المصلحة المشروعة في تشغيل آمن وموثوق). ولا تُبنى منها ملفات تعريفية.\n\nتُحذف سجلات الخادم بعد 7 أيام، إلا إذا لزم الاحتفاظ بها مدة أطول للتحقيق في هجوم.';

  @override
  String get privacyDocStorageTitle => 'ملفات تعريف الارتباط والتخزين المحلي';

  @override
  String get privacyDocStorageBody =>
      'لا يستخدم Hodler ملفات تعريف ارتباط إعلانية أو تحليلية أو تتبّعية، ولا خدمات تحليل من جهات خارجية.\n\nيخزّن تطبيق الويب في متصفحك معلومات ضرورية تقنيًا فقط: عنوان API الذي اخترته، ورمز جلستك، وتفضيلات اللغة والمظهر. هذه البيانات لازمة لعمل التطبيق (المادة 6(1)(b) من GDPR والقسم 25(2) من قانون TDDDG الألماني) وتُحذف عند تسجيل الخروج أو مسح بيانات الموقع.\n\nولأنه لا تُستخدم ملفات تعريف ارتباط غير ضرورية، لا تظهر نافذة موافقة.';

  @override
  String get privacyDocAccountTitle => 'الحساب والمصادقة';

  @override
  String get privacyDocAccountBody =>
      'لاستخدام نسخة Hodler تنشئ حسابًا. نعالج بريدك الإلكتروني، وتجزئة (hash) لكلمة مرورك، وسرّ TOTP للمصادقة الثنائية إذا فعّلتها. وتُصرَّح الجلسات باستخدام رمز JWT.\n\nالأساس القانوني هو المادة 6(1)(b) من GDPR (تقديم الخدمة التي طلبتها). تبقى بيانات الحساب محفوظة حتى تحذف حسابك؛ وتخضع السجلات الأمنية للمدد المذكورة أعلاه.\n\nتُخزَّن كلمات المرور كتجزئة فقط ولا يمكن للمشغّل قراءتها.';

  @override
  String get privacyDocPortfolioTitle => 'بيانات المحفظة والاتصالات';

  @override
  String get privacyDocPortfolioBody =>
      'يخزّن Hodler ما تضيفه أو توصله لحساب محفظتك: المعاملات اليدوية (المبالغ والتواريخ والملاحظات)، ومفاتيح API للبورصات، وعناوين المحافظ، والمفاتيح العامة الموسّعة أو واصفات watch-only، والمعاملات المستوردة من الشبكة.\n\nتُطلب مفاتيح API للبورصات بصلاحيات قراءة فقط. وتستخدم اتصالات المحافظ العناوين العامة وxpubs والواصفات فقط؛ ولا يطلب Hodler أبدًا عبارة استرداد أو جهاز توقيع.\n\nالأساس القانوني هو المادة 6(1)(b) من GDPR. وتُحذف البيانات المستوردة مع المحفظة أو البورصة المتصلة ومع حسابك.';

  @override
  String get privacyDocRecipientsTitle => 'المستلمون والمعالجون';

  @override
  String get privacyDocRecipientsBody =>
      'قد يشمل تشغيل نسخة Hodler المستلمين التاليين:\n\n- مزوّد الاستضافة: يستضيف هذه النسخة ويعالج البيانات نيابة عن المشغّل وفقًا للمادة 28 من GDPR.\n- CoinGecko: يجلب أسعار سوق البيتكوين. لا تحتوي الطلبات على بيانات حساب أو محفظة، لكن المزوّد يرى عنوان IP للخادم أو لجهازك.\n- واجهة Esplora (mempool.space افتراضيًا): تبحث في معاملات الشبكة. تُرسل العناوين التي توصلها إلى الخدمة المضبوطة، مما يكشف أن هذه النسخة تراقبها.\n- البورصات المتصلة: فقط عند توصيل إحداها. يُستخدم مفتاح API لقراءة الأرصدة والصفقات.\n\nلا تُباع أي بيانات. ولا توجد إعلانات أو تحليلات أو تتبّع.';

  @override
  String get privacyDocTransfersTitle =>
      'النقل خارج الاتحاد الأوروبي/المنطقة الاقتصادية الأوروبية';

  @override
  String get privacyDocTransfersBody =>
      'قد يقع بعض المستلمين خارج الاتحاد الأوروبي/المنطقة الاقتصادية الأوروبية (CoinGecko وGitHub وBuy Me a Coffee وKo-fi ومزوّد Esplora المضبوط). ويحدث النقل عندما تتصل النسخة بهذه الخدمات أو عندما تفتح رابطًا خارجيًا.\n\nوعند الاقتضاء، يستند النقل إلى قرار كفاية مثل إطار خصوصية البيانات بين الاتحاد الأوروبي والولايات المتحدة، أو إلى البنود التعاقدية القياسية (المادة 46 من GDPR). وإذا لم ينطبق أي منهما، يستند النقل إلى المادة 49(1)(b) من GDPR لأنه ضروري لتقديم الخدمة التي طلبتها.\n\nالاستضافة الذاتية تُبقي مزيدًا من ذلك داخل بنيتك التحتية: شغّل واجهة API ونسخة Esplora خاصة بك، ولن تخرج العناوين من خادمك.';

  @override
  String get privacyDocRetentionTitle => 'مدة الاحتفاظ بالبيانات';

  @override
  String get privacyDocRetentionBody =>
      'يحدد مشغّل النسخة مدد الاحتفاظ. وما لم يُضبط غير ذلك:\n\n- بيانات الحساب والمحفظة والاتصالات: حتى تحذفها أنت أو تحذف حسابك.\n- رموز الجلسات: حتى تنتهي صلاحيتها أو تسجّل الخروج.\n- سجلات الخادم: 7 أيام.\n- النسخ الاحتياطية: حتى 30 يومًا.\n- الأسعار وبيانات السوق المخزّنة مؤقتًا: من دقائق إلى ساعات؛ ولا تحتوي بيانات شخصية.\n\nقد تبقى البيانات المحذوفة في النسخ الاحتياطية حتى تنتهي صلاحيتها.';

  @override
  String get privacyDocSecurityTitle => 'الأمن';

  @override
  String get privacyDocSecurityBody =>
      'ينقل Hodler البيانات عبر HTTPS، ويخزّن مفاتيح API للبورصات مشفّرة، ويحفظ كلمات المرور كتجزئة فقط، ويحمي الجلسات برموز موقّعة ومصادقة ثنائية اختيارية. والوصول إلى الخادم مقصور على المشغّل.\n\nلا يوجد نظام آمن تمامًا. وإذا استضفت بنفسك، يعتمد أمن البيانات أيضًا على طريقة تشغيل النسخة وتحديثها.';

  @override
  String get privacyDocRightsTitle => 'حقوقك';

  @override
  String get privacyDocRightsBody =>
      'بموجب GDPR، لك الحق في الوصول إلى بياناتك (المادة 15)، وتصحيحها (المادة 16)، ومحوها (المادة 17)، وتقييد المعالجة (المادة 18)، ونقل البيانات (المادة 20). ويمكنك الاعتراض على المعالجة المستندة إلى المصالح المشروعة (المادة 21)، وسحب موافقتك في أي وقت بأثر مستقبلي (المادة 7(3)).\n\nلممارسة هذه الحقوق، اتصل بالمشغّل المذكور أعلاه. وإذا رأيت أن بياناتك تُعالج بشكل غير قانوني، يمكنك تقديم شكوى إلى هيئة رقابية (المادة 77)، ولا سيما في الدولة العضو التي تقيم فيها عادةً أو تعمل فيها أو مكان المخالفة المزعومة.';

  @override
  String get privacyDocObjectTitle => 'حق الاعتراض';

  @override
  String get privacyDocObjectBody =>
      'حين تستند المعالجة إلى المادة 6(1)(f) من GDPR، يحق لك الاعتراض في أي وقت لأسباب تتعلق بوضعك الخاص. وعلى المشغّل حينئذٍ وقف المعالجة، إلا إذا أثبت أسبابًا مشروعة قاهرة ترجح على مصالحك، أو كانت المعالجة ضرورية لإقامة دعاوى قانونية أو ممارستها أو الدفاع عنها. وقد يعني الاعتراض على المعالجة الضرورية لتشغيل الخدمة أن الخدمة لم تعد قابلة للتقديم.';

  @override
  String get privacyDocAutomatedTitle => 'لا قرارات آلية';

  @override
  String get privacyDocAutomatedBody =>
      'لا يستخدم Hodler قرارات آلية، بما في ذلك التنميط، تُنتج آثارًا قانونية أو تؤثر عليك تأثيرًا كبيرًا مشابهًا (المادة 22 من GDPR). ومعنويات السوق وأرقام المحفظة حسابات إعلامية؛ لا تقرر شيئًا عنك.';

  @override
  String get privacyDocProvisionTitle => 'تقديم البيانات والأطفال';

  @override
  String get privacyDocProvisionBody =>
      'تقدّم البيانات طوعًا. وبيانات الحساب والاتصالات ضرورية لتتبع المحفظة؛ وبدونها لا يعمل التطبيق. ولا يوجد التزام قانوني أو تعاقدي بتقديمها.\n\nHodler ليس موجهًا إلى الأطفال. ولا يعالج المشغّل عن علم بيانات أطفال دون سن الموافقة المحددة في GDPR (16 عامًا في ألمانيا، وأقل حيث تنص الدول الأعضاء على ذلك).';

  @override
  String get privacyDocChangesTitle => 'تغييرات هذه السياسة';

  @override
  String get privacyDocChangesBody =>
      'تُحدَّث هذه السياسة عندما تتغير المعالجة أو يقتضي القانون ذلك. ويُظهر التاريخ أعلى الصفحة النسخة السارية. وتُعلن التغييرات الجوهرية على هذه الصفحة؛ وإذا كان لديك حساب، ينبغي للمشغّل إبلاغك داخل التطبيق أيضًا.';

  @override
  String get privacyDocContactTitle => 'التواصل';

  @override
  String get privacyDocContactBody =>
      'تُوجَّه الأسئلة حول هذه السياسة والطلبات المتعلقة ببياناتك إلى المشغّل المذكور أعلاه. ويمكن طرح الأسئلة التقنية حول المشروع مفتوح المصدر في مستودع GitHub.';

  @override
  String get privacyDocBackToTop => 'إلى الأعلى';

  @override
  String get termsDocTitle => 'شروط الاستخدام وإخلاء المسؤولية';

  @override
  String get termsDocLastUpdated => 'آخر تحديث: ديسمبر 2026';

  @override
  String get termsDocIntro =>
      'تنظّم هذه الشروط استخدام نسخة Hodler هذه. وهي توضّح ماهية الخدمة، وما لا تضمنه، والقواعد التي تسري أثناء استخدامك لها.';

  @override
  String get termsDocContents => 'المحتوى';

  @override
  String get termsDocScopeTitle => 'النطاق ومقدّم الخدمة';

  @override
  String get termsDocScopeBody =>
      'تُدار هذه الخدمة بواسطة Assem Hussein (ويُشار إليه فيما بعد بـ«نحن») كمشروع مفتوح المصدر بالكامل. يخضع استخدام تطبيق الويب المتاح على عنوان هذه النسخة (ويُشار إليه فيما بعد بـ«الخدمة») حصريًا لشروط الاستخدام هذه.\n\nالخدمة هي متتبّع لمحافظ بيتكوين يتيح للمستخدمين تسجيل حيازاتهم من العملات الرقمية وتتبّع تطور قيمتها.';

  @override
  String get termsDocFreeTitle => 'التوفير المجاني والتبرعات';

  @override
  String get termsDocFreeBody =>
      'استخدام الخدمة مجاني. ولا يوجد أي التزام بالدفع. التبرعات الطوعية تُستخدم حصريًا لتغطية تكاليف التشغيل (الخادم والصيانة) ولا تُنشئ أي حق في ميزات محددة أو دعم أو مستوى توافر معيّن للخدمة.';

  @override
  String get termsDocAdviceTitle =>
      'لا نقدّم مشورة استثمارية أو مالية أو ضريبية';

  @override
  String get termsDocAdviceBody =>
      'لا تشكّل الخدمة صراحةً مشورة استثمارية أو مالية أو ضريبية أو أي شكل آخر من المشورة المهنية. جميع المعلومات وبيانات الأسعار والحسابات المعروضة في الخدمة هي لأغراض المعلومات العامة والترفيه فقط. وهي غير صالحة كأساس لقرارات مالية.\n\nلا نتحمّل أي مسؤولية عن الخسائر المالية أو الأرباح الفائتة أو غيرها من الأضرار الناشئة عن استخدام البيانات المعروضة أو القرارات المستندة إليها. ولا نقدّم أي ضمان لدقة بيانات الأسعار المعروضة أو اكتمالها أو حداثتها. للحصول على إجابات عن الأسئلة المالية والضريبية، يُرجى استشارة مستشار مهني مؤهّل.';

  @override
  String get termsDocAsIsTitle => 'التوفير «كما هو»';

  @override
  String get termsDocAsIsBody =>
      'تُقدَّم الخدمة «كما هي» و«حسب توفرها». ولا نقدّم أي ضمان صريح أو ضمني بشأن توافر الخدمة أو خلوّها من الأخطاء أو أمانها أو ملاءمتها لغرض معيّن.\n\nونحتفظ بالحق في تغيير الخدمة أو تقييدها أو تعليقها أو إيقافها نهائيًا في أي وقت ودون إشعار مسبق. ولا يوجد أي حق في مدة توافر محددة.';

  @override
  String get termsDocLiabilityTitle => 'حدود المسؤولية';

  @override
  String get termsDocLiabilityBody =>
      'نحن مسؤولون دون قيد عن القصد والإهمال الجسيم، وكذلك عن الإضرار بالحياة أو الجسد أو الصحة.\n\nوبالنسبة للأضرار الناتجة عن الإهمال اليسير، لا نكون مسؤولين إلا في حال الإخلال بالتزام تعاقدي جوهري (التزام يكون الوفاء به ضروريًا لتنفيذ العقد تنفيذًا سليمًا ويجوز للمستخدم الاعتماد بانتظام على الالتزام به). وفي هذه الحالة تقتصر المسؤولية على الضرر المتوقع والمعتاد في مثل هذا العقد.\n\nولأن الخدمة تُقدَّم مجانًا، فإن المسؤولية عن الإهمال اليسير تقتصر — بالقدر الذي يسمح به القانون — على مبلغ التبرعات التي قدّمتها لنا في الأشهر الاثني عشر الماضية. وبالنسبة للمستخدمين الذين لم يقدّموا أي تبرعات، تُستبعد هذه المسؤولية بالقدر الذي يسمح به القانون.\n\nولا نتحمّل المسؤولية على وجه الخصوص عن:\n\n- فقدان البيانات الناتج عن أعطال تقنية أو قوة قاهرة أو استخدام غير سليم؛\n- انقطاع خدمات الأطراف الثالثة أو أعطالها (مثل واجهات API لبيانات الأسعار)؛\n- الأضرار الناشئة عن اعتمادك على دقة البيانات المعروضة.\n\nينطبق هذا الحد من المسؤولية أيضًا لصالح وكلائنا وأعواننا في التنفيذ.';

  @override
  String get termsDocUseTitle => 'التزامات المستخدم والاستخدام المسموح به';

  @override
  String get termsDocUseBody =>
      'تتعهّد بعدم إساءة استخدام الخدمة. ويُحظر على وجه الخصوص:\n\n- إجراء فحص آلي أو اختبار اختراق أو هجمات على البنية التحتية؛\n- التحايل على آليات الأمان أو تعطيلها؛\n- استخدام الخدمة بطريقة تضر بتوافرها للمستخدمين الآخرين (مثل الحمل المفرط عبر النصوص البرمجية)؛\n- رفع أو نقل محتوى غير قانوني أو ضار أو ينتهك حقوق الأطراف الثالثة.\n\nوفي حال المخالفات، نحتفظ بالحق في حظر الوصول إلى الخدمة دون إشعار مسبق.';

  @override
  String get termsDocLicenseTitle =>
      'ترخيص المصدر المفتوح وإخلاء مسؤولية الترخيص';

  @override
  String get termsDocLicenseBody =>
      'الكود المصدري لهذه الخدمة مرخّص بموجب رخصة GNU Affero General Public License v3.0 (AGPL-3.0). وتتضمن AGPL-3.0 إخلاء مسؤولية وحدودًا للمسؤولية خاصين بها (القسمان 15 و16 من الترخيص)، ويسريان بشكل مستقل عن شروط الاستخدام هذه وبالإضافة إليها. النسخة الملزمة قانونًا هي النص الإنجليزي الأصلي لرخصة AGPL-3.0.\n\nوبقدر ما يعيد أطراف ثالثة استخدام الكود المصدري، تسري شروط AGPL-3.0. وتنظّم شروط الاستخدام هذه حصريًا استخدام تطبيق الويب الذي نديره (الخدمة)، وليس الحقوق المتعلقة بالبرمجية نفسها.';

  @override
  String get termsDocPrivacyTitle => 'حماية البيانات';

  @override
  String get termsDocPrivacyBody =>
      'تتم معالجة البيانات الشخصية (مثل عنوان البريد الإلكتروني عند التسجيل وعنوان IP) وفقًا لسياسة الخصوصية لدينا، المتاحة كوثيقة منفصلة على الموقع. وستجد هناك أيضًا معلومات عن حقوقك بموجب اللائحة العامة لحماية البيانات (GDPR).';

  @override
  String get termsDocChangesTitle => 'تغييرات شروط الاستخدام هذه';

  @override
  String get termsDocChangesBody =>
      'نحتفظ بالحق في تغيير شروط الاستخدام هذه بأثر مستقبلي، بقدر ما يكون ذلك ضروريًا لأسباب قانونية أو تقنية. وسيُبلَّغ المستخدمون المسجّلون بالتغييرات الجوهرية عبر البريد الإلكتروني أو بإشعار على الموقع. ويُعدّ استمرار استخدام الخدمة بعد سريان التغييرات قبولًا لها.';

  @override
  String get termsDocLawTitle => 'القانون الواجب التطبيق وشرط الانفصال';

  @override
  String get termsDocLawBody =>
      'يسري القانون الألماني، باستثناء اتفاقية الأمم المتحدة بشأن عقود البيع الدولي للبضائع (CISG).\n\nوإذا كان أي حكم من أحكام شروط الاستخدام هذه باطلًا أو أصبح باطلًا، فلا يتأثر صحة الأحكام الأخرى بذلك. ويحلّ الحكم القانوني محل الحكم الباطل.';

  @override
  String get termsDocContactTitle => 'التواصل';

  @override
  String get termsDocContactBody =>
      'تُوجَّه الأسئلة المتعلقة بشروط الاستخدام هذه والطلبات القانونية إلى المشغّل المذكور أعلاه. ويمكن طرح الأسئلة التقنية حول المشروع مفتوح المصدر في مستودع GitHub.';

  @override
  String get termsDocOpenLicense => 'قراءة AGPL-3.0';

  @override
  String get termsDocOpenPrivacy => 'فتح سياسة الخصوصية';

  @override
  String get termsDocBackToTop => 'إلى الأعلى';

  @override
  String get landingFooterPrivacy => 'الخصوصية';

  @override
  String get landingPrivacyPolicyLink => 'اقرأ سياسة الخصوصية';

  @override
  String get insightsWhitepaperEyebrow => 'أساسيات بيتكوين';

  @override
  String get insightsWhitepaperTitle => 'الورقة البيضاء لبيتكوين';

  @override
  String get insightsWhitepaperSubtitle =>
      'ساتوشي ناكاموتو · 2008 · بيتكوين: نظام نقد إلكتروني من نظير إلى نظير';

  @override
  String get insightsLevelNonTechnical => 'بدون مصطلحات تقنية';

  @override
  String get insightsLevelTechnical => 'تقني';

  @override
  String get insightsSectionExpand => 'إظهار القسم';

  @override
  String get insightsSectionCollapse => 'إخفاء القسم';

  @override
  String get insightsWhitepaperSimpleEyebrow => 'الفكرة الكبرى · ببساطة';

  @override
  String get insightsWhitepaperTechnicalEyebrow => 'الملخص · موجز تقني';

  @override
  String get insightsWhitepaperSimpleSummary =>
      'تخيل دفتراً مشتركاً للمال يحتفظ كثيرون بنسخة منه. يمكنك إرسال مال رقمي مباشرة إلى شخص آخر، دون أن يحتفظ بنك بالدفتر نيابة عنك. فكرة بيتكوين الكبرى هي طريقة يتفق بها هؤلاء الناس على أي المدفوعات حدثت، حتى لا يُنفق المال نفسه مرتين.';

  @override
  String get insightsWhitepaperTechnicalSummary =>
      'تقترح الورقة البيضاء نظام نقد إلكتروني من نظير إلى نظير يمنع الإنفاق المزدوج دون وسيط مالي موثوق. تسمح التوقيعات الرقمية بالتحويلات؛ ويُرتّب خادم طوابع زمنية موزّع المعاملات في سلسلة إثبات عمل مترابطة بالتجزئة. تتقارب العقد على السلسلة الصالحة التي تمثل أكبر قدر تراكمي من العمل، بافتراض أن الأغلبية الصادقة تسيطر على قدرة التجزئة.';

  @override
  String get insightsWhitepaperSimpleStep1 => 'توقّع عملية دفع';

  @override
  String get insightsWhitepaperSimpleStep2 => 'تتحقق الشبكة منها';

  @override
  String get insightsWhitepaperSimpleStep3 => 'يجمع المعدّنون المدفوعات';

  @override
  String get insightsWhitepaperSimpleStep4 => 'ينضم كتلة إلى السجل';

  @override
  String get insightsWhitepaperTechnicalStep1 => 'وقّع مدخلات المعاملة';

  @override
  String get insightsWhitepaperTechnicalStep2 => 'بثّ وتحقق';

  @override
  String get insightsWhitepaperTechnicalStep3 => 'ابنِ إثبات العمل';

  @override
  String get insightsWhitepaperTechnicalStep4 => 'مدّد السلسلة الصالحة';

  @override
  String get insightsWhitepaperSimpleKeyReference => '§2 · المعاملات';

  @override
  String get insightsWhitepaperSimpleKeyTitle => 'مفتاحك يعتمد الدفع';

  @override
  String get insightsWhitepaperSimpleKeyText =>
      'تستخدم محفظتك مفتاحاً سرياً لاعتماد الدفع، مثل توقيع خاص لا تصنعه إلا أنت. يمكن للجميع التحقق من التوقيع دون معرفة سرك. إنه يثبت إذن الإنفاق، لا هويتك الحقيقية.';

  @override
  String get insightsWhitepaperSimpleNotebookReference =>
      '§3–5 · الزمن والاتفاق';

  @override
  String get insightsWhitepaperSimpleNotebookTitle =>
      'الجميع يتحققون من الدفتر نفسه';

  @override
  String get insightsWhitepaperSimpleNotebookText =>
      'تُجمّع المدفوعات في صفحات تسمى كتلًا. وكل صفحة تشير إلى التي قبلها. من يشغّلون بيتكوين يتحققون من القواعد بأنفسهم. وإذا ظهرت نسختان، يتبعون السجل الصالح ذا أكبر قدر إجمالي من عمل التعدين، لا مجرد الأكثر صفحات.';

  @override
  String get insightsWhitepaperSimpleWorkReference =>
      '§4 و §6 · العمل والمكافآت';

  @override
  String get insightsWhitepaperSimpleWorkTitle =>
      'إضافة صفحة تتطلب عملًا حقيقيًا';

  @override
  String get insightsWhitepaperSimpleWorkText =>
      'يقدّم المعدّنون تخمينات كثيرة لحل لغز رقمي صعب. والفائز يستطيع إضافة كتلة وجمع بيتكوين جديدة مع رسوم الدفع. أما إعادة كتابة الصفحات القديمة فتتطلب تكرار ذلك العمل واللحاق بالجميع، ما يجعل الغش صعبًا.';

  @override
  String get insightsWhitepaperSimpleChangeReference =>
      '§7–9 · التخزين والمدفوعات';

  @override
  String get insightsWhitepaperSimpleChangeTitle => 'قد تتضمن المدفوعات باقيًا';

  @override
  String get insightsWhitepaperSimpleChangeText =>
      'مثل الدفع بورقة نقدية أكبر وأخذ الباقي، يمكن لدفعة بيتكوين أن تنفق مبالغ سابقة، وتدفع لشخص، وتعيد المتبقي إليك. وتشرح الورقة أيضًا طرقًا لتوفير مساحة التخزين وكيف يمكن لمحفظة خفيفة التحقق من دفعة ببيانات أقل، لكن بضمانات أضعف من التحقق الكامل.';

  @override
  String get insightsWhitepaperSimplePrivacyReference => '§10 · الخصوصية';

  @override
  String get insightsWhitepaperSimplePrivacyTitle =>
      'مدفوعات علنية، لا مذكرات خاصة';

  @override
  String get insightsWhitepaperSimplePrivacyText =>
      'سجل المدفوعات علني، لكنه يستخدم مفاتيح بدل الأسماء. وهذا لا يجعل بيتكوين مجهولًا: فالمدفوعات يمكن ربطها ببعضها، وأحيانًا بشخص. وتقترح الورقة استخدام مفاتيح جديدة لجعل ربط المدفوعات أصعب.';

  @override
  String get insightsWhitepaperSimpleSecurityReference => '§11–12 · الأمان';

  @override
  String get insightsWhitepaperSimpleSecurityTitle => 'كتل أكثر تعني ثقة أكبر';

  @override
  String get insightsWhitepaperSimpleSecurityText =>
      'يصبح إلغاء الدفعة أصعب كلما أُضيفت كتل أكثر بعدها. وهذا ليس وعدًا باستحالة الغش. تفترض حجة الأمان في الورقة أن المعدّنين الصادقين يسيطرون على قدرة حوسبة أكبر من المهاجم. والأمر يتعلق بالمدفوعات الآمنة، لا بالتنبؤ بسعر بيتكوين.';

  @override
  String get insightsWhitepaperTechnicalKeyReference => '§2 · المعاملات';

  @override
  String get insightsWhitepaperTechnicalKeyTitle =>
      'التوقيعات الرقمية والملكية';

  @override
  String get insightsWhitepaperTechnicalKeyText =>
      'تُنمذج الورقة العملة كسلسلة من التوقيعات الرقمية. يوقّع كل مالك تجزئة المعاملة السابقة والمفتاح العام للمالك التالي. تثبت التوقيعات الإذن، لكنها لا تستطيع وحدها إثبات أن المدخل لم يُنفق سابقًا؛ فترتيب المعاملات يحتاج إلى إجماع الشبكة.';

  @override
  String get insightsWhitepaperTechnicalNotebookReference =>
      '§3–5 · الزمن والاتفاق';

  @override
  String get insightsWhitepaperTechnicalNotebookTitle =>
      'الطوابع الزمنية واختيار السلسلة';

  @override
  String get insightsWhitepaperTechnicalNotebookText =>
      'تُثبّت الكتل المترابطة بالتجزئة سجل المعاملات. تتحقق العقد من المعاملات وإثبات العمل، ثم تمدّد السلسلة الصالحة ذات أكبر عمل تراكمي. ويشير مصطلح «أطول سلسلة» في الورقة إلى إثبات العمل المتراكم، لا إلى تفضيل غير مشروط لعدد الكتل. وقد تتعايش الفروع المتنافسة مؤقتًا حتى يحسمها عمل إضافي.';

  @override
  String get insightsWhitepaperTechnicalWorkReference =>
      '§4 و §6 · العمل والمكافآت';

  @override
  String get insightsWhitepaperTechnicalWorkTitle =>
      'إثبات العمل والحوافز الاقتصادية';

  @override
  String get insightsWhitepaperTechnicalWorkText =>
      'يبحث المعدّنون عن قيمة nonce تحقق تجزئة كتلتها هدف الصعوبة. ويتطلب تغيير كتلة تاريخية إعادة حساب إثبات عملها وإثبات الكتل اللاحقة، ثم تجاوز السلسلة الصادقة. وتشكّل العملات الصادرة حديثًا ورسوم المعاملات حافزًا للمشاركة؛ وتتوقع الورقة انتقالًا إلى مكافآت ممولة بالرسوم.';

  @override
  String get insightsWhitepaperTechnicalChangeReference =>
      '§7–9 · التخزين والمدفوعات';

  @override
  String get insightsWhitepaperTechnicalChangeTitle =>
      'إثباتات ميركل وبنية المعاملات';

  @override
  String get insightsWhitepaperTechnicalChangeText =>
      'تسمح أشجار ميركل بإثباتات إدراج المعاملات وتقليم بيانات المعاملات القديمة. ويستخدم التحقق المبسّط للدفع رؤوس الكتل وفروع ميركل بدل التحقق الكامل، ما يوفر ضمانات أضعف ضد المهاجم. وتسمح المدخلات والمخرجات المتعددة بتجميع القيمة وإرجاع الباقي؛ والمدخلات تستهلك مخرجات معاملات غير منفقة سابقًا.';

  @override
  String get insightsWhitepaperTechnicalPrivacyReference => '§10 · الخصوصية';

  @override
  String get insightsWhitepaperTechnicalPrivacyTitle =>
      'الاسم المستعار وقابلية الربط';

  @override
  String get insightsWhitepaperTechnicalPrivacyText =>
      'تعتمد الخصوصية على فصل المفاتيح العامة عن الهويات الواقعية بدل إخفاء رسم المعاملات. تقلل أزواج المفاتيح الجديدة الربط المباشر، لكن المعاملات متعددة المدخلات والعلاقات الملحوظة الأخرى قد تكشف الملكية المشتركة. والنموذج المقترح لا يضمن إخفاء الهوية.';

  @override
  String get insightsWhitepaperTechnicalSecurityReference => '§11–12 · الأمان';

  @override
  String get insightsWhitepaperTechnicalSecurityTitle =>
      'التسوية الاحتمالية والافتراضات';

  @override
  String get insightsWhitepaperTechnicalSecurityText =>
      'تحلل دراسة المهاجم سباقًا بين سلاسل إثبات عمل صادقة وخصومية. وعندما تكون حصة قدرة التجزئة لدى المهاجم أقل من الحصة الصادقة، تقل احتمالية اللحاق مع عمق التأكيدات وفق افتراضات الورقة. وتوفر التأكيدات نهائية احتمالية لا مطلقة؛ ولا تثبت التحليلات القيمة السوقية أو عوائد الاستثمار.';

  @override
  String get insightsWhitepaperSimpleTakeaway =>
      'يستبدل بيتكوين أمين حسابات موثوقًا واحدًا بسجل علني وقواعد يتحقق منها الجميع وعمل تعدين يجعل إعادة كتابة ذلك السجل صعبة.';

  @override
  String get insightsWhitepaperTechnicalTakeaway =>
      'الإسهام هو الجمع بين الإذن القائم على التوقيع، والطوابع الزمنية بإثبات العمل، والتحقق المستقل، والحوافز لتحقيق إجماع احتمالي دون وسيط مركزي.';

  @override
  String get insightsWhitepaperKeyTakeaway => 'الخلاصة:';

  @override
  String get insightsWhitepaperReadOriginal => 'اقرأ الأصل';

  @override
  String get insightsWhitepaperDiagramSimple1 =>
      'مفتاحك السري وحده يستطيع اعتماد دفعتك.';

  @override
  String get insightsWhitepaperDiagramSimple2 =>
      'كل صفحة جديدة مرتبطة بالصفحة التي قبلها.';

  @override
  String get insightsWhitepaperDiagramSimple3 =>
      'يجرّب المعدّنون تخمينات كثيرة للفوز بالكتلة التالية.';

  @override
  String get insightsWhitepaperDiagramSimple4 =>
      'ادفع لشخص وأعد الباقي إلى محفظتك.';

  @override
  String get insightsWhitepaperDiagramSimple5 =>
      'الأسماء مخفية، لكن المدفوعات قد تظل قابلة للربط.';

  @override
  String get insightsWhitepaperDiagramSimple6 =>
      'المزيد من الكتل بعد الدفع يزيد الثقة.';

  @override
  String get insightsWhitepaperDiagramTechnical1 =>
      'المفتاح الخاص يوقّع؛ والمفتاح العام يتحقق.';

  @override
  String get insightsWhitepaperDiagramTechnical2 =>
      'كل كتلة تلتزم بتجزئة الكتلة السابقة.';

  @override
  String get insightsWhitepaperDiagramTechnical3 =>
      'محاولات nonce كثيرة؛ تجزئة صالحة واحدة تحقق الهدف.';

  @override
  String get insightsWhitepaperDiagramTechnical4 =>
      'المدخلات تمول مخرج دفع ومخرج باقٍ.';

  @override
  String get insightsWhitepaperDiagramTechnical5 =>
      'المفاتيح العامة ظاهرة؛ وقد تظهر روابط هوية رغم ذلك.';

  @override
  String get insightsWhitepaperDiagramTechnical6 =>
      'إثبات العمل اللاحق يجعل إعادة كتابة السجل أصعب.';

  @override
  String get insightsLightningEyebrow => 'ما وراء السلسلة الأساسية';

  @override
  String get insightsLightningTitle => 'شبكة لايتنينغ';

  @override
  String get insightsLightningSubtitle => 'بيتكوين نفسه. طريقة مختلفة للدفع.';

  @override
  String get insightsLightningSimpleSummary =>
      'تتيح لك لايتنينغ إرسال بيتكوين حقيقي عبر قنوات الدفع بدل تسجيل كل دفعة على السلسلة الرئيسية لبيتكوين. تخيل حسابًا مشتركًا: تضع بيتكوين جانبًا، وتحدّث ملكية كل طرف أثناء الدفع، ثم تسوّي الرصيد النهائي على السلسلة عند إغلاق القناة. وهي ليست عملة جديدة.';

  @override
  String get insightsLightningTechnicalSummary =>
      'لايتنينغ بروتوكول طبقة ثانية لبيتكوين مبني على قنوات دفع ثنائية الاتجاه. ويدعم مخرج تمويل على السلسلة تحديثات الالتزام خارج السلسلة. وتستخدم المدفوعات متعددة القفزات عادةً عقودًا مقيدة بالزمن والتجزئة (HTLC) وتوجيه البصل لربط إعادة الإرسال بسرّ دفع المستلم، دون نشر كل تحويل على السلسلة الأساسية.';

  @override
  String get insightsLightningSimpleStage1Title => 'افتح حسابًا مشتركًا';

  @override
  String get insightsLightningSimpleStage1Text =>
      'تحجز القناة بيتكوين في معاملة على السلسلة. ومع محفظة لايتنينغ ذاتية الحفظ تتحكم بمفاتيحك؛ وبعض المحافظ تدير القنوات نيابة عنك.';

  @override
  String get insightsLightningSimpleStage2Title => 'أرسل الساتوشي عبر الشبكة';

  @override
  String get insightsLightningSimpleStage2Text =>
      'تحدّث المدفوعات أرصدة القنوات. لا تحتاج إلى قناة مباشرة مع كل شخص: يمكن للدفعة أن تمر عبر قنوات متصلة، برسوم توجيه صغيرة.';

  @override
  String get insightsLightningSimpleStage3Title => 'سوِّ على بيتكوين';

  @override
  String get insightsLightningSimpleStage3Text =>
      'إغلاق القناة يعيد الأرصدة النهائية إلى السلسلة. ويمكن أن تحدث مدفوعات كثيرة بين الفتح والإغلاق دون معاملة منفصلة على السلسلة في كل مرة.';

  @override
  String get insightsLightningTechnicalStage1Title => 'موّل قناة';

  @override
  String get insightsLightningTechnicalStage1Text =>
      'تنشئ معاملة التمويل عادةً مخرجًا متعدد التوقيعات 2 من 2. وتمثل معاملات الالتزام أرصدة الطرفين؛ وتثني آليات الإلغاء عن نشر الحالات القديمة.';

  @override
  String get insightsLightningTechnicalStage2Title => 'حدّث ووجّه خارج السلسلة';

  @override
  String get insightsLightningTechnicalStage2Text =>
      'يتبادل الطرفان تحديثات حالة موقعة. وتربط HTLC متعددة القفزات التحويلات المشروطة عبر القنوات؛ وتتيح صورة التجزئة المسبقة للمستلم التسوية على طول المسار. وتقيّد رسوم التوجيه والسيولة الاتجاهية المسارات.';

  @override
  String get insightsLightningTechnicalStage3Title => 'أغلق ونفّذ على السلسلة';

  @override
  String get insightsLightningTechnicalStage3Text =>
      'يسوّي الإغلاق التعاوني الأرصدة المتفق عليها. أما الإغلاق الأحادي فينشر معاملة التزام وقد يتضمن أقفالًا زمنية ومعاملات إضافية، مع رسوم على السلسلة وتأخر في إمكانية الإنفاق.';

  @override
  String get insightsLightningSimpleRouting =>
      'يمكن لأليس الدفع لمتجر عبر وسيط متصل. والوسيط يعيد إرسال الدفعة، ولا يتلقى مال المتجر كملك له.';

  @override
  String get insightsLightningTechnicalRouting =>
      'تنقل الدفعة متعددة القفزات الأرصدة المحلية على كل قناة. وتنسّق شروط HTLC التسوية؛ ويحدّ توجيه البصل من رؤية كل عقدة إعادة إرسال، لكنه لا يضمن إخفاء الهوية.';

  @override
  String get insightsLightningTradeoffTitle => 'المقايضات';

  @override
  String get insightsLightningSimpleTradeoff =>
      'السرعة لا تعني الضمان: يحتاج المسار إلى رصيد كافٍ قابل للإنفاق في الاتجاه الصحيح. وقد تفشل المدفوعات وتتفاوت الرسوم. وتحتاج القنوات ذاتية الحفظ إلى مراقبة (أو برج مراقبة)؛ وقد يؤخر الإغلاق القسري الوصول إلى الأموال. أما المحفظة الحضانوية فتضيف الثقة بمزوّدها.';

  @override
  String get insightsLightningTechnicalTradeoff =>
      'يعتمد النجاح على سيولة القناة الاتجاهية والأقران القابلين للوصول وقيود المسار. ويتطلب الاستقبال سيولة واردة. وعلى المستخدمين غير الحضانويين مراقبة الالتزامات الملغاة أو تفويض المراقبة إلى برج مراقبة. والأرصدة الحضانوية مطالبات على مزوّد، لا أموال قناة يتحكم بها المستخدم.';

  @override
  String get insightsLightningResources => 'موارد لايتنينغ';

  @override
  String get insightsLightningSpeedTitle => 'السرعة';

  @override
  String get insightsLightningSpeedText =>
      'تكتمل مدفوعات لايتنينغ غالبًا في ثوانٍ؛ أما التأكيد على السلسلة فيعتمد على إدراجها في كتلة.';

  @override
  String get insightsLightningFeesTitle => 'الرسوم';

  @override
  String get insightsLightningFeesText =>
      'رسوم التوجيه غالبًا صغيرة، لكنها ليست صفرًا دائمًا. وفتح القنوات وإغلاقها يترتب عليه رسوم على السلسلة.';

  @override
  String get insightsLightningBestSuitedTitle => 'الأنسب لـ';

  @override
  String get insightsLightningBestSuitedText =>
      'المدفوعات المتكررة والأصغر. وقد تقيّد التحويلات الكبيرة بسيولة المسار المتاحة.';

  @override
  String get insightsLightningAlice => 'أليس';

  @override
  String get insightsLightningRelay => 'وسيط';

  @override
  String get insightsLightningShop => 'متجر';

  @override
  String get insightsLightningSimpleAliceDetail => 'محفظتك';

  @override
  String get insightsLightningSimpleRelayDetail => 'محفظة متصلة';

  @override
  String get insightsLightningSimpleShopDetail => 'يستلم ساتوشي الخاص بك';

  @override
  String get insightsLightningTechnicalAliceDetail => 'المرسل';

  @override
  String get insightsLightningTechnicalRelayDetail => 'عقدة إعادة إرسال';

  @override
  String get insightsLightningTechnicalShopDetail => 'المستلم';

  @override
  String get insightsLightningSimpleChannel1 => 'القناة 1';

  @override
  String get insightsLightningSimpleChannel2 => 'القناة 2';

  @override
  String get insightsLightningTechnicalChannel1 => 'HTLC · القفزة 1';

  @override
  String get insightsLightningTechnicalChannel2 => 'HTLC · القفزة 2';

  @override
  String get insightsLightningSimpleDiagramNote =>
      'لا حاجة إلى قناة مباشرة من أليس إلى المتجر';

  @override
  String get insightsLightningTechnicalDiagramNote =>
      'تحديثات خارج السلسلة · تنفيذ على السلسلة';

  @override
  String get insightsLightningDiagramAria =>
      'تدفع أليس لمتجر عبر وسيط باستخدام قناتي لايتنينغ متصلتين';

  @override
  String get authPasswordChangeStartFailed =>
      'طلب الخادم كلمة مرور جديدة لكنه لم يبدأ التغيير. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get authPasswordChangeExpired =>
      'انتهت مهلة اختيار كلمة مرور جديدة. سجّل الدخول مرة أخرى بكلمة المرور المؤقتة.';

  @override
  String get authPasswordChangeFailed =>
      'تعذّر حفظ كلمة المرور الجديدة. يرجى المحاولة مرة أخرى.';

  @override
  String get passwordChangeRequiredTitle => 'اختر كلمة مرور جديدة';

  @override
  String get passwordChangeRequiredDescription =>
      'سجّلت الدخول بكلمة مرور مؤقتة من المسؤول. اختر كلمة مرور خاصة بك للمتابعة.';

  @override
  String get passwordPolicyHint =>
      '8 أحرف على الأقل تتضمن حرفًا كبيرًا وحرفًا صغيرًا ورقمًا ورمزًا. ويجب أن تختلف عن كلمة المرور المؤقتة.';

  @override
  String get passwordChangeRequiredSubmit => 'حفظ ومتابعة';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountTitle => 'هل تريد حذف حسابك؟';

  @override
  String get deleteAccountDescription =>
      'سيؤدي هذا إلى حذف حسابك وجميع بياناته نهائيًا: المحفظة الاستثمارية والمحافظ والمعاملات واتصالات المنصات والإعدادات. لا يمكن التراجع عن ذلك.';

  @override
  String get deleteAccountTwoFactorCode => 'رمز المصادقة أو رمز الاسترداد';

  @override
  String get deleteAccountTwoFactorCodeOptional =>
      'رمز المصادقة (إذا كانت المصادقة الثنائية مفعّلة)';

  @override
  String get deleteAccountConfirm => 'حذف نهائي';

  @override
  String get deleteAccountInvalidCredentials =>
      'كلمة المرور أو رمز المصادقة الثنائية غير صحيح.';

  @override
  String get deleteAccountFailed => 'تعذّر حذف حسابك. يرجى المحاولة مرة أخرى.';

  @override
  String get deleteAccountSuccess => 'تم حذف حسابك وجميع بياناته.';

  @override
  String get administration => 'الإدارة';

  @override
  String get adminUsers => 'المستخدمون';

  @override
  String get adminMarketFeeds => 'الأخبار ومؤشر الخوف والطمع';

  @override
  String get adminMarketFeedsDescription =>
      'يعرض عناوين أخبار البيتكوين ومؤشر معنويات السوق من خدمات خارجية. أوقفه ليتصل الخادم فقط بواجهة Esplora ومصادر الأسعار.';

  @override
  String get adminForbidden => 'يمكن للمسؤولين فقط القيام بذلك.';

  @override
  String get adminLoadUsersFailed => 'تعذّر تحميل المستخدمين.';

  @override
  String get adminActionFailed => 'تعذّر حفظ التغيير. يرجى المحاولة مرة أخرى.';

  @override
  String get adminLoadSettingsFailed => 'تعذّر تحميل إعدادات الخادم.';

  @override
  String get adminSaveSettingsFailed => 'تعذّر حفظ إعدادات الخادم.';

  @override
  String get adminTemporaryPasswordTitle => 'كلمة مرور مؤقتة';

  @override
  String get adminTemporaryPasswordNote =>
      'تظهر كلمة المرور هذه مرة واحدة فقط. شاركها بأمان: يجب على المستخدم اختيار كلمة مرور جديدة عند أول تسجيل دخول.';

  @override
  String get adminCopyPassword => 'نسخ كلمة المرور';

  @override
  String get adminAddUser => 'إضافة مستخدم';

  @override
  String get adminAddUserDescription =>
      'يحصل الحساب على كلمة مرور مؤقتة تسلّمها أنت. يختار المستخدم كلمة مروره الخاصة عند أول تسجيل دخول.';

  @override
  String get adminAdministrator => 'مسؤول';

  @override
  String get adminAdministratorDescription =>
      'يمكنه إدارة المستخدمين وإعدادات الخادم.';

  @override
  String get adminCreateUser => 'إنشاء مستخدم';

  @override
  String get adminResetPassword => 'إعادة تعيين كلمة المرور';

  @override
  String adminResetPasswordConfirm(String email) {
    return 'هل تريد إصدار كلمة مرور مؤقتة جديدة لـ $email؟ ستتوقف كلمة المرور الحالية عن العمل ويجب اختيار كلمة مرور جديدة عند تسجيل الدخول التالي.';
  }

  @override
  String get adminDeleteUser => 'حذف المستخدم';

  @override
  String adminDeleteUserConfirm(String email) {
    return 'هل تريد حذف $email نهائيًا؟ ستُحذف جميع بياناته (المحفظة الاستثمارية والمحافظ والمعاملات واتصالات المنصات والإعدادات). لا يمكن التراجع عن ذلك.';
  }

  @override
  String get adminRoleGranted => 'أصبح المستخدم مسؤولًا الآن.';

  @override
  String get adminRoleRemoved => 'لم يعد المستخدم مسؤولًا.';

  @override
  String get adminUserDeleted => 'تم حذف المستخدم وجميع بياناته.';

  @override
  String get adminYou => 'أنت';

  @override
  String get adminBadgeAdmin => 'مسؤول';

  @override
  String get adminBadgeMustChangePassword => 'يجب تغيير كلمة المرور';

  @override
  String get adminBadgeTwoFactor => 'مصادقة ثنائية';

  @override
  String get adminUserActions => 'إجراءات المستخدم';

  @override
  String get adminMakeAdmin => 'جعله مسؤولًا';

  @override
  String get adminRemoveAdmin => 'إزالة صلاحية المسؤول';

  @override
  String get desktopStartingTitle => 'بدء تشغيل Hodler';

  @override
  String get desktopStartingBody =>
      'جارٍ إعداد الخادم المحلي وقاعدة البيانات. قد يستغرق التشغيل الأول لحظة.';

  @override
  String get desktopStagePreparing => 'جارٍ التحضير…';

  @override
  String get desktopStageInitializingDatabase =>
      'جارٍ تهيئة قاعدة البيانات المحلية…';

  @override
  String get desktopStageStartingDatabase =>
      'جارٍ تشغيل قاعدة البيانات المحلية…';

  @override
  String get desktopStageStartingApi => 'جارٍ تشغيل خادم Hodler…';

  @override
  String get desktopStageWaitingForServer => 'في انتظار جاهزية الخادم…';

  @override
  String get desktopStageStopping => 'جارٍ إيقاف الخادم المحلي…';

  @override
  String get desktopStartupFailedTitle => 'تعذر بدء تشغيل Hodler';

  @override
  String get desktopStartupFailedBody => 'لم يبدأ الخادم المحلي.';

  @override
  String get desktopLogsLabel => 'تُحفظ السجلات في:';

  @override
  String get desktopRetry => 'إعادة المحاولة';

  @override
  String get desktopQuit => 'إنهاء';

  @override
  String get desktopUpdateAvailable => 'يتوفر تحديث';

  @override
  String desktopUpdateAvailableWithVersion(String version) {
    return 'يتوفر Hodler $version.';
  }

  @override
  String get desktopUpdateUpgrade => 'ترقية';

  @override
  String get desktopUpdateDownloading => 'جارٍ تنزيل التحديث…';

  @override
  String get desktopUpdateInstalling => 'جارٍ تثبيت التحديث…';

  @override
  String get desktopUpdateRestarting => 'سيُعاد تشغيل Hodler لإكمال التحديث.';

  @override
  String get desktopUpdateFailed =>
      'تعذر تثبيت التحديث. أعد المحاولة أو نزّله من إصدارات GitHub.';

  @override
  String get desktopUpdateRetry => 'إعادة المحاولة';

  @override
  String get desktopCheckForUpdates => 'التحقق من التحديثات';

  @override
  String get desktopUpToDate => 'Hodler محدّث';

  @override
  String get desktopCheckingForUpdates => 'جارٍ التحقق من التحديثات…';

  @override
  String get desktopUpdatesDescription =>
      'يتحقق Hodler من إصدارات GitHub بحثًا عن تحديثات سطح المكتب.';

  @override
  String get updates => 'التحديثات';
}
