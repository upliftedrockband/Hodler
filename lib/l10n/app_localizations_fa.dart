// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appTitle => 'Hodler';

  @override
  String get login => 'ورود';

  @override
  String get email => 'ایمیل';

  @override
  String get password => 'رمز عبور';

  @override
  String get emailHint => 'example@mail.com';

  @override
  String get passwordHint => '********';

  @override
  String get createNewAccount => 'ایجاد حساب جدید';

  @override
  String get validationErrorInvalid => 'متأسفانه این کافی نیست..';

  @override
  String get passwordValidation => 'رمز عبور باید حداقل ۶ کاراکتر باشد';

  @override
  String get emailValidation => 'لطفاً یک ایمیل معتبر وارد کنید';

  @override
  String get loading => 'در حال بارگذاری...';

  @override
  String get settings => 'تنظیمات';

  @override
  String get personalInformation => 'اطلاعات شخصی';

  @override
  String get profileDetails => 'جزئیات پروفایل';

  @override
  String get security => 'امنیت';

  @override
  String get changePassword => 'تغییر رمز عبور';

  @override
  String get twoFactorAuth => 'احراز هویت دو مرحله‌ای';

  @override
  String get biometricLogin => 'ورود بیومتریک';

  @override
  String get appPreferences => 'تنظیمات برنامه';

  @override
  String get appearance => 'ظاهر';

  @override
  String get language => 'زبان';

  @override
  String get displayCurrency => 'ارز نمایش';

  @override
  String get supportAndLegal => 'پشتیبانی و قانونی';

  @override
  String get helpCenter => 'مرکز راهنما';

  @override
  String get privacyPolicy => 'سیاست حفظ حریم خصوصی';

  @override
  String get appVersion => 'نسخه برنامه';

  @override
  String get logout => 'خروج';

  @override
  String get searchLanguages => 'جستجوی زبان‌ها';

  @override
  String get noLanguagesFound => 'زبانی یافت نشد';

  @override
  String get noCurrenciesFound => 'ارزی یافت نشد';

  @override
  String get languageUpdated => 'زبان با موفقیت به‌روزرسانی شد';

  @override
  String get currencyUpdated => 'ارز با موفقیت به‌روزرسانی شد';

  @override
  String get failedToChangeDisplayCurrency => 'تغییر ارز نمایش با خطا مواجه شد';

  @override
  String get themeUpdated => 'قالب با موفقیت به‌روزرسانی شد';

  @override
  String get profileUpdated => 'پروفایل با موفقیت به‌روزرسانی شد';

  @override
  String get passwordChanged => 'رمز عبور با موفقیت تغییر کرد';

  @override
  String error(String message) {
    return 'خطا: $message';
  }

  @override
  String get settingsServiceNotAvailable => 'سرویس تنظیمات در دسترس نیست';

  @override
  String get portfolioValue => 'ارزش پورتفولیو';

  @override
  String get portfolioOverview => 'نمای کلی پرتفولیو';

  @override
  String get lastUpdated => 'آخرین به‌روزرسانی';

  @override
  String get today => 'امروز';

  @override
  String get transactions => 'تراکنش‌ها';

  @override
  String get noTransactions => 'تراکنشی وجود ندارد';

  @override
  String get addTransaction => 'افزودن تراکنش';

  @override
  String get updateTransaction => 'به‌روزرسانی تراکنش';

  @override
  String get deleteTransaction => 'حذف تراکنش';

  @override
  String get confirmDeletion => 'تأیید حذف';

  @override
  String get deleteTransactionConfirm =>
      'آیا مطمئن هستید که می‌خواهید این تراکنش را حذف کنید؟';

  @override
  String get cancel => 'لغو';

  @override
  String get delete => 'حذف';

  @override
  String get save => 'ذخیره';

  @override
  String get edit => 'ویرایش';

  @override
  String get next => 'بعدی';

  @override
  String get back => 'بازگشت';

  @override
  String get connect => 'اتصال';

  @override
  String get disconnect => 'قطع اتصال';

  @override
  String get transactionDetails => 'جزئیات تراکنش';

  @override
  String get fiatPrice => 'قیمت فیات';

  @override
  String get confirmDeleteTransaction =>
      'آیا مطمئن هستید که می‌خواهید این تراکنش را حذف کنید؟';

  @override
  String get connectBitcoinWallet => 'اتصال کیف پول بیت‌کوین';

  @override
  String get syncFromBitcoinWallet => 'همگام‌سازی از کیف پول بیت‌کوین';

  @override
  String get importFromExchange => 'وارد کردن از صرافی';

  @override
  String get selectExchangeHint => 'یک صرافی را انتخاب کنید';

  @override
  String get noWalletsConnected => 'هنوز کیف پولی متصل نشده است.';

  @override
  String get connectFirstWallet => 'اولین کیف پول خود را برای شروع متصل کنید!';

  @override
  String get noExchangesConnected => 'هنوز صرافی‌ای متصل نشده است.';

  @override
  String get disconnectWallet => 'قطع اتصال کیف پول';

  @override
  String get disconnectExchange => 'قطع اتصال صرافی';

  @override
  String get copied => 'کپی شد!';

  @override
  String get addressCopied => 'آدرس کپی شد!';

  @override
  String labelCopied(String label) {
    return '$label کپی شد!';
  }

  @override
  String get pleaseEnterAddressAndName => 'لطفاً هم آدرس و هم نام را وارد کنید';

  @override
  String get tapToChooseAvatar => 'برای انتخاب آواتار کیف پول ضربه بزنید';

  @override
  String get saveAvatar => 'ذخیره آواتار';

  @override
  String get bitcoinPriceCatalog => 'کاتالوگ قیمت بیت‌کوین';

  @override
  String get waitingForPriceUpdates => 'در انتظار به‌روزرسانی قیمت‌ها...';

  @override
  String get sort => 'مرتب‌سازی';

  @override
  String get remove => 'حذف';

  @override
  String get removeAllTransactions => 'حذف تمام تراکنش‌ها از این منبع';

  @override
  String get helpCenterComingSoon => 'مرکز راهنما - به زودی';

  @override
  String get privacyPolicyComingSoon => 'سیاست حفظ حریم خصوصی - به زودی';

  @override
  String get twoFactorAuthComingSoon => 'احراز هویت دو مرحله‌ای - به زودی';

  @override
  String get dark => 'تیره';

  @override
  String get light => 'روشن';

  @override
  String get system => 'سیستم';

  @override
  String get noTransactionsTitle => 'تراکنشی وجود ندارد';

  @override
  String get noTransactionsDescription =>
      'هنوز هیچ تراکنشی اضافه نکرده‌اید. با دکمه پلاس زیر به صورت دستی اضافه کنید یا به طور خودکار از کیف پول کریپتو یا صرافی وارد کنید!';

  @override
  String get connectedWallets => 'کیف پول‌های متصل';

  @override
  String get connectedExchanges => 'صرافی‌های متصل';

  @override
  String get connectExchangeToSync =>
      'یک صرافی را وصل کنید تا تراکنش‌های خود را به طور خودکار همگام‌سازی کنید!';

  @override
  String get exchangeConnectedSuccess => 'صرافی با موفقیت متصل شد!';

  @override
  String get dashboard => 'داشبورد';

  @override
  String get account => 'حساب کاربری';

  @override
  String get name => 'نام';

  @override
  String get balance => 'موجودی';

  @override
  String get pleaseEnterBothAddressAndName =>
      'لطفاً هم آدرس و هم نام را وارد کنید';

  @override
  String get areYouSureDisconnectWallet =>
      'آیا مطمئن هستید که می‌خواهید این کیف پول را قطع کنید؟';

  @override
  String connectedSince(String date) {
    return 'متصل از $date';
  }

  @override
  String get filter => 'فیلتر';

  @override
  String get sortBy => 'مرتب‌سازی بر اساس';

  @override
  String get date => 'تاریخ';

  @override
  String get amount => 'مقدار';

  @override
  String get type => 'نوع';

  @override
  String get ascending => 'صعودی';

  @override
  String get descending => 'نزولی';

  @override
  String get apply => 'اعمال';

  @override
  String get reset => 'بازنشانی';

  @override
  String get filterTransactions => 'فیلتر تراکنش‌ها';

  @override
  String get transactionType => 'نوع تراکنش';

  @override
  String get buy => 'خرید';

  @override
  String get sell => 'فروش';

  @override
  String get sent => 'ارسال شده';

  @override
  String get received => 'دریافت شده';

  @override
  String get all => 'همه';

  @override
  String get dateRange => 'بازه زمانی';

  @override
  String get from => 'از';

  @override
  String get to => 'تا';

  @override
  String get source => 'منبع';

  @override
  String get wallet => 'کیف پول';

  @override
  String get exchange => 'صرافی';

  @override
  String get manual => 'دستی';

  @override
  String get editTransaction => 'ویرایش تراکنش';

  @override
  String get bitcoinAmount => 'مقدار بیت‌کوین';

  @override
  String get fiatAmount => 'مقدار فیات';

  @override
  String get fiatCurrency => 'ارز فیات';

  @override
  String get sourceType => 'نوع منبع';

  @override
  String get walletName => 'نام کیف پول';

  @override
  String get walletAddress => 'آدرس کیف پول';

  @override
  String get exchangeName => 'نام صرافی';

  @override
  String get transactionAdded => 'تراکنش با موفقیت اضافه شد';

  @override
  String get transactionUpdated => 'تراکنش با موفقیت به‌روزرسانی شد';

  @override
  String get transactionDeleted => 'تراکنش با موفقیت حذف شد';

  @override
  String get pleaseSelectTransactionType => 'لطفاً نوع تراکنش را انتخاب کنید';

  @override
  String get pleaseEnterBitcoinAmount => 'لطفاً مقدار بیت‌کوین را وارد کنید';

  @override
  String get pleaseEnterFiatAmount => 'لطفاً مقدار فیات را وارد کنید';

  @override
  String get pleaseSelectSourceType => 'لطفاً نوع منبع را انتخاب کنید';

  @override
  String get total => 'مجموع';

  @override
  String get details => 'جزئیات';

  @override
  String get timestamp => 'زمان';

  @override
  String get confirmDelete => 'تأیید حذف';

  @override
  String get areYouSureDeleteTransaction =>
      'آیا مطمئن هستید که می‌خواهید این تراکنش را حذف کنید؟';

  @override
  String get metrics => 'معیارها';

  @override
  String get overview => 'نمای کلی';

  @override
  String get totalValue => 'ارزش کل';

  @override
  String get returnLabel => 'بازگشت';

  @override
  String get roi => 'بازده سرمایه';

  @override
  String get connectExchange => 'اتصال صرافی';

  @override
  String get connectWallet => 'اتصال کیف پول';

  @override
  String get enterWalletAddress => 'آدرس کیف پول را وارد کنید';

  @override
  String get enterWalletName => 'نام کیف پول را وارد کنید';

  @override
  String get finish => 'پایان';

  @override
  String step(int current, int total) {
    return 'مرحله $current از $total';
  }

  @override
  String get selectExchange => 'انتخاب صرافی';

  @override
  String get enterApiKey => 'کلید API را وارد کنید';

  @override
  String get enterApiKeyHint =>
      'می‌توانید کلیدهای API خود را در تنظیمات حساب کاربری صرافی پیدا کنید.';

  @override
  String get apiKeyRequired => 'کلید API مورد نیاز است';

  @override
  String get enterApiSecret => 'رمز API را وارد کنید';

  @override
  String get apiSecretRequired => 'رمز API مورد نیاز است';

  @override
  String get apiKey => 'کلید API';

  @override
  String get apiSecret => 'رمز API';

  @override
  String get verifying => 'در حال تأیید...';

  @override
  String get verified => 'تأیید شده';

  @override
  String get connectionFailed => 'اتصال ناموفق';

  @override
  String get retry => 'تلاش مجدد';

  @override
  String get noData => 'داده‌ای موجود نیست';

  @override
  String get refresh => 'بروزرسانی';

  @override
  String get search => 'جستجو';

  @override
  String get searchCurrencies => 'جستجوی ارزها...';

  @override
  String get searchCurrenciesHint => 'برای یافتن ارز شروع به تایپ کنید';

  @override
  String get optional => 'اختیاری';

  @override
  String get fiatAmountRange => 'محدوده مبلغ فیات';

  @override
  String get bitcoinAmountRange => 'محدوده مبلغ بیتکوین';

  @override
  String filterWithCount(int count) {
    return 'فیلتر ($count)';
  }

  @override
  String get netFiatSpent => 'خالص فیات خرج شده';

  @override
  String get noTransactionsMatchFilters =>
      'هیچ تراکنشی با فیلترهای شما مطابقت ندارد';

  @override
  String get tryAdjustingFilters => 'تنظیمات فیلتر خود را تغییر دهید';

  @override
  String get transactionSource => 'منبع تراکنش';

  @override
  String get dateTime => 'تاریخ و زمان';

  @override
  String get whenDidYouBuySell => 'چه زمانی خریداری/فروختید?';

  @override
  String get howMuchBitcoin => 'چقدر بیتکوین؟';

  @override
  String get howMuchFiat => 'چقدر فیات؟';

  @override
  String get walletNameOptional => 'نام کیف پول (اختیاری)';

  @override
  String get connectedWalletOptional => 'کیف پول متصل (اختیاری)';

  @override
  String get sortTransactions => 'مرتب‌سازی تراکنش‌ها';

  @override
  String get pleaseEnterValidNumber => 'لطفاً یک عدد معتبر وارد کنید';

  @override
  String get connected => 'متصل';

  @override
  String get notSyncedYet => 'هنوز همگام‌سازی نشده';

  @override
  String get confirmDisconnectWallet =>
      'آیا مطمئن هستید که می‌خواهید این کیف پول را قطع کنید؟';

  @override
  String get confirmDisconnectExchange =>
      'آیا مطمئن هستید که می‌خواهید این صرافی را قطع کنید؟';

  @override
  String get removeAllTransactionsFromSource =>
      'حذف تمام تراکنش‌ها از این منبع';

  @override
  String get lastSynced => 'آخرین زمان همگام‌سازی';

  @override
  String get chooseExchange => 'انتخاب صرافی';

  @override
  String get enterApiKeys => 'کلیدهای API را وارد کنید';

  @override
  String get choose => 'انتخاب';

  @override
  String get configure => 'پیکربندی';

  @override
  String get enterAddressAndName => 'آدرس و نام را وارد کنید';

  @override
  String get walletDetails => 'جزئیات کیف پول';

  @override
  String get recentTransactions => 'تراکنش‌های اخیر';

  @override
  String get address => 'آدرس';

  @override
  String get copyAddress => 'کپی آدرس';

  @override
  String get timePeriod => 'بازه زمانی';

  @override
  String get selectDateRange => 'انتخاب بازه تاریخ';

  @override
  String get resetFilters => 'بازنشانی فیلترها';

  @override
  String get chain => 'زنجیره';

  @override
  String get status => 'وضعیت';

  @override
  String get transactionHash => 'هش تراکنش';

  @override
  String get pricePerCoin => 'قیمت به ازای هر واحد';

  @override
  String get fee => 'کارمزد';

  @override
  String get noFee => 'بدون کارمزد';

  @override
  String get marketPrice => 'قیمت بازار';

  @override
  String get currency => 'واحد پول';

  @override
  String get transactionId => 'شناسه تراکنش';

  @override
  String get selectServer => 'انتخاب سرور';

  @override
  String get selectServerSubtitle => 'آدرس سرور Hodler خود را وارد کنید.';

  @override
  String get serverAddress => 'آدرس سرور';

  @override
  String get serverAddressHint => 'https://your-server.com';

  @override
  String get changeServer => 'تغییر سرور';

  @override
  String get serverUrlValidationRequired => 'آدرس سرور الزامی است.';

  @override
  String get serverUrlValidationInvalid =>
      'یک URL معتبر با http:// یا https:// وارد کنید.';

  @override
  String get dataManagement => 'Data Management';

  @override
  String get taxExemptionPeriod => 'دوره معافیت مالیاتی';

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
