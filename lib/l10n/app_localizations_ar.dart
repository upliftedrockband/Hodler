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
  String get validationErrorInvalid => 'للأسف، هذا غير كافٍ..';

  @override
  String get passwordValidation => 'يجب أن تكون كلمة المرور 6 أحرف على الأقل';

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
  String get transactionUpdated => 'تم تحديث المعاملة بنجاح';

  @override
  String get transactionDeleted => 'تم حذف المعاملة بنجاح';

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
  String get verifying => 'جار التحقق...';

  @override
  String get verified => 'تم التحقق';

  @override
  String get connectionFailed => 'فشل الاتصال';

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
  String get walletDetails => 'تفاصيل المحفظة';

  @override
  String get recentTransactions => 'المعاملات الأخيرة';

  @override
  String get address => 'العنوان';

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
  String get dataManagement => 'Data Management';

  @override
  String get taxExemptionPeriod => 'فترة الإعفاء الضريبي';

  @override
  String get backupPortfolio => 'Backup Portfolio';

  @override
  String get backupPortfolioInfo =>
      'Save a copy of your portfolio data as a JSON file';

  @override
  String get restorePortfolio => 'Restore Portfolio';

  @override
  String get restorePortfolioInfo =>
      'Restore your portfolio from a previously saved backup file';

  @override
  String get restoreFromBackup => 'Restore from a backup';

  @override
  String get portfolioBackupSuccess => 'Portfolio backup saved successfully';

  @override
  String get portfolioRestoreSuccess => 'Portfolio restored successfully';

  @override
  String get portfolioBackupError => 'Failed to backup portfolio';

  @override
  String get portfolioRestoreError => 'Failed to restore portfolio';

  @override
  String get encryptionKey => 'Encryption Key';

  @override
  String get encryptionKeyHint => 'Optional - use if your backup is encrypted';

  @override
  String get selectBackupFile => 'Select Backup File';

  @override
  String get backupFileName => 'portfolio-backup.json';

  @override
  String get failedToLoadProfile => 'Failed to load profile';

  @override
  String get failedToUpdateProfile => 'Failed to update profile';

  @override
  String get failedToChangePassword => 'Failed to change password';

  @override
  String get failedToUploadAvatar => 'Failed to upload avatar';

  @override
  String get currentPassword => 'Current Password';

  @override
  String get newPassword => 'New Password';

  @override
  String get confirmNewPassword => 'Confirm New Password';

  @override
  String get displayName => 'Display Name';

  @override
  String get changeAvatar => 'Change Avatar';

  @override
  String get connectWalletOrExchange =>
      'Connect a wallet or exchange to start tracking your portfolio';

  @override
  String get helpAboutTitle => 'About Hodler';

  @override
  String get helpAboutBody =>
      'Hodler is a privacy-focused Bitcoin portfolio tracker that helps you monitor your investments across wallets and exchanges. Track your BTC holdings, calculate gains and losses, and stay on top of your portfolio.';

  @override
  String get helpWalletsTitle => 'Connecting Wallets';

  @override
  String get helpWalletsBody =>
      'To connect a Bitcoin wallet:\n1. Tap the + button on the dashboard\n2. Select Wallet\n3. Enter your Bitcoin wallet address\n4. Give your wallet a name and choose an avatar\nYour wallet balance and transactions will sync automatically.';

  @override
  String get helpExchangesTitle => 'Connecting Exchanges';

  @override
  String get helpExchangesBody =>
      'To connect a crypto exchange:\n1. Tap the + button on the dashboard\n2. Select Exchange\n3. Choose your exchange from the list\n4. Enter your API key and secret\nYour exchange transactions will sync automatically.';

  @override
  String get helpDashboardTitle => 'Understanding the Dashboard';

  @override
  String get helpDashboardBody =>
      'The dashboard gives you a complete overview of your Bitcoin portfolio:\nPortfolio Value - total value of your BTC holdings\nP/L - profit or loss for the selected time period\nChart - visualizes portfolio value over time\nMetrics - key stats like total BTC, average price, net invested\nYearly Performance - annual gains and losses chart';

  @override
  String get helpTransactionsTitle => 'Transactions';

  @override
  String get helpTransactionsBody =>
      'View all your Bitcoin transactions in the Transactions page. You can filter by type, date range, amount, and source. Sort by date or amount. Add manual transactions. Swipe to delete or edit transactions.';

  @override
  String get helpPrivacyTitle => 'Privacy & Security';

  @override
  String get helpPrivacyBody =>
      'Hodler takes your privacy seriously:\nYour API keys are stored securely and encrypted\nAll data is transmitted over HTTPS\nWe do not track or share your portfolio data\nYou maintain full control of your funds - Hodler is read-only';

  @override
  String get helpSupportTitle => 'Need More Help?';

  @override
  String get helpSupportBody =>
      'For additional support, reach out to us on GitHub:\nhttps://github.com/anomalyco/Hodler.Mobile';

  @override
  String get privacyLastUpdated => 'Last updated: January 2025';

  @override
  String get privacyIntro =>
      'Hodler is committed to protecting your privacy. This Privacy Policy explains how we collect, use, and safeguard your information.';

  @override
  String get privacyCollectTitle => 'Information We Collect';

  @override
  String get privacyCollectBody =>
      'We collect only the minimum information necessary:\nAccount Information: Email and password for authentication\nPortfolio Data: Bitcoin addresses, transaction history, exchange API keys\nPreferences: Display currency, theme preference, language selection\nWe do NOT collect personal identification information, location data, device identifiers, or usage analytics.';

  @override
  String get privacyUseTitle => 'How We Use Your Information';

  @override
  String get privacyUseBody =>
      'Your information is used solely for providing portfolio tracking and visualization, syncing transaction data from connected exchanges, and personalizing your app experience. We never sell, trade, or share your personal information with third parties.';

  @override
  String get privacySecurityTitle => 'Data Storage & Security';

  @override
  String get privacySecurityBody =>
      'We implement industry-standard security measures including end-to-end encryption for sensitive data in transit, encrypted storage for API keys and secrets, secure authentication using JWT tokens, and regular security audits.';

  @override
  String get privacyThirdPartyTitle => 'Third-Party Services';

  @override
  String get privacyThirdPartyBody =>
      'Hodler integrates with third-party cryptocurrency exchanges solely at your request. Each integration requires explicit authorization via API keys. We only have read-only access to your transaction data.';

  @override
  String get privacyRightsTitle => 'Your Rights';

  @override
  String get privacyRightsBody =>
      'Under GDPR and applicable privacy laws, you have the right to access, correct, or delete your personal data, export your data, and object to data processing. To exercise these rights, contact us through our GitHub repository.';

  @override
  String get privacyChangesTitle => 'Changes to This Policy';

  @override
  String get privacyChangesBody =>
      'We may update this Privacy Policy from time to time. We will notify you of any changes by posting the new policy in the app. Continued use of Hodler after changes constitutes acceptance.';

  @override
  String get privacyContactTitle => 'Contact';

  @override
  String get privacyContactBody =>
      'For questions about this Privacy Policy, please open an issue at:\nhttps://github.com/anomalyco/Hodler.Mobile/issues';

  @override
  String get currentPasswordHint => 'Enter current password';

  @override
  String get newPasswordHint => 'Enter new password';

  @override
  String get confirmNewPasswordHint => 'Confirm new password';

  @override
  String get pleaseEnterCurrentPassword => 'Please enter your current password';

  @override
  String get pleaseEnterNewPassword => 'Please enter a new password';

  @override
  String get passwordAtLeast8Characters =>
      'Password must be at least 8 characters';

  @override
  String get pleaseConfirmNewPassword => 'Please confirm your new password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get enterDisplayName => 'Enter your display name';

  @override
  String get pleaseEnterDisplayName => 'Please enter a display name';

  @override
  String get avatarUploadComingSoon => 'Avatar upload coming soon';

  @override
  String get yearlyPerformance => 'Yearly Performance';

  @override
  String get netGainsLossesPerYear => 'Net gains/losses per year';

  @override
  String yearPerformanceTitle(int year) {
    return 'Year $year Performance';
  }
}
