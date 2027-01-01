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
  String get registrationClosedHint =>
      'ثبت‌نام در این نمونه بسته است. برای دریافت حساب با مالک آن تماس بگیرید.';

  @override
  String get validationErrorInvalid => 'متأسفانه این کافی نیست..';

  @override
  String get passwordValidation => 'رمز عبور باید حداقل ۶ کاراکتر باشد';

  @override
  String get passwordPolicyRequirements =>
      'دست‌کم ۸ نویسه شامل یک حرف بزرگ، یک حرف کوچک، یک رقم و یک نماد استفاده کنید.';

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
  String get biometricLoginDescription =>
      'برنامه را با اثر انگشت یا چهره‌ات باز کن.';

  @override
  String get biometricLoginUnavailable =>
      'ورود بیومتریک در این دستگاه در دسترس نیست.';

  @override
  String get biometricLoginEnableReason =>
      'برای فعال‌سازی ورود بیومتریک هویتت را تأیید کن';

  @override
  String get biometricLoginEnabled => 'ورود بیومتریک فعال شد';

  @override
  String get biometricLoginDisabled => 'ورود بیومتریک غیرفعال شد';

  @override
  String get biometricLoginFailed =>
      'احراز هویت بیومتریک ناموفق بود. دوباره تلاش کن.';

  @override
  String get biometricUnlockTitle => 'باز کردن قفل هودلر';

  @override
  String get biometricUnlockReason => 'برای دسترسی به پرتفوی هویتت را تأیید کن';

  @override
  String get biometricUnlockButton => 'باز کردن قفل با بیومتریک';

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
  String get openLandingPage => 'باز کردن صفحه اصلی';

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
  String get editNote => 'ویرایش یادداشت';

  @override
  String get editWallet => 'ویرایش کیف پول';

  @override
  String get notes => 'یادداشت‌ها';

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
  String get connectedExchange => 'صرافی متصل';

  @override
  String get active => 'فعال';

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
  String get savingTransaction => 'در حال ذخیره…';

  @override
  String get optionalNotesHint => 'یادداشت‌های اختیاری…';

  @override
  String get transactionSaveSlow =>
      'سرور بیش از حد معمول طول می‌کشد. کمی صبر کنید.';

  @override
  String get transactionSaveTimedOut =>
      'سرور به‌موقع تأیید نکرد. ممکن است تراکنش ذخیره نشده باشد — پیش از افزودن دوباره، دفتر تراکنش‌ها را بررسی کنید.';

  @override
  String get transactionSaveFailed =>
      'تراکنش ذخیره نشد. ورودی‌های شما هنوز باقی است — دوباره تلاش کنید.';

  @override
  String get transactionUpdated => 'تراکنش با موفقیت به‌روزرسانی شد';

  @override
  String get transactionDeleted => 'تراکنش با موفقیت حذف شد';

  @override
  String get exportTransactions => 'خروجی';

  @override
  String get transactionsExportSuccess =>
      'خروجی گرفتن از تراکنش‌ها با موفقیت انجام شد';

  @override
  String get transactionsExportError => 'خروجی گرفتن از تراکنش‌ها ناموفق بود';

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
  String get enterPassphrase => 'عبارت عبور یا یادداشت را وارد کنید';

  @override
  String get passphraseRequired => 'عبارت عبور الزامی است';

  @override
  String get passphrase => 'عبارت عبور';

  @override
  String get verifying => 'در حال تأیید...';

  @override
  String get verified => 'تأیید شده';

  @override
  String get connectionFailed => 'اتصال ناموفق';

  @override
  String get weekly => 'هفتگی';

  @override
  String get yearly => 'سالانه';

  @override
  String get monthly => 'ماهانه';

  @override
  String get january => 'ژانویه';

  @override
  String get february => 'فوریه';

  @override
  String get march => 'مارس';

  @override
  String get april => 'آوریل';

  @override
  String get may => 'مه';

  @override
  String get june => 'ژوئن';

  @override
  String get july => 'ژوئیه';

  @override
  String get august => 'اوت';

  @override
  String get september => 'سپتامبر';

  @override
  String get october => 'اکتبر';

  @override
  String get november => 'نوامبر';

  @override
  String get december => 'دسامبر';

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
  String get exchangeNotSupported => 'توسط هودلر پشتیبانی نمی‌شود';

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
  String get treatTransactionsAsInvestments =>
      'معامله‌ها را به‌عنوان سرمایه‌گذاری در نظر بگیر';

  @override
  String get treatTransactionsAsInvestmentsInfo =>
      'معامله‌های ورودی به‌عنوان خرید و معامله‌های خروجی به‌عنوان فروش محاسبه می‌شوند، بنابراین فعالیت این کیف پول در ارزش و بازدهی پرتفوی لحاظ می‌شود.';

  @override
  String get walletDetails => 'جزئیات کیف پول';

  @override
  String get recentTransactions => 'تراکنش‌های اخیر';

  @override
  String get address => 'آدرس';

  @override
  String get copy => 'کپی';

  @override
  String get explore => 'کاوش';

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
  String get dataManagement => 'مدیریت داده‌ها';

  @override
  String get taxExemptionPeriod => 'دوره معافیت مالیاتی';

  @override
  String get taxExemptionAlwaysTaxable => 'همیشه مشمول مالیات';

  @override
  String get taxExemptionPeriodDescription =>
      'مشخص کن چه مدت باید بیت‌کوین را نگه داری تا فروش آن معاف از مالیات باشد. اگر سودها در کشور تو هرگز معاف نیستند، «همیشه مشمول مالیات» را انتخاب کن؛ برای بدون حداقل مدت، ۰ و برای دوره مشخص، تعداد سال‌ها را انتخاب کن.';

  @override
  String taxExemptionPeriodYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سال',
      one: '1 سال',
      zero: 'بدون حداقل',
    );
    return '$_temp0';
  }

  @override
  String get taxExemptionPeriodUpdated => 'دوره معافیت مالیاتی به‌روزرسانی شد';

  @override
  String get failedToChangeTaxExemptionPeriod =>
      'تغییر دوره معافیت مالیاتی ناموفق بود. دوباره تلاش کن.';

  @override
  String get backupPortfolio => 'پشتیبان‌گیری از پرتفوی';

  @override
  String get backupPortfolioInfo =>
      'یک نسخه از داده‌های پرتفوی خود را به صورت فایل JSON ذخیره کنید';

  @override
  String get restorePortfolio => 'بازیابی پرتفوی';

  @override
  String get restorePortfolioInfo =>
      'پرتفوی خود را از یک فایل پشتیبان ذخیره‌شده قبلی بازیابی کنید';

  @override
  String get restoreFromBackup => 'بازیابی از پشتیبان';

  @override
  String get portfolioBackupSuccess => 'پشتیبان پرتفوی با موفقیت ذخیره شد';

  @override
  String get portfolioRestoreSuccess => 'پرتفوی با موفقیت بازیابی شد';

  @override
  String get portfolioBackupError => 'پشتیبان‌گیری از پرتفوی ناموفق بود';

  @override
  String get backupWithoutEncryptionTitle => 'بدون رمزگذاری صادر شود؟';

  @override
  String get backupWithoutEncryptionBody =>
      'فایل شامل تمام تاریخچه تراکنش‌های شما به صورت متن ساده خواهد بود. هر کسی که آن را باز کند می‌تواند آن را بخواند. ادامه می‌دهید؟';

  @override
  String get backupWithoutEncryptionConfirm => 'صدور بدون رمزگذاری';

  @override
  String get portfolioRestoreError => 'بازیابی پرتفوی ناموفق بود';

  @override
  String get encryptionKey => 'کلید رمزنگاری';

  @override
  String get encryptionKeyHint =>
      'اختیاری - اگر پشتیبان شما رمزنگاری شده است استفاده کنید';

  @override
  String get selectBackupFile => 'انتخاب فایل پشتیبان';

  @override
  String get backupFileName => 'portfolio-backup.json';

  @override
  String get failedToLoadProfile => 'بارگذاری پروفایل ناموفق بود';

  @override
  String get failedToUpdateProfile => 'به‌روزرسانی پروفایل ناموفق بود';

  @override
  String get failedToChangePassword => 'تغییر رمز عبور ناموفق بود';

  @override
  String get failedToUploadAvatar => 'آپلود آواتار ناموفق بود';

  @override
  String get currentPassword => 'رمز عبور فعلی';

  @override
  String get newPassword => 'رمز عبور جدید';

  @override
  String get confirmNewPassword => 'تأیید رمز عبور جدید';

  @override
  String get displayName => 'نام نمایشی';

  @override
  String get changeAvatar => 'تغییر آواتار';

  @override
  String get connectWalletOrExchange =>
      'برای شروع ردیابی پرتفوی خود، یک کیف پول یا صرافی متصل کنید';

  @override
  String get helpAboutTitle => 'درباره Hodler';

  @override
  String get helpAboutBody =>
      'Hodler یک ردیاب پرتفوی بیت‌کوین با تمرکز بر حریم خصوصی است که به شما کمک می‌کند سرمایه‌گذاری‌های خود را در کیف‌پول‌ها و صرافی‌ها پایش کنید. موجودی BTC خود را دنبال کنید، سود و زیان را محاسبه کنید و همیشه از وضعیت پرتفوی خود آگاه باشید.';

  @override
  String get helpCenterIntro =>
      'پاسخ پرتکرارترین پرسش‌ها درباره هودلر، کیف پول‌ها، صرافی‌ها و پرتفوی شما. اگر پاسخ خود را پیدا نکردید، لطفاً در GitHub یک issue باز کنید.';

  @override
  String get helpWalletsTitle => 'اتصال کیف‌پول‌ها';

  @override
  String get helpWalletsBody =>
      'برای اتصال یک کیف‌پول بیت‌کوین:\n1. دکمه + را در داشبورد بزنید\n2. گزینه کیف‌پول را انتخاب کنید\n3. یک کیف‌پول سخت‌افزاری یا نرم‌افزاری انتخاب کنید و دستورها را دنبال کنید، یا آدرس بیت‌کوین را دستی جای‌گذاری کنید\n4. برای کیف‌پول نام بگذارید و آواتار انتخاب کنید\nموجودی و تراکنش‌های کیف‌پول شما به‌صورت خودکار همگام‌سازی می‌شود.';

  @override
  String get helpExchangesTitle => 'اتصال صرافی‌ها';

  @override
  String get helpExchangesBody =>
      'برای اتصال یک صرافی ارز دیجیتال:\n1. دکمه + را در داشبورد بزنید\n2. گزینه صرافی را انتخاب کنید\n3. صرافی خود را از لیست انتخاب کنید\n4. کلید API و رمز را وارد کنید\nتراکنش‌های صرافی شما به‌صورت خودکار همگام‌سازی می‌شود.';

  @override
  String get helpDashboardTitle => 'درک داشبورد';

  @override
  String get helpDashboardBody =>
      'داشبورد یک نمای کامل از پرتفوی بیت‌کوین شما ارائه می‌دهد:\nارزش پرتفوی - ارزش کل دارایی‌های BTC شما\nسود/زیان - سود یا زیان در بازه زمانی انتخاب‌شده\nنمودار - نمایش ارزش پرتفوی در طول زمان\nمعیارها - آمار کلیدی مانند مجموع BTC، میانگین قیمت و خالص سرمایه‌گذاری\nعملکرد سالانه - نمودار سود و زیان سالانه';

  @override
  String get helpTransactionsTitle => 'تراکنش‌ها';

  @override
  String get helpTransactionsBody =>
      'همه تراکنش‌های بیت‌کوین خود را در صفحه تراکنش‌ها ببینید. می‌توانید بر اساس نوع، بازه تاریخ، مقدار و منبع فیلتر کنید. بر اساس تاریخ یا مقدار مرتب‌سازی کنید. تراکنش دستی اضافه کنید. برای حذف یا ویرایش، بکشید.';

  @override
  String get helpPrivacyTitle => 'حریم خصوصی و امنیت';

  @override
  String get helpPrivacyBody =>
      'Hodler حریم خصوصی شما را جدی می‌گیرد:\nکلیدهای API شما به‌صورت امن و رمزنگاری‌شده ذخیره می‌شوند\nهمه داده‌ها از طریق HTTPS منتقل می‌شوند\nما داده‌های پرتفوی شما را ردیابی یا به اشتراک نمی‌گذاریم\nکنترل کامل دارایی‌ها با شماست - Hodler فقط خواندنی است';

  @override
  String get helpSupportTitle => 'به کمک بیشتری نیاز دارید؟';

  @override
  String get helpSupportBody =>
      'برای پشتیبانی بیشتر از طریق GitHub با ما در ارتباط باشید.';

  @override
  String get privacyLastUpdated => 'آخرین به‌روزرسانی: نوامبر ۲۰۲۶';

  @override
  String get privacyIntro =>
      'Hodler متعهد به حفاظت از حریم خصوصی شماست. این سیاست حفظ حریم خصوصی توضیح می‌دهد چگونه اطلاعات شما را جمع‌آوری، استفاده و محافظت می‌کنیم.';

  @override
  String get privacyCollectTitle => 'اطلاعاتی که جمع‌آوری می‌کنیم';

  @override
  String get privacyCollectBody =>
      'ما فقط حداقل اطلاعات لازم را جمع‌آوری می‌کنیم:\nاطلاعات حساب: ایمیل و رمز عبور برای احراز هویت\nداده‌های پرتفوی: آدرس‌های بیت‌کوین، تاریخچه تراکنش‌ها، کلیدهای API صرافی\nترجیحات: ارز نمایش، ترجیح تم، انتخاب زبان\nما اطلاعات شناسایی شخصی، داده مکانی، شناسه دستگاه یا تحلیل استفاده جمع‌آوری نمی‌کنیم.';

  @override
  String get privacyUseTitle => 'نحوه استفاده از اطلاعات شما';

  @override
  String get privacyUseBody =>
      'اطلاعات شما صرفاً برای ارائه ردیابی و نمایش پرتفوی، همگام‌سازی داده‌های تراکنش از صرافی‌های متصل و شخصی‌سازی تجربه شما در برنامه استفاده می‌شود. ما هرگز اطلاعات شخصی شما را به شخص ثالث نمی‌فروشیم، مبادله نمی‌کنیم یا به اشتراک نمی‌گذاریم.';

  @override
  String get privacySecurityTitle => 'ذخیره‌سازی داده و امنیت';

  @override
  String get privacySecurityBody =>
      'ما اقدامات امنیتی استاندارد صنعت را پیاده‌سازی می‌کنیم، از جمله رمزنگاری سرتاسری برای داده‌های حساس در حال انتقال، ذخیره‌سازی رمزنگاری‌شده برای کلیدهای API و اسرار، احراز هویت امن با توکن‌های JWT و ممیزی‌های امنیتی منظم.';

  @override
  String get privacyThirdPartyTitle => 'خدمات شخص ثالث';

  @override
  String get privacyThirdPartyBody =>
      'Hodler فقط به درخواست شما با صرافی‌های رمزارزی شخص ثالث یکپارچه می‌شود. هر یکپارچه‌سازی نیازمند مجوز صریح از طریق کلید API است. ما فقط دسترسی خواندنی به داده‌های تراکنش شما داریم.';

  @override
  String get privacyExternalTitle => 'پیوندهای خارجی و پشتیبانی';

  @override
  String get privacyExternalBody =>
      'هودلر پیوندهایی به وب‌سایت‌های خارجی دارد، از جمله مخزن GitHub پروژه و پلتفرم Buy Me a Coffee. با باز کردن چنین پیوندی، از هودلر خارج می‌شوید و سیاست حفظ حریم خصوصی ارائه‌دهنده مربوط اعمال می‌شود. هودلر هیچ داده شخصی به این ارائه‌دهندگان منتقل نمی‌کند؛ مرورگر یا دستگاه شما مستقیماً به آن‌ها متصل می‌شود. ما هیچ کنترلی بر محتوا یا پردازش داده این سایت‌های شخص ثالث نداریم.';

  @override
  String get privacyRightsTitle => 'حقوق شما';

  @override
  String get privacyRightsBody =>
      'بر اساس GDPR و قوانین حریم خصوصی قابل اجرا، شما حق دسترسی، اصلاح یا حذف داده‌های شخصی، خروجی گرفتن از داده‌ها و اعتراض به پردازش داده‌ها را دارید. برای استفاده از این حقوق، از طریق مخزن GitHub ما با ما تماس بگیرید.';

  @override
  String get privacyChangesTitle => 'تغییرات این سیاست';

  @override
  String get privacyChangesBody =>
      'ممکن است این سیاست حفظ حریم خصوصی را هر از گاهی به‌روزرسانی کنیم. هرگونه تغییر را با انتشار سیاست جدید در برنامه به شما اطلاع می‌دهیم. ادامه استفاده از Hodler پس از تغییرات به منزله پذیرش آن است.';

  @override
  String get privacyContactTitle => 'تماس';

  @override
  String get privacyContactBody =>
      'برای پرسش درباره این سیاست حفظ حریم خصوصی، لطفاً در مخزن GitHub ما یک issue باز کنید.';

  @override
  String get currentPasswordHint => 'رمز عبور فعلی را وارد کنید';

  @override
  String get newPasswordHint => 'رمز عبور جدید را وارد کنید';

  @override
  String get confirmNewPasswordHint => 'رمز عبور جدید را تأیید کنید';

  @override
  String get pleaseEnterCurrentPassword =>
      'لطفاً رمز عبور فعلی خود را وارد کنید';

  @override
  String get pleaseEnterNewPassword => 'لطفاً یک رمز عبور جدید وارد کنید';

  @override
  String get passwordAtLeast8Characters => 'رمز عبور باید حداقل ۸ کاراکتر باشد';

  @override
  String get pleaseConfirmNewPassword =>
      'لطفاً رمز عبور جدید خود را تأیید کنید';

  @override
  String get passwordsDoNotMatch => 'رمزهای عبور مطابقت ندارند';

  @override
  String get enterDisplayName => 'نام نمایشی خود را وارد کنید';

  @override
  String get pleaseEnterDisplayName => 'لطفاً یک نام نمایشی وارد کنید';

  @override
  String get avatarUploadComingSoon => 'آپلود آواتار به‌زودی اضافه می‌شود';

  @override
  String get yearlyPerformance => 'عملکرد سالانه';

  @override
  String get netGainsLossesPerYear => 'خالص سود/زیان در هر سال';

  @override
  String get portfolioTitle => 'پرتفوی';

  @override
  String get online => 'آنلاین';

  @override
  String get offline => 'آفلاین';

  @override
  String get live => 'زنده';

  @override
  String get totalBitcoin => 'کل بیت‌کوین';

  @override
  String get totalPL => 'سود/زیان کل';

  @override
  String get btcPrice => 'قیمت BTC';

  @override
  String get avgCost => 'میانگین هزینه';

  @override
  String get netInvested => 'خالص سرمایه‌گذاری';

  @override
  String get taxFreeAmount => 'مبلغ معاف از مالیات';

  @override
  String get totalBitcoinTooltip =>
      'بیت‌کوین‌هایی که با خرید به دست آورده‌اید منهای بیت‌کوین‌های فروخته‌شده. تراکنش‌های کیف پول فقط وقتی حساب می‌شوند که آن کیف پول به‌عنوان سرمایه‌گذاری علامت‌گذاری شده باشد.';

  @override
  String get totalPlTooltip =>
      'ارزش فعلی پرتفوی منهای مبلغ خالص سرمایه‌گذاری‌شده. درصد، بازده نسبت به سرمایه خالص است.';

  @override
  String get btcPriceTooltip => 'قیمت بازار فعلی ۱ بیت‌کوین به ارز نمایش شما.';

  @override
  String get avgCostTooltip =>
      'هزینه میانگین وزنی شما: سرمایه‌گذاری خالص تقسیم بر بیت‌کوینی که هنوز دارید. این قیمت سربه‌سر شماست.';

  @override
  String get netInvestedTooltip =>
      'فیات خرج‌شده برای خریدها منهای فیات دریافت‌شده از فروش‌ها.';

  @override
  String get taxFreeAmountTooltip =>
      'مبلغ فیاتی که امروز می‌توانید با فروش بیت‌کوین‌هایی که بیش از دوره معافیت مالیاتی نگه داشته‌اید، به‌صورت معاف از مالیات نقد کنید.';

  @override
  String get netBtcTooltip =>
      'بیت‌کوین خالص به‌دست‌آمده از خرید و فروش. انتقال‌های کیف پول فقط وقتی حساب می‌شوند که کیف پول به‌عنوان سرمایه‌گذاری علامت‌گذاری شده باشد.';

  @override
  String get netFiatTooltip =>
      'فیات خالص سرمایه‌گذاری‌شده: خریدها منهای فروش‌ها.';

  @override
  String get portfolioValueTooltip =>
      'ارزش بازار بیت‌کوین‌های شما با قیمت فعلی.';

  @override
  String get gain => 'سود';

  @override
  String get loss => 'زیان';

  @override
  String get viewLedger => 'مشاهده دفتر';

  @override
  String get browseLedgerDescription =>
      'دفتر کامل خریدها، فروش‌ها و انتقال‌ها را در همه منابع مرور کنید.';

  @override
  String yearPerformanceTitle(int year) {
    return 'عملکرد سال $year';
  }

  @override
  String get netGain => 'سود خالص';

  @override
  String get netLoss => 'زیان خالص';

  @override
  String get fiscalYear => 'سال مالی';

  @override
  String get portfolioValueMonthly => 'ارزش پرتفوی · ماهانه';

  @override
  String get chartMonthlySubtitle => 'معادل قیمت بسته شدن ۱۲ ماهه در ';

  @override
  String transactionsInYear(Object year) {
    return 'تراکنش‌ها در $year';
  }

  @override
  String get transactionsInYearSubtitle =>
      'تمام خریدها، فروش‌ها و انتقال‌های ثبت‌شده در این سال مالی.';

  @override
  String get fiatPriceLabel => 'قیمت فیات:';

  @override
  String get synced => 'همگام‌سازی شده';

  @override
  String get syncing => 'در حال همگام‌سازی';

  @override
  String get syncFailed => 'همگام‌سازی ناموفق';

  @override
  String get invalidWalletAddress => 'نشانی کیف پول نامعتبر';

  @override
  String get retrySync => 'تلاش دوباره برای همگام‌سازی';

  @override
  String get syncFailedGeneric =>
      'همگام‌سازی کیف پول انجام نشد. اتصال به سرور Esplora/mempool را بررسی کنید و دوباره تلاش کنید.';

  @override
  String get syncFailedProvider =>
      'Hodler نتوانست این کیف پول را همگام‌سازی کند. بررسی کنید که نشانی معتبر و سرور Esplora/mempool در دسترس باشد، سپس دوباره تلاش کنید.';

  @override
  String get syncFailedInvalidAddress =>
      'این نشانی بیت‌کوین معتبری نیست. این کیف پول را حذف کنید و آن را با نشانی درست دوباره متصل کنید.';

  @override
  String get syncFailedHistoryMismatch =>
      'تراکنش‌های واردشده با موجودی کیف پول مطابقت ندارند. دوباره همگام‌سازی را امتحان کنید.';

  @override
  String get retryRequestFailed =>
      'درخواست تلاش دوباره برای همگام‌سازی شروع نشد. کمی بعد دوباره امتحان کنید.';

  @override
  String get watchOnly => 'فقط مشاهده';

  @override
  String get publicAddress => 'آدرس عمومی';

  @override
  String get publicAddresses => 'آدرس‌های عمومی';

  @override
  String addressesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آدرس',
      one: 'یک آدرس',
    );
    return '$_temp0';
  }

  @override
  String get showAllAddresses => 'نمایش همه آدرس‌ها';

  @override
  String get primaryAddress => 'اصلی';

  @override
  String get noAddresses => 'هیچ آدرسی ثبت نشده است';

  @override
  String get showQrCode => 'نمایش کد QR';

  @override
  String get network_label => 'شبکه';

  @override
  String get derivation => 'اشتقاق';

  @override
  String get recentActivity => 'فعالیت‌های اخیر';

  @override
  String get ledger => 'دفتر کل';

  @override
  String get transactionLedgerDescription =>
      'ثبت یکپارچه از هر خرید، فروش و جابجایی درون‌زنجیره‌ای در تمام منابع متصل شما.';

  @override
  String get netBtc => 'بیت‌کوین خالص';

  @override
  String get netFiat => 'فیات خالص';

  @override
  String get searchTransactionsHint => 'جستجوی شناسه، منبع، هش...';

  @override
  String get transactionColumn => 'تراکنش';

  @override
  String get valueColumn => 'ارزش';

  @override
  String showingTransactionsCount(int count, int total) {
    return 'نمایش $count از $total تراکنش';
  }

  @override
  String get statusOK => 'تایید';

  @override
  String get totalProceeds => 'درآمد کل';

  @override
  String get totalCost => 'هزینه کل';

  @override
  String get netMoved => 'خالص جابجا شده';

  @override
  String get unitPrice => 'قیمت واحد';

  @override
  String get onChain => 'درون‌زنجیره‌ای';

  @override
  String get txHash => 'هش تراکنش';

  @override
  String get copiedToClipboard => 'در کلیپ‌بورد کپی شد';

  @override
  String get viewOnExplorer => 'مشاهده در کاوشگر';

  @override
  String get verifiedAgainstSourceLedger => 'تایید شده در برابر دفتر منبع';

  @override
  String get closeAction => 'بستن';

  @override
  String get newest => 'جدیدترین';

  @override
  String get oldest => 'قدیمی‌ترین';

  @override
  String get highAmount => 'بالاترین';

  @override
  String get lowAmount => 'پایین‌ترین';

  @override
  String get amountSection => 'مقدار';

  @override
  String get openIssueOnGithub => 'باز کردن issue در GitHub';

  @override
  String get communityAndSupport => 'انجمن و پشتیبانی';

  @override
  String get githubStarTitle => 'با ستاره دادن در GitHub از هودلر حمایت کنید';

  @override
  String get githubStarSubtitle =>
      'هودلر رایگان و متن‌باز است. ستاره دادن به دیگران کمک می‌کند پروژه را پیدا کنند و انگیزه‌ای برای توسعه بیشتر است.';

  @override
  String get githubStarButton => 'ستاره دادن در GitHub';

  @override
  String get donateTitle => 'حمایت از هودلر';

  @override
  String get donateSubtitle =>
      'اگر هودلر در پیگیری پرتفوی شما مفید است، می‌توانید به روشی که برایتان مناسب است تشکر کنید.';

  @override
  String get donationLegalNote =>
      'فقط حمایت داوطلبانه. این یک کمک مالی قابل کسر از مالیات نیست و هیچ حق دریافت کالا یا خدماتی ایجاد نمی‌کند. هودلر بدون حمایت نیز رایگان و کاملاً کارآمد می‌ماند. دکمه‌های قهوه، Ko-fi، Patreon و Liberapay سایت‌های buymeacoffee.com (Buy Me a Coffee، آمریکا)، ko-fi.com (Ko-fi)، patreon.com (Patreon) یا liberapay.com (Liberapay) را در مرورگر شما باز می‌کنند؛ سیاست حفظ حریم خصوصی و شرایط آن ارائه‌دهنده در آنجا اعمال می‌شود. دکمه بیت‌کوین آدرس روی زنجیره این نسخه را در یک پنجره باز می‌کند؛ هودلر پرداخت را پردازش نمی‌کند.';

  @override
  String get externalLinkOpenFailed =>
      'باز کردن پیوند ممکن نشد. لطفاً دوباره تلاش کنید.';

  @override
  String get genericErrorMessage => 'مشکلی پیش آمد. لطفاً دوباره تلاش کنید.';

  @override
  String get serverUrlHint =>
      'سرورهای میزبانی‌شدهٔ شخصی می‌توانند در شبکهٔ محلی از http:// استفاده کنند. برای نشانی‌های عمومی از https:// استفاده کنید.';

  @override
  String get close => 'بستن';

  @override
  String get showPassword => 'نمایش گذرواژه';

  @override
  String get hidePassword => 'پنهان‌کردن گذرواژه';

  @override
  String get syncTransactions => 'همگام‌سازی تراکنش‌ها';

  @override
  String get selectDate => 'انتخاب تاریخ';

  @override
  String get pasteAddress => 'جای‌گذاری نشانی';

  @override
  String get avatarColorOption => 'رنگ آواتار';

  @override
  String get avatarIconOption => 'نماد آواتار';

  @override
  String get useWalletLogo => 'استفاده از لوگوی کیف پول';

  @override
  String get discardChangesTitle => 'تغییرات دور انداخته شود؟';

  @override
  String get discard => 'دور انداختن';

  @override
  String get selectWalletHint =>
      'نحوه اتصال کیف‌پول بیت‌کوین خود را انتخاب کنید.';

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
  String get walletMethodBitbox => 'Descriptor از برنامه BitBox';

  @override
  String get walletMethodColdcard => 'Descriptor مستقیم از دستگاه';

  @override
  String get walletMethodCoordinator => 'xpub با یک هماهنگ‌کننده';

  @override
  String get walletMethodKeystone => 'xpub با QR یا microSD';

  @override
  String get walletMethodLiana => 'فایل Descriptor مینی‌اسکریپت';

  @override
  String get walletMethodManual => 'یک آدرس دریافت را جای‌گذاری کنید';

  @override
  String get walletTypeManual => 'ورود دستی';

  @override
  String get enterAddressManually => 'آدرس کیف‌پول را دستی وارد کنید';

  @override
  String get walletManualHint =>
      'آدرس دریافت را از برنامه کیف‌پول کپی کنید و در پایین جای‌گذاری کنید.';

  @override
  String get bitboxDefaultWalletName => 'کیف‌پول BitBox';

  @override
  String get walletDescriptorLabel => 'Descriptor (wpkh) یا xpub';

  @override
  String get walletDescriptorHint =>
      'Descriptor یا xpub این کیف پول را جای‌گذاری کنید';

  @override
  String get walletDescriptorHelper =>
      'از Descriptor نیتیو سگویت (با wpkh شروع می‌شود) یا کلید عمومی گسترده استفاده کنید. فقط‌خواندنی: Hodler موجودی را می‌خواند و نمی‌تواند وجهی خرج کند.';

  @override
  String get walletInstructionsTitle => 'کجا آن را پیدا کنید';

  @override
  String get bitboxInstructions =>
      'در برنامه BitBox، حساب بیت‌کوین خود را انتخاب کنید، Account info → View account details را باز کنید و Descriptor (wpkh) یا Extended public key را کپی کنید. این کلید فقط‌خواندنی به Hodler اجازه می‌دهد موجودی و آدرس‌ها را بدون دستگاه بخواند؛ نمی‌تواند وجهی خرج کند.';

  @override
  String get coldcardInstructions =>
      'روی دستگاه Advanced/Tools → Export Wallet → Descriptor را باز کنید، حساب خود را انتخاب کنید، Segwit P2WPKH را بزنید و به کارت SD، دیسک مجازی یا QR صادر کنید. رشته کامل wpkh() همراه با checksum را جای‌گذاری کنید.';

  @override
  String get ledgerInstructions =>
      'Ledger فقط xpub حساب را صادر می‌کند. آن را به یک هماهنگ‌کننده مانند Sparrow، Specter یا Entropy Lab وصل کنید، xpub را در m/84\'/0\'/0\' صادر و روی دستگاه تأیید کنید. Descriptor ساخته‌شده یا خود xpub را جای‌گذاری کنید.';

  @override
  String get trezorInstructions =>
      'Trezor را به هماهنگ‌کننده‌ای مانند Sparrow یا Specter وصل کنید تا xpub در m/84\'/0\'/0\' صادر شود، یا trezorctl btc get-descriptor -t wpkh -n 0 را اجرا کنید. Descriptor یا xpub را جای‌گذاری و صدور را روی دستگاه تأیید کنید.';

  @override
  String get keystoneInstructions =>
      'در Keystone، Receive BTC → […] → Export xPub را باز کنید تا xpub به‌صورت QR نمایش داده شود، یا آن را به microSD صادر کنید. xpub یا Descriptor wpkh() ساخته‌شده توسط Sparrow، Specter یا Nunchuk را جای‌گذاری کنید.';

  @override
  String get lianaInstructions =>
      'در Liana، Settings → Wallet → Export descriptor را باز کنید و فایل را ذخیره کنید. محتوای آن را جای‌گذاری کنید. کیف پول‌های Liana با مسیر بازیابی، مینی‌اسکریپت صادر می‌کنند؛ Descriptor wpkh() یک کیف پول تک‌کلید را وارد کنید.';

  @override
  String get changeWallet => 'تغییر کیف‌پول';

  @override
  String get netOfBuysAndTransfers => 'خالص خریدها و انتقال‌ها';

  @override
  String get aes256Encrypted => 'رمزگذاری‌شده با AES-256';

  @override
  String get backToLogin => 'بازگشت به ورود';

  @override
  String get twoFactorRequiredTitle => 'احراز هویت دو مرحله‌ای';

  @override
  String get twoFactorRequiredDescription =>
      'برای تکمیل ورود، کد ۶ رقمی برنامه احراز هویت خود را وارد کنید.';

  @override
  String get twoFactorEnterCode => 'کد احراز هویت';

  @override
  String get twoFactorRecoveryCode => 'کد بازیابی';

  @override
  String get twoFactorVerify => 'تأیید';

  @override
  String get twoFactorUseRecoveryCode => 'استفاده از کد بازیابی';

  @override
  String get twoFactorUseTotpCode => 'استفاده از کد برنامه احراز هویت';

  @override
  String get twoFactorInvalidCode =>
      'این کد معتبر نیست. لطفاً دوباره تلاش کنید.';

  @override
  String get twoFactorChallengeExpired =>
      'نشست تأیید منقضی شده است. لطفاً دوباره وارد شوید.';

  @override
  String get twoFactorTooManyAttempts =>
      'تلاش‌های بیش از حد. لطفاً کمی صبر کنید و دوباره تلاش کنید.';

  @override
  String get twoFactorDisabled => 'احراز هویت دو مرحله‌ای غیرفعال است';

  @override
  String get twoFactorNotEnabledDescription =>
      'با یک برنامه احراز هویت از حساب خود محافظت کنید. همچنین کدهای بازیابی یک‌بارمصرف دریافت خواهید کرد.';

  @override
  String get twoFactorSetUp => 'راه‌اندازی برنامه احراز هویت';

  @override
  String get twoFactorSetupTitle => 'برنامه احراز هویت خود را راه‌اندازی کنید';

  @override
  String get twoFactorSetupDescription =>
      'کد QR را با برنامه احراز هویت خود اسکن کنید، سپس کد ۶ رقمی نمایش‌داده‌شده را وارد کنید.';

  @override
  String get twoFactorScanQr =>
      'این کد QR را با برنامه احراز هویت خود اسکن کنید.';

  @override
  String get twoFactorManualKey =>
      'نمی‌توانید اسکن کنید؟ این کلید را دستی وارد کنید:';

  @override
  String get twoFactorCopyKey => 'کپی کلید';

  @override
  String get twoFactorConfirmCode => 'کد ۶ رقمی';

  @override
  String get twoFactorEnable => 'فعال‌سازی احراز هویت دو مرحله‌ای';

  @override
  String get twoFactorRecoveryCodesTitle => 'کدهای بازیابی خود را ذخیره کنید';

  @override
  String get twoFactorRegenerateRecoveryCodes => 'تولید مجدد کدهای بازیابی';

  @override
  String get twoFactorRecoveryCodesWarning =>
      'در صورت از دست دادن دسترسی به برنامه احراز هویت، هر یک از این کدها یک بار برای ورود قابل استفاده است.';

  @override
  String get twoFactorCopyAll => 'کپی همه کدها';

  @override
  String get twoFactorRecoveryCodesShownOnce =>
      'این کدها فقط یک بار نمایش داده می‌شوند. آن‌ها را در جای امنی نگه دارید.';

  @override
  String get twoFactorDone => 'تمام';

  @override
  String get twoFactorEnabled => 'احراز هویت دو مرحله‌ای فعال است';

  @override
  String get twoFactorEnabledDescription =>
      'هنگام ورود، کدی از برنامه احراز هویت شما خواسته می‌شود.';

  @override
  String get twoFactorRecoveryCodesRemaining => 'کدهای بازیابی باقی‌مانده';

  @override
  String get twoFactorDisableTitle => 'غیرفعال‌سازی احراز هویت دو مرحله‌ای';

  @override
  String get twoFactorDisableConfirm => 'غیرفعال کردن';

  @override
  String get twoFactorDisableDialogDescription =>
      'پس از این فقط با رمز عبور خود وارد می‌شوید. رمز عبور و کد ۶ رقمی فعلی برنامه احراز هویت خود را تأیید کنید.';

  @override
  String get twoFactorPasswordToDisable => 'رمز عبور';

  @override
  String get twoFactorCodeToDisable => 'کد احراز هویت';

  @override
  String get twoFactorRegenerateDialogDescription =>
      'برای جایگزینی کدهای بازیابی، یک کد احراز هویت یا بازیابی فعلی وارد کنید.';

  @override
  String get twoFactorCurrentCode => 'کد فعلی';

  @override
  String get twoFactorSetupFailed =>
      'راه‌اندازی احراز هویت دو مرحله‌ای آغاز نشد. لطفاً دوباره تلاش کنید.';

  @override
  String get twoFactorEnableFailed =>
      'فعال‌سازی احراز هویت دو مرحله‌ای ممکن نشد. لطفاً دوباره تلاش کنید.';

  @override
  String get twoFactorDisableFailed =>
      'غیرفعال‌سازی احراز هویت دو مرحله‌ای ممکن نشد. لطفاً دوباره تلاش کنید.';

  @override
  String get twoFactorRecoveryCodesFailed =>
      'به‌روزرسانی کدهای بازیابی ممکن نشد. لطفاً دوباره تلاش کنید.';

  @override
  String get twoFactorInvalidPassword => 'این رمز عبور درست نیست.';

  @override
  String get authInvalidCredentials => 'ایمیل یا رمز عبور نامعتبر است.';

  @override
  String get authLoginFailed =>
      'ورود ناموفق بود. لطفاً اطلاعات ورود خود را بررسی کنید و دوباره تلاش کنید.';

  @override
  String get authRegistrationFailed =>
      'ثبت‌نام ناموفق بود. لطفاً دوباره تلاش کنید.';

  @override
  String get authTwoFactorStartFailed =>
      'شروع احراز هویت دو مرحله‌ای ممکن نشد. لطفاً دوباره تلاش کنید.';

  @override
  String get authUnexpectedError =>
      'خطای غیرمنتظره‌ای رخ داد. لطفاً دوباره تلاش کنید.';

  @override
  String get authRequestTimeout =>
      'زمان درخواست به پایان رسید. لطفاً اتصال اینترنت خود را بررسی کنید و دوباره تلاش کنید.';

  @override
  String get authServerUnreachable =>
      'دسترسی به سرور ممکن نیست. اتصال اینترنت یا آدرس سرور را بررسی کنید و دوباره تلاش کنید.';

  @override
  String get authServerUnavailable =>
      'سرور موقتاً در دسترس نیست. لطفاً بعداً دوباره تلاش کنید.';

  @override
  String get authResourceNotFound =>
      'منبع یافت نشد. لطفاً بعداً دوباره تلاش کنید.';

  @override
  String get authRequestCancelled => 'درخواست لغو شد. لطفاً دوباره تلاش کنید.';

  @override
  String get authTooManyAttempts =>
      'تلاش‌های بیش از حد. لطفاً کمی صبر کنید و دوباره تلاش کنید.';

  @override
  String get authUserCreated => 'کاربر با موفقیت ثبت‌نام شد!';

  @override
  String get hideValues => 'پنهان کردن مقادیر';

  @override
  String get showValues => 'نمایش مقادیر';

  @override
  String get valuesHidden => 'مقادیر پنهان است';

  @override
  String get landingNavProduct => 'محصول';

  @override
  String get landingNavPrivacy => 'حریم خصوصی';

  @override
  String get landingNavIntegrations => 'یکپارچه‌سازی‌ها';

  @override
  String get landingNavFaq => 'پرسش‌های متداول';

  @override
  String get landingOpenApp => 'باز کردن Hodler';

  @override
  String get landingOpenAppShort => 'باز کردن برنامه';

  @override
  String get landingViewGithub => 'مشاهده در GitHub';

  @override
  String get landingHeroTitleLead => 'بیت‌کوین شما.';

  @override
  String get landingHeroTitleAccent => 'در یک نگاه.';

  @override
  String get landingHeroBody =>
      'همه کیف‌پول‌ها و صرافی‌ها را در یک پرتفوی خصوصی دنبال کن. ببین چه داری، چقدر خریده‌اند و چه مقدار را می‌توانی بدون مالیات بفروشی — بدون اینکه اعدادت را به یک ارائه‌دهنده بسپاری.';

  @override
  String get landingTrustSelfHosted => 'قابل میزبانی شخصی';

  @override
  String get landingTrustWatchOnly => 'فقط خواندنی';

  @override
  String get landingTrustOpenSource => 'متن‌باز';

  @override
  String get landingIllustrative =>
      'داده‌های نمونه — اعداد واقعی از سرور خودت می‌آید.';

  @override
  String get landingWallets => 'کیف‌پول‌ها';

  @override
  String get landingIntegrationsTitle =>
      'کیف‌پول‌ها و صرافی‌های خودت را بیاور.';

  @override
  String get landingIntegrationsBody =>
      'کیف‌پول‌ها را فقط خواندنی وصل کن، هر آدرس بیت‌کوین را اضافه کن یا یک حساب صرافی را با کلیدهای API فقط‌خواندنی متصل کن. Hodler هرگز عبارت بازیابی، کلید خصوصی یا امضا نمی‌خواهد.';

  @override
  String get landingIntegrationsPrev => 'یکپارچه‌سازی‌های قبلی';

  @override
  String get landingIntegrationsNext => 'یکپارچه‌سازی‌های بعدی';

  @override
  String get landingAnyAddress => 'هر آدرس بیت‌کوین';

  @override
  String get landingHowConnectionsWork => 'اتصال‌ها چگونه کار می‌کنند';

  @override
  String get landingFeaturesTitle => 'شفافیت بیشتر در هر قدم.';

  @override
  String get landingFeature1Title => 'هر ساتوشی. یک تصویر روشن.';

  @override
  String get landingFeature1Body =>
      'موجودی، میانگین هزینه، سود و زیان، سرمایه‌گذاری خالص و عملکرد سالانه، همه در یک کارت که قیمت زنده را دنبال می‌کند.';

  @override
  String get landingFeature1Point1 =>
      'ارزش پرتفوی و سود/زیان، با درصد کنار مبلغ';

  @override
  String get landingFeature1Point2 =>
      'میانگین هزینه و سرمایه‌گذاری خالص برای کل پرتفوی';

  @override
  String get landingFeature1Point3 => 'سود و زیان هر سال، سال به سال';

  @override
  String get landingFeature2Title => 'کل دفتر. از هر منبع.';

  @override
  String get landingFeature2Body =>
      'ورودی‌های دستی، معاملات صرافی و فعالیت آنچین کیف‌پول در یک دفتر قابل فیلتر. هر ردیف را برای جزئیات، یادداشت یا مرورگر بلاک باز کن.';

  @override
  String get landingFeature2Point1 => 'فیلتر بر اساس سال، نوع یا صرافی';

  @override
  String get landingFeature2Point2 =>
      'ردیف‌های آنچین تا وقتی کیف‌پول متصل است فقط خواندنی می‌مانند';

  @override
  String get landingFeature2Point3 =>
      'یادداشت کیف‌پول را ویرایش کن بدون اینکه ردیف آنچین به معامله دستی تبدیل شود';

  @override
  String get landingFeature3Title => 'بدان چه را می‌توانی بدون مالیات بفروشی.';

  @override
  String get landingFeature3Body =>
      'دوره نگهداری کشورت را تعیین کن. Hodler آن را روی دفترت اعمال می‌کند و مبلغ فیات را نشان می‌دهد که امروز می‌توانی بدون مالیات نقد کنی.';

  @override
  String get landingFeature3Point1 =>
      'یک سال، پنج سال، بدون حداقل، یا همیشه مشمول مالیات';

  @override
  String get landingFeature3Point2 =>
      'مبلغ معاف از مالیات با قیمت زنده بیت‌کوین همراه است';

  @override
  String get landingFeature3Point3 =>
      'یک ضربه همه اعداد پرتفوی را در کل برنامه پنهان می‌کند';

  @override
  String get landingEverywhereTitleLead => 'یک پرتفوی.';

  @override
  String get landingEverywhereTitleAccent => 'هر نمایشگر.';

  @override
  String get landingEverywhereBody =>
      'پشت میز یا در حرکت. هر نمایشگر از همان سرور می‌خواند، پس دفتر، نمودار و رقم مالیاتی هرگز از هم جدا نمی‌شوند.';

  @override
  String get landingEverywhereWeb => 'اپ وب (PWA)';

  @override
  String get landingEverywhereAndroid => 'اندروید (APK)';

  @override
  String get landingEverywhereAlt => 'همان پرتفوی روی رایانه، تبلت و گوشی.';

  @override
  String get landingTaxFreeAmount => 'مبلغ معاف از مالیات';

  @override
  String get landingHoldingPeriod => 'دوره نگهداری';

  @override
  String get landingHoldingNone => 'بدون حداقل';

  @override
  String get landingHoldingOneYear => '۱ سال';

  @override
  String get landingHoldingFiveYears => '۵ سال';

  @override
  String get landingOfPortfolio => 'از پرتفوی';

  @override
  String get landingPrivacyToggle => 'تغییر حالت حریم خصوصی';

  @override
  String get landingPrivacyDemo =>
      'امتحان کن — حالت حریم خصوصی در برنامه یک ضربه فاصله دارد.';

  @override
  String get landingPrivacyTitle => 'سرور تو. کلیدهای تو. اعداد تو.';

  @override
  String get landingPrivacyBody =>
      'Hodler نزد ما حساب کاربری، تبلیغ یا پرداخت اجباری ندارد. آدرس یک Hodler API را می‌پرسد و بعد فقط با همان سرور حرف می‌زند. نمونه خودت را اجرا کن یا از نمونه‌ای که به آن اعتماد داری استفاده کن.';

  @override
  String get landingPrivacyPoint1Title => 'فقط خواندنی به‌صورت طراحی';

  @override
  String get landingPrivacyPoint1Body =>
      'فقط descriptor، xpub و آدرس‌های عمومی. بدون امضا، بدون عبارت بازیابی.';

  @override
  String get landingPrivacyPoint2Title => 'میزبانی شخصی وقتی بخواهی';

  @override
  String get landingPrivacyPoint2Body =>
      'نسخه وب به‌صورت ایمیج Docker منتشر می‌شود. اپ اندروید هر آدرس سروری را می‌پذیرد.';

  @override
  String get landingPrivacyPoint3Title => 'خصوصی به‌صورت پیش‌فرض';

  @override
  String get landingPrivacyPoint3Body =>
      'حالت حریم خصوصی اعداد پرتفوی، نمودارها و نشان‌های سود/زیان را در کل برنامه پنهان می‌کند.';

  @override
  String get landingReadSource => 'کد منبع را بخوان';

  @override
  String get landingLanguagesTitle => 'دوازده ارز. پنج زبان. یک بیت‌کوین.';

  @override
  String get landingLanguagesBody =>
      'هر عدد را به ارز فیاتی که با آن فکر می‌کنی بخوان. رابط به انگلیسی، آلمانی، اسپانیایی، فارسی و عربی با چیدمان کامل راست‌به‌چپ ارائه می‌شود.';

  @override
  String get landingCurrencies => 'ارزها';

  @override
  String get landingLanguages => 'زبان‌ها';

  @override
  String get landingLanguageNote =>
      'کل برنامه از زبانی که اینجا انتخاب می‌کنی پیروی می‌کند.';

  @override
  String get landingFaqTitle => 'چند نکته که خوب است بدانی.';

  @override
  String get landingFaqConnectionsQ => 'اتصال‌ها چگونه کار می‌کنند؟';

  @override
  String get landingFaqConnectionsA =>
      'یک کیف‌پول یا صرافی را انتخاب کن و آنچه در اختیارت می‌گذارد را جای‌گذاری کن: descriptor یا کلید عمومی گستردهٔ کیف‌پول، هر آدرس بیت‌کوین، یا کلیدهای API فقط‌خواندنی برای یک صرافی پشتیبانی‌شده. Hodler آن را به سرور خودت می‌رساند و سرور موجودی و تاریخچه را از زنجیره یا صرافی می‌خواند.\n\nچیزی که بتواند سکه‌ای خرج کند از Hodler نمی‌گذرد: نه عبارت بازیابی، نه کلید خصوصی، نه امضا. هر زمان خواستی اتصال را حذف کن و کلید صرافی را همان‌جا باطل کن تا از مبدأ قطع شود.';

  @override
  String get landingFaq1Q => 'آیا باید سرور خودم را اجرا کنم؟';

  @override
  String get landingFaq1A =>
      'Hodler به یک Hodler API نیاز دارد. برنامه را به نمونه‌ای که خودت اداره می‌کنی یا به آن اعتماد داری وصل کن؛ حسابی نزد ما وجود ندارد و چیزی جای دیگری فرستاده نمی‌شود.';

  @override
  String get landingFaq2Q => 'آیا Hodler هرگز کلیدهایم را می‌بیند؟';

  @override
  String get landingFaq2A =>
      'نه. اتصال کیف‌پول‌ها فقط خواندنی است: یک descriptor، کلید عمومی گسترده یا یک آدرس. Hodler هرگز عبارت بازیابی، کلید خصوصی یا امضا نمی‌خواهد.';

  @override
  String get landingFaq3Q => 'هزینه‌اش چقدر است؟';

  @override
  String get landingFaq3A =>
      'هیچ. Hodler رایگان و متن‌باز است. اگر خودت میزبانی کنی، فقط هزینه دستگاه را می‌پردازی.';

  @override
  String get landingFaq4Q => 'آیا رقم مالیات مشاوره مالیاتی است؟';

  @override
  String get landingFaq4A =>
      'نه. Hodler دوره‌های نگهداری را دنبال می‌کند و مبلغی را نشان می‌دهد که بر اساس دوره انتخابی می‌توانی بدون مالیات بفروشی. قوانین محلی را با مشاور واجد شرایط بررسی کن.';

  @override
  String get landingFaq5Q => 'کدام ارزها پشتیبانی می‌شوند؟';

  @override
  String get landingFaq5A =>
      'بیت‌کوین. فقط بیت‌کوین. بدون آلت‌کوین، توکن یا داشبورد «کریپتو».';

  @override
  String get landingGithubTitle => 'متن‌باز، از ابتدا تا انتها.';

  @override
  String get landingGithubBody =>
      'هر خط را بخوان قبل از اینکه رقمی را به آن بسپاری. Hodler آشکارا توسعه می‌یابد؛ ایشوها و پول‌رکوئست‌ها خوش‌آمده‌اند.';

  @override
  String get landingStarGithub => 'ستاره دادن در GitHub';

  @override
  String get landingReportIssue => 'گزارش مشکل';

  @override
  String get landingSupportTitle => 'از پروژه حمایت کنید';

  @override
  String get landingSupportBody =>
      'هودلر رایگان و متن‌باز است، بدون تبلیغ، بدون حساب کاربری و بدون دیوار پرداخت. اگر برایتان در وقت صرفه‌جویی می‌کند، یک انعام یک‌باره کار را ادامه‌دار می‌کند. هیچ بخشی از برنامه پشت آن قفل نیست.';

  @override
  String get supportCoffeeButton => 'یک قهوه مهمانم کنید';

  @override
  String get landingSupportKofi => 'Ko-fi';

  @override
  String get supportBitcoinButton => 'اهدا';

  @override
  String get supportBitcoinTooltip => 'اهدا بیت‌کوین';

  @override
  String get donateBitcoinIntro =>
      'کد QR را اسکن کنید یا کیف پول بیت‌کوین خود را باز کنید. می‌توانید به‌صورت اختیاری مبلغی را در پایین وارد کنید.';

  @override
  String get donateBitcoinSendWith => 'ارسال با بیت‌کوین';

  @override
  String get donateBitcoinOnly => 'فقط بیت‌کوین · روی زنجیره';

  @override
  String get donateBitcoinOpenInWallet => 'باز کردن در کیف پول';

  @override
  String get donateBitcoinCopyAddress => 'کپی آدرس';

  @override
  String get donateBitcoinPrefillAmount => 'پیش‌پر کردن مبلغ (اختیاری)';

  @override
  String get donateBitcoinBtcAmount => 'مبلغ BTC';

  @override
  String get donateBitcoinQrLabel => 'کد QR آدرس اهدای بیت‌کوین';

  @override
  String donateBitcoinPresetBtc(String btc) {
    return '≈ $btc BTC';
  }

  @override
  String get supportKofiButton => 'از من در Ko-fi حمایت کنید';

  @override
  String get supportPatreonButton => 'از من در Patreon حمایت کنید';

  @override
  String get supportLiberapayButton => 'از من در Liberapay حمایت کنید';

  @override
  String get supportWaysButton => 'راه‌های حمایت';

  @override
  String get landingFinalTitle => 'بیت‌کوین را روشن‌تر ببین.';

  @override
  String get landingFinalBody =>
      'Hodler را باز کن، به سرور خودت وصل کن و اعدادت را پس بگیر.';

  @override
  String get landingFinalCta => 'باز کردن Hodler';

  @override
  String get landingGetCta => 'دریافت Hodler';

  @override
  String get landingGetTitle => 'به روش خودت اجرایش کن.';

  @override
  String get landingGetBody =>
      'اپ اندروید را روی گوشی نصب کن، با یک کلیک سرور راه بینداز یا Hodler را از فروشگاه برنامه‌های سرور خانگی‌ات نصب کن. همه‌ی این راه‌ها همان کد متن‌باز را اجرا می‌کنند.';

  @override
  String get landingGetMobileTitle => 'دریافت اپ موبایل';

  @override
  String get landingGetMobileBody =>
      'اپ اندروید برای گوشی و تبلت. فایل APK را از GitHub بگیر یا بگذار Obtainium آن را نصب کند و از همان انتشارها به‌روز نگه دارد.';

  @override
  String get landingGetDeployTitle => 'استقرار با یک کلیک';

  @override
  String get landingGetDeployBody =>
      'یک پلتفرم میزبانی سرور Hodler خودت را با پایگاه داده و کلیدهای آماده راه‌اندازی می‌کند. نمونه مال توست؛ پلتفرم فقط ماشین را اداره می‌کند.';

  @override
  String get landingGetStoresTitle => 'در دسترس در';

  @override
  String get landingGetStoresBody =>
      'سرور خانگی داری؟ Hodler را از فروشگاه برنامه‌های انجمنی آن نصب کن و اعدادت را روی سخت‌افزار خودت نگه دار.';

  @override
  String get landingDesktopTitle => 'اپ دسکتاپ را دریافت کنید';

  @override
  String get landingDesktopBody =>
      'نصب‌کننده‌ها برای Windows، macOS و Linux. نسخه All-in-One سرور محلی و پایگاه داده خودش را دارد؛ Client به سروری که از قبل اجرا می‌کنید وصل می‌شود.';

  @override
  String landingDesktopLatestVersion(String version) {
    return 'آخرین نسخه $version';
  }

  @override
  String get landingDesktopLatestRelease => 'آخرین نسخه در GitHub';

  @override
  String get landingDesktopWindows => 'Windows';

  @override
  String get landingDesktopMacos => 'macOS';

  @override
  String get landingDesktopLinux => 'Linux';

  @override
  String get landingDesktopAllInOneTitle => 'All-in-One';

  @override
  String get landingDesktopRecommended => 'پیشنهادی';

  @override
  String get landingDesktopAllInOneBody =>
      'اپ دسکتاپ Hodler همراه با سرور محلی و پایگاه داده PostgreSQL خودش. پرتفوی شما روی همین رایانه می‌ماند.';

  @override
  String get landingDesktopClientTitle => 'کلاینت دسکتاپ';

  @override
  String get landingDesktopClientBody =>
      'فقط اپ دسکتاپ. آن را به سرور Hodler که از قبل اجرا می‌کنید وصل کنید.';

  @override
  String get landingDesktopArchX64 => 'x64';

  @override
  String get landingDesktopArchArm64 => 'ARM64';

  @override
  String landingDesktopDownload(String format) {
    return 'دریافت $format';
  }

  @override
  String get landingDesktopChecksums => 'چک‌سام‌های SHA256';

  @override
  String get landingDesktopAllReleases => 'همه نسخه‌ها';

  @override
  String get landingBadgeGetItOn => 'دریافت از';

  @override
  String get landingBadgeDeployOn => 'استقرار در';

  @override
  String get landingBadgeAvailableOn => 'در دسترس در';

  @override
  String get landingBadgeComingSoon => 'به‌زودی';

  @override
  String get landingBadgeVoteFor => 'به آن رأی بده';

  @override
  String get landingSiteFinalBody =>
      'اپ را نصب کن، سرور خودت را راه بینداز و اعدادت را پس بگیر.';

  @override
  String get landingFooterSource => 'منبع';

  @override
  String get landingFooterBitcoinOnly => 'فقط بیت‌کوین.';

  @override
  String get landingFooterImpressum => 'اطلاعات حقوقی';

  @override
  String get landingFooterTerms => 'شرایط استفاده';

  @override
  String get impressumTitle => 'اطلاعات حقوقی';

  @override
  String get impressumIntro => 'اطلاعات اپراتور این نمونهٔ Hodler.';

  @override
  String get impressumOperatorLabel => 'اپراتور';

  @override
  String get impressumAddressLabel => 'نشانی';

  @override
  String get impressumContactLabel => 'تماس';

  @override
  String get insights => 'بینش‌ها';

  @override
  String get insightsHeadline => 'بفهمید چه چیزی بیت‌کوین را تکان می‌دهد';

  @override
  String get insightsIntro =>
      'توضیحی ساده برای عددی که در داشبورد می‌بینید: قیمت کجاست، حال‌وهوای بازار چگونه است، ساتوشی چیست، چرا عرضه هر چهار سال کم می‌شود و این‌ها برای دارایی شما چه معنایی دارد.';

  @override
  String get insightsPromoTitle => 'آموزش و بینش‌ها';

  @override
  String get insightsPromoBody =>
      'بیت‌کوین را با راهنماهای روشن، زمینه بازار و پاسخ به پرسش‌هایتان بشناسید.';

  @override
  String get insightsPromoAction => 'مشاهده بینش‌ها';

  @override
  String get seeAll => 'مشاهده همه';

  @override
  String get insightsPriceNow => 'قیمت بیت‌کوین اکنون';

  @override
  String get insightsChange7d => '۷ روز';

  @override
  String get insightsChange30d => '۳۰ روز';

  @override
  String get insightsChange1y => '۱ سال';

  @override
  String get insightsPriceChartLabel => 'نمودار قیمت بیت‌کوین';

  @override
  String get insightsPriceHistoryUnavailable => 'تاریخچه قیمت در دسترس نیست';

  @override
  String get insightsSentimentTitle => 'ترس و طمع';

  @override
  String get insightsSentimentIntro =>
      'این‌که حال‌وهوای بازار بیت‌کوین امروز میان ترس و طمع کجاست.';

  @override
  String get insightsSentimentNote => 'منبع: alternative.me';

  @override
  String get insightsSentimentUnavailable =>
      'در حال حاضر قرائتی نیست. با به‌روزرسانی روزانهٔ بعدی برمی‌گردد.';

  @override
  String get insightsSentimentMeasured => 'به‌روزرسانی';

  @override
  String get insightsSentimentContrarian =>
      'این توصیف جمعیت است، نه قیمت. نشانهٔ معامله نیست.';

  @override
  String get insightsSentimentExtremeFear => 'ترس شدید';

  @override
  String get insightsSentimentFear => 'ترس';

  @override
  String get insightsSentimentNeutral => 'خنثی';

  @override
  String get insightsSentimentGreed => 'طمع';

  @override
  String get insightsSentimentExtremeGreed => 'طمع شدید';

  @override
  String get insightsSentimentExtremeFearMeaning =>
      'سرمایه‌گذاران ترسیده‌اند و می‌فروشند. ترس وقتی بیشتر می‌شود که قیمت‌ها در حال ریزش‌اند.';

  @override
  String get insightsSentimentFearMeaning =>
      'سرمایه‌گذاران احتیاط می‌کنند و کمتر می‌خرند. اعتماد به بازار سست است.';

  @override
  String get insightsSentimentNeutralMeaning =>
      'سرمایه‌گذاران دو دسته‌اند و احساس بازار به هیچ سویی نمی‌رود.';

  @override
  String get insightsSentimentGreedMeaning =>
      'سرمایه‌گذاران مطمئن‌اند و می‌خرند. طمع وقتی بیشتر می‌شود که قیمت‌ها در حال بالا رفتن‌اند.';

  @override
  String get insightsSentimentExtremeGreedMeaning =>
      'سرمایه‌گذاران سرخوش‌اند و پس از یک رشد طولانی هجوم می‌آورند.';

  @override
  String get insightsNewsTitle => 'اخبار بیت‌کوین';

  @override
  String get insightsNewsIntro =>
      'تیترهای فیدهای بیت‌کوینی که این نسخه دنبال می‌کند، اینجا ادغام و تازه‌سازی می‌شوند.';

  @override
  String get insightsNewsEmpty =>
      'اکنون تیتری نیست. این کارت به‌محض در دسترس بودن یک فید پر می‌شود.';

  @override
  String get insightsYourHoldings => 'دارایی شما';

  @override
  String get insightsAverageCost => 'میانگین هزینه';

  @override
  String get insightsHoldingsAtPriceTitle => 'دارایی شما در هر قیمتی';

  @override
  String get insightsHoldingsAtPriceIntro =>
      'بکشید تا ببینید بیت‌کوین شما در قیمتی دیگر چقدر ارزش دارد.';

  @override
  String insightsAtPrice(String price) {
    return 'بیت‌کوین در $price';
  }

  @override
  String insightsNetInvestedNote(String amount) {
    return 'شما $amount سرمایه‌گذاری کرده‌اید.';
  }

  @override
  String get insightsHypotheticalNote =>
      'فقط یک فرض؛ نه پیش‌بینی و نه توصیه. بیت‌کوین همان‌قدر که بالا می‌رود می‌تواند پایین بیاید.';

  @override
  String get insightsSatsTitle => 'مبدل BTC ↔ ساتوشی';

  @override
  String get insightsSatsIntro =>
      '۱ BTC = ۱۰۰٬۰۰۰٬۰۰۰ ساتوشی. ساتوشی را مانند سنت‌های بیت‌کوین در نظر بگیرید.';

  @override
  String get insightsSatsBitcoinLabel => 'بیت‌کوین';

  @override
  String get insightsSatsLabel => 'ساتوشی';

  @override
  String get insightsSatsFiatLabel => 'ارزش';

  @override
  String insightsSatsFiatLabelCurrency(String currency) {
    return 'ارزش به $currency';
  }

  @override
  String get insightsHalvingTitle => 'چرخه هاوینگ';

  @override
  String get insightsHalvingIntro =>
      'هر ۲۱۰٬۰۰۰ بلوک — حدوداً هر چهار سال — بیت‌کوینی که به ماینرها پرداخت می‌شود نصف می‌شود. عرضهٔ جدید طبق جدولی کم می‌شود که هیچ‌کس نمی‌تواند تغییرش دهد.';

  @override
  String get insightsHalvingReward => 'پاداش';

  @override
  String get insightsHalvingPriceThen => 'قیمت آن زمان';

  @override
  String get insightsHalvingPriceAfter => '۱۲ ماه بعد';

  @override
  String get insightsNextHalving => 'هاوینگ بعدی';

  @override
  String get insightsNextHalvingValue => '≈ ۲۰۲۸ · بلوک ۱٬۰۵۰٬۰۰۰';

  @override
  String get insightsConceptsTitle => 'به زبان کوتاه';

  @override
  String get insightsConceptPriceTitle => 'چرا قیمت نوسان می‌کند';

  @override
  String get insightsConceptPriceBody =>
      'بیت‌کوین سود و مدیریت ندارد. قیمت آن از عرضه (سقف ۲۱ میلیون سکه)، تقاضا (صندوق‌های ETF، صرافی‌ها، ماینرها، دارندگان)، نقدینگی (نرخ بهره و دلار) و توجه (اخبار، مقررات، احساسات) می‌آید. بیشتر جهش‌های تند از تقاضا و اهرم می‌آید، نه از جدول عرضه.';

  @override
  String get insightsConceptSatoshiTitle => 'ساتوشی چیست؟';

  @override
  String get insightsConceptSatoshiBody =>
      'کوچک‌ترین واحد بیت‌کوین: ۰٫۰۰۰۰۰۰۰۱ بیت‌کوین، به نام ساتوشی ناکاموتو. قیمت‌ها برای یک سکهٔ کامل اعلام می‌شود، اما می‌توانید کسری از آن را داشته باشید، بفرستید و جمع کنید؛ بیشتر مردم هرگز یک بیت‌کوین کامل ندارند.';

  @override
  String get insightsConceptHalvingTitle => 'هاوینگ چیست؟';

  @override
  String get insightsConceptHalvingBody =>
      'هر ۲۱۰٬۰۰۰ بلوک پاداش تولید بلوک نصف می‌شود، پس در هر چرخه بیت‌کوین جدید کندتر به گردش می‌آید. این کد است، نه سیاست: هیچ دولت یا شرکتی نمی‌تواند جدول را تغییر دهد.';

  @override
  String get insightsConceptSupplyTitle => 'چرا ۲۱ میلیون؟';

  @override
  String get insightsConceptSupplyBody =>
      'سقف در پروتکل نوشته شده و هر نود آن را اجرا می‌کند. کمبودی است که هیچ بانک مرکزی نمی‌تواند مشابهش را بسازد — اما کمیاب بودن یعنی باثبات بودن نیست، و کمتر بازاری با این تعداد کم فروشنده قیمت‌گذاری می‌شود.';

  @override
  String get insightsConceptSentimentTitle => 'امتیاز ترس و طمع چیست؟';

  @override
  String get insightsConceptSentimentBody =>
      'امتیازی از ۰ تا ۱۰۰ برای حال‌وهوای بازار بیت‌کوین. پایین یعنی ترس و فروش، بالا یعنی اعتماد و خرید. این امتیاز احساس جمعیت را می‌گوید، نه مسیر قیمت را.';

  @override
  String get insightsConceptDashboardTitle => 'داشبورد خود را چگونه بخوانید';

  @override
  String get insightsConceptDashboardBody =>
      'ارزش پرتفوی یعنی ارزش بیت‌کوین شما با قیمت امروز. سرمایهٔ خالص یعنی چیزی که پرداخت کرده‌اید، با کارمزدها. عملکرد سالانه ارزش‌ها را بین سال‌ها مقایسه می‌کند، پس خرید و فروش هم روی آن اثر دارد. مبلغ معاف از مالیات بخشی است که پس از دورهٔ نگهداری می‌توانید بدون مالیات بفروشید.';

  @override
  String get insightsDisclaimer =>
      'فقط محتوای آموزشی. هادلر مشاور سرمایه‌گذاری نیست و قیمت‌ها را پیش‌بینی نمی‌کند.';

  @override
  String get insightsAllWalletsHint =>
      'هر چیزی که به این پرتفوی متصل است. برای ویرایش یا قطع اتصال، کیف پول را بکشید.';

  @override
  String get insightsAllExchangesHint =>
      'هر چیزی که به این پرتفوی متصل است. برای قطع اتصال، صرافی را بکشید.';

  @override
  String insightsBreakEven(String price) {
    return 'نقطه سر به سر در $price';
  }

  @override
  String get insightsSatsQuick => 'چند مقدار را امتحان کنید';

  @override
  String get privacyDocTitle => 'سیاست حفظ حریم خصوصی';

  @override
  String get privacyDocLastUpdated => 'آخرین به‌روزرسانی: دسامبر ۲۰۲۶';

  @override
  String get privacyDocIntro =>
      'Hodler یک ردیاب پرتفوی بیت‌کوین متن‌باز است که می‌توانید خودتان میزبانی کنید. این سیاست توضیح می‌دهد برنامه وب و API Hodler کدام داده‌های شخصی را پردازش می‌کنند، با چه هدفی، و بر اساس مقررات عمومی حفاظت از داده اتحادیه اروپا (GDPR) چه حقوقی دارید.';

  @override
  String get privacyDocContents => 'محتوا';

  @override
  String get privacyDocScopeTitle => 'چه کسی مسئول است';

  @override
  String get privacyDocScopeBody =>
      'داده‌های شخصی را اپراتور نسخه‌ای از Hodler که استفاده می‌کنید پردازش می‌کند. او درباره اهداف و روش‌های پردازش تصمیم می‌گیرد و کنترل‌کننده به معنای ماده ۴(۷) GDPR است.\n\nصفحه عمومی پروژه و مخزن متن‌باز توسط نگه‌دارنده پروژه اداره می‌شود. اگر نسخه Hodler خودتان را اجرا می‌کنید، شما کنترل‌کننده داده‌های ذخیره‌شده در آن هستید.';

  @override
  String get privacyDocWebsiteTitle => 'هنگام بازدید از این وب‌سایت';

  @override
  String get privacyDocWebsiteBody =>
      'وب‌سروری که Hodler را ارائه می‌دهد به‌طور خودکار داده‌هایی را که مرورگر شما می‌فرستد پردازش می‌کند: نشانی IP، تاریخ و زمان درخواست، فایل یا نقطه پایانی درخواستی، ارجاع‌دهنده، مرورگر و سیستم‌عامل. API نیز فراداده درخواست‌ها را برای تشخیص سوءاستفاده ثبت می‌کند.\n\nاز این داده‌ها برای ارائه صفحه، حفظ امنیت سرویس و عیب‌یابی استفاده می‌کنیم. مبنای قانونی ماده ۶(۱)(f) GDPR است (منافع مشروع در بهره‌برداری امن و قابل اعتماد). از آن‌ها نمایه‌سازی نمی‌شود.\n\nگزارش‌های سرور پس از ۷ روز حذف می‌شوند، مگر آنکه برای بررسی یک حمله مدت بیشتری لازم باشد.';

  @override
  String get privacyDocStorageTitle => 'کوکی‌ها و ذخیره‌سازی محلی';

  @override
  String get privacyDocStorageBody =>
      'Hodler هیچ کوکی تبلیغاتی، تحلیلی یا ردیابی و هیچ سرویس تحلیلی شخص ثالثی به کار نمی‌برد.\n\nبرنامه وب فقط اطلاعات ضروری فنی را در مرورگر ذخیره می‌کند: نشانی API انتخاب‌شده، توکن نشست، و تنظیمات زبان و ظاهر. این داده‌ها برای کار برنامه لازم‌اند (ماده ۶(۱)(b) GDPR و بند ۲۵(۲) قانون TDDDG آلمان) و با خروج از حساب یا پاک‌کردن داده‌های سایت حذف می‌شوند.\n\nچون کوکی غیرضروری استفاده نمی‌شود، بنر رضایت نمایش داده نمی‌شود.';

  @override
  String get privacyDocAccountTitle => 'حساب و احراز هویت';

  @override
  String get privacyDocAccountBody =>
      'برای استفاده از نسخه Hodler حساب می‌سازید. نشانی ایمیل، هش رمز عبور و در صورت فعال‌سازی، رمز TOTP برای احراز هویت دومرحله‌ای پردازش می‌شود. نشست‌ها با توکن JWT مجاز می‌شوند.\n\nمبنای قانونی ماده ۶(۱)(b) GDPR است (ارائه خدماتی که درخواست کرده‌اید). داده‌های حساب تا حذف حساب نگه داشته می‌شود؛ گزارش‌های امنیتی تابع مدت‌های بالا هستند.\n\nرمزهای عبور فقط به‌صورت هش ذخیره می‌شوند و اپراتور نمی‌تواند آن‌ها را بخواند.';

  @override
  String get privacyDocPortfolioTitle => 'داده‌های پرتفوی و اتصال‌ها';

  @override
  String get privacyDocPortfolioBody =>
      'Hodler آنچه را اضافه یا متصل می‌کنید برای محاسبه پرتفوی ذخیره می‌کند: تراکنش‌های دستی (مبالغ، تاریخ‌ها، یادداشت‌ها)، کلیدهای API صرافی‌ها، نشانی‌های کیف پول، کلیدهای عمومی توسعه‌یافته یا توصیف‌گرهای فقط‌خواندنی، و تراکنش‌های واردشده از زنجیره.\n\nکلیدهای API صرافی‌ها فقط با دسترسی خواندن درخواست می‌شوند. اتصال کیف پول تنها از نشانی‌های عمومی، xpub و توصیف‌گرها استفاده می‌کند؛ Hodler هرگز عبارت بازیابی یا دستگاه امضا نمی‌خواهد.\n\nمبنای قانونی ماده ۶(۱)(b) GDPR است. داده‌های واردشده همراه با کیف پول یا صرافی متصل و همراه با حساب شما حذف می‌شوند.';

  @override
  String get privacyDocRecipientsTitle => 'دریافت‌کنندگان و پردازشگران';

  @override
  String get privacyDocRecipientsBody =>
      'بهره‌برداری از نسخه Hodler ممکن است این دریافت‌کنندگان را در بر بگیرد:\n\n- ارائه‌دهنده میزبانی: این نسخه را میزبانی می‌کند و داده‌ها را به‌نیابت از اپراتور طبق ماده ۲۸ GDPR پردازش می‌کند.\n- CoinGecko: قیمت‌های بازار بیت‌کوین را دریافت می‌کند. درخواست‌ها داده حساب یا پرتفوی ندارند، اما ارائه‌دهنده نشانی IP سرور یا دستگاه شما را می‌بیند.\n- API مربوط به Esplora (به‌طور پیش‌فرض mempool.space): تراکنش‌های زنجیره را جست‌وجو می‌کند. نشانی‌هایی که متصل می‌کنید به سرویس پیکربندی‌شده فرستاده می‌شود و آشکار می‌کند که این نسخه آن‌ها را رصد می‌کند.\n- صرافی‌های متصل: فقط وقتی یکی را متصل کنید. کلید API برای خواندن موجودی و معاملات استفاده می‌شود.\n\nهیچ داده‌ای فروخته نمی‌شود. تبلیغات، تحلیل و ردیابی وجود ندارد.';

  @override
  String get privacyDocTransfersTitle =>
      'انتقال به خارج از اتحادیه اروپا/منطقه اقتصادی اروپا';

  @override
  String get privacyDocTransfersBody =>
      'برخی دریافت‌کنندگان ممکن است خارج از اتحادیه اروپا/منطقه اقتصادی اروپا باشند (CoinGecko، GitHub، Buy Me a Coffee، Ko-fi و ارائه‌دهنده Esplora پیکربندی‌شده). انتقال زمانی رخ می‌دهد که نسخه با این سرویس‌ها تماس می‌گیرد یا شما پیوندی خارجی را باز می‌کنید.\n\nدر صورت لزوم، انتقال بر تصمیم کفایت مانند چارچوب حریم خصوصی داده اتحادیه اروپا–آمریکا یا بندهای قراردادی استاندارد (ماده ۴۶ GDPR) استوار است. اگر هیچ‌کدام اعمال نشود، انتقال بر ماده ۴۹(۱)(b) GDPR استوار است، زیرا برای ارائه خدماتی که درخواست کرده‌اید ضروری است.\n\nمیزبانی شخصی بخش بیشتری از این را در زیرساخت خودتان نگه می‌دارد: API و نسخه Esplora خودتان را اجرا کنید تا نشانی‌ها از سرور شما خارج نشوند.';

  @override
  String get privacyDocRetentionTitle => 'مدت نگهداری داده‌ها';

  @override
  String get privacyDocRetentionBody =>
      'اپراتور نسخه مدت‌های نگهداری را تعیین می‌کند. مگر آنکه غیر از این تنظیم شود:\n\n- داده‌های حساب، پرتفوی و اتصال‌ها: تا زمانی که شما آن‌ها یا حسابتان را حذف کنید.\n- توکن‌های نشست: تا انقضا یا خروج از حساب.\n- گزارش‌های سرور: ۷ روز.\n- نسخه‌های پشتیبان: تا ۳۰ روز.\n- قیمت‌ها و داده‌های بازار در حافظه نهان: از چند دقیقه تا چند ساعت؛ داده شخصی ندارند.\n\nداده‌های حذف‌شده ممکن است تا انقضای نسخه‌های پشتیبان در آن‌ها باقی بمانند.';

  @override
  String get privacyDocSecurityTitle => 'امنیت';

  @override
  String get privacyDocSecurityBody =>
      'Hodler داده‌ها را از طریق HTTPS منتقل می‌کند، کلیدهای API صرافی‌ها را رمزنگاری‌شده ذخیره می‌کند، رمزهای عبور را فقط به‌صورت هش نگه می‌دارد و نشست‌ها را با توکن‌های امضاشده و احراز هویت دومرحله‌ای اختیاری محافظت می‌کند. دسترسی به سرور محدود به اپراتور است.\n\nهیچ سیستمی کاملاً امن نیست. در میزبانی شخصی، امنیت داده‌ها به نحوه اجرا و به‌روزرسانی نسخه نیز بستگی دارد.';

  @override
  String get privacyDocRightsTitle => 'حقوق شما';

  @override
  String get privacyDocRightsBody =>
      'بر اساس GDPR حق دسترسی به داده‌ها (ماده ۱۵)، اصلاح (ماده ۱۶)، حذف (ماده ۱۷)، محدودکردن پردازش (ماده ۱۸) و قابلیت انتقال داده (ماده ۲۰) را دارید. می‌توانید به پردازش مبتنی بر منافع مشروع اعتراض کنید (ماده ۲۱) و رضایت خود را هر زمان با اثر برای آینده پس بگیرید (ماده ۷(۳)).\n\nبرای اعمال این حقوق با اپراتور ذکرشده در بالا تماس بگیرید. اگر معتقدید داده‌هایتان به‌طور غیرقانونی پردازش می‌شود، می‌توانید به یک مرجع نظارتی شکایت کنید (ماده ۷۷)، به‌ویژه در کشور عضوی که اقامتگاه معمول، محل کار یا محل تخلف ادعایی در آن است.';

  @override
  String get privacyDocObjectTitle => 'حق اعتراض';

  @override
  String get privacyDocObjectBody =>
      'هرگاه پردازش بر ماده ۶(۱)(f) GDPR استوار باشد، حق دارید هر زمان به دلایل مربوط به وضعیت خاص خود اعتراض کنید. اپراتور باید پردازش را متوقف کند، مگر آنکه دلایل مشروع قاطعانه‌ای را اثبات کند که بر منافع شما برتری دارد، یا پردازش برای طرح، اعمال یا دفاع از دعاوی حقوقی باشد. اعتراض به پردازش ضروری برای اداره سرویس ممکن است به این معنا باشد که دیگر نمی‌توان خدمت را ارائه کرد.';

  @override
  String get privacyDocAutomatedTitle => 'بدون تصمیم‌گیری خودکار';

  @override
  String get privacyDocAutomatedBody =>
      'Hodler از تصمیم‌گیری خودکار، از جمله نمایه‌سازی، که اثر حقوقی داشته باشد یا به‌طور مشابه به‌شکل معناداری بر شما اثر بگذارد استفاده نمی‌کند (ماده ۲۲ GDPR). احساسات بازار و ارقام پرتفوی محاسباتی اطلاعاتی هستند؛ درباره شما تصمیمی نمی‌گیرند.';

  @override
  String get privacyDocProvisionTitle => 'ارائه داده‌ها و کودکان';

  @override
  String get privacyDocProvisionBody =>
      'شما داده‌ها را داوطلبانه ارائه می‌کنید. داده‌های حساب و اتصال برای پیگیری پرتفوی لازم‌اند؛ بدون آن‌ها برنامه کار نمی‌کند. هیچ الزام قانونی یا قراردادی برای ارائه آن‌ها وجود ندارد.\n\nHodler برای کودکان طراحی نشده است. اپراتور آگاهانه داده‌های کودکان زیر سن رضایت تعیین‌شده در GDPR (۱۶ سال در آلمان، کمتر در صورت تعیین کشورهای عضو) را پردازش نمی‌کند.';

  @override
  String get privacyDocChangesTitle => 'تغییرات این سیاست';

  @override
  String get privacyDocChangesBody =>
      'این سیاست هنگام تغییر پردازش یا در صورت الزام قانون به‌روزرسانی می‌شود. تاریخ بالای صفحه نسخه فعلی را نشان می‌دهد. تغییرات مهم در این صفحه اعلام می‌شوند؛ اگر حساب دارید، اپراتور باید در برنامه نیز اطلاع دهد.';

  @override
  String get privacyDocContactTitle => 'تماس';

  @override
  String get privacyDocContactBody =>
      'پرسش‌های مربوط به این سیاست و درخواست‌های مربوط به داده‌های شما باید به اپراتور ذکرشده در بالا ارسال شود. پرسش‌های فنی درباره پروژه متن‌باز را می‌توان در مخزن GitHub مطرح کرد.';

  @override
  String get privacyDocBackToTop => 'بازگشت به بالا';

  @override
  String get termsDocTitle => 'شرایط استفاده و سلب مسئولیت';

  @override
  String get termsDocLastUpdated => 'آخرین به‌روزرسانی: دسامبر ۲۰۲۶';

  @override
  String get termsDocIntro =>
      'این شرایط استفاده از این نسخه از Hodler را تنظیم می‌کند. توضیح می‌دهد که این سرویس چیست، چه چیزی را تضمین نمی‌کند و در هنگام استفاده چه قواعدی اعمال می‌شود.';

  @override
  String get termsDocContents => 'محتوا';

  @override
  String get termsDocScopeTitle => 'دامنه کاربرد و ارائه‌دهنده';

  @override
  String get termsDocScopeBody =>
      'این سرویس توسط Assem Hussein (که از این پس «ما» نامیده می‌شود) به‌عنوان یک پروژه کاملاً متن‌باز اداره می‌شود. استفاده از برنامه وب ارائه‌شده در نشانی این نسخه (که از این پس «سرویس» نامیده می‌شود) صرفاً تابع این شرایط استفاده است.\n\nاین سرویس یک ردیاب نمونه‌کار بیت‌کوین است که به کاربران امکان می‌دهد دارایی‌های رمزارزی خود را ثبت کنند و روند ارزش آن را دنبال کنند.';

  @override
  String get termsDocFreeTitle => 'ارائه رایگان و کمک‌ها';

  @override
  String get termsDocFreeBody =>
      'استفاده از سرویس رایگان است. هیچ الزامی به پرداخت وجود ندارد. کمک‌های داوطلبانه صرفاً برای پوشش هزینه‌های عملیاتی (سرور، نگهداری) است و هیچ حقی نسبت به امکانات مشخص، پشتیبانی یا سطح دسترس‌پذیری معین ایجاد نمی‌کند.';

  @override
  String get termsDocAdviceTitle =>
      'عدم ارائه مشاوره سرمایه‌گذاری، مالی یا مالیاتی';

  @override
  String get termsDocAdviceBody =>
      'این سرویس به‌صراحت مشاوره سرمایه‌گذاری، مشاوره مالی، مشاوره مالیاتی یا هر نوع مشاوره حرفه‌ای دیگر نیست. تمام اطلاعات، داده‌های قیمت و محاسبات نمایش‌داده‌شده در سرویس فقط برای اطلاع‌رسانی عمومی و سرگرمی است. آن‌ها مبنای مناسبی برای تصمیم‌های مالی نیستند.\n\nما هیچ مسئولیتی در قبال زیان‌های مالی، سود ازدست‌رفته یا سایر ضررهای ناشی از استفاده از داده‌های نمایش‌داده‌شده یا تصمیم‌های مبتنی بر آن‌ها نمی‌پذیریم. هیچ تضمینی برای صحت، کامل بودن یا به‌روز بودن داده‌های قیمت نمایش‌داده‌شده داده نمی‌شود. برای پرسش‌های مالی و مالیاتی با یک مشاور حرفه‌ای واجد صلاحیت مشورت کنید.';

  @override
  String get termsDocAsIsTitle => 'ارائه «همان‌گونه که هست»';

  @override
  String get termsDocAsIsBody =>
      'سرویس «همان‌گونه که هست» و «بر اساس موجود بودن» ارائه می‌شود. ما هیچ ضمانت صریح یا ضمنی درباره دسترس‌پذیری، عاری بودن از خطا، امنیت یا مناسب بودن سرویس برای هدفی خاص نمی‌دهیم.\n\nما حق تغییر، محدود کردن، تعلیق یا توقف دائمی سرویس را در هر زمان و بدون اطلاع قبلی برای خود محفوظ می‌داریم. هیچ حقی نسبت به مدت دسترس‌پذیری معین وجود ندارد.';

  @override
  String get termsDocLiabilityTitle => 'محدودیت مسئولیت';

  @override
  String get termsDocLiabilityBody =>
      'ما در قبال عمد و سهل‌انگاری شدید و همچنین آسیب به جان، بدن یا سلامت به‌طور نامحدود مسئول هستیم.\n\nبرای خسارات ناشی از سهل‌انگاری سبک، تنها در صورت نقض یک تعهد قراردادی اساسی مسئول هستیم (تعهدی که انجام آن اجرای صحیح قرارداد را ممکن می‌کند و کاربر معمولاً می‌تواند بر رعایت آن تکیه کند). در چنین حالتی، مسئولیت به خسارت قابل پیش‌بینی و معمول برای قرارداد محدود می‌شود.\n\nاز آنجا که سرویس به‌صورت رایگان ارائه می‌شود، مسئولیت در قبال سهل‌انگاری سبک — تا حدی که قانون اجازه دهد — به مبلغ کمک‌هایی که در دوازده ماه گذشته به ما کرده‌اید محدود است. برای کاربرانی که هیچ کمکی نکرده‌اند، این مسئولیت تا حدی که قانون اجازه دهد منتفی است.\n\nما به‌ویژه مسئول موارد زیر نیستیم:\n\n- از دست رفتن داده به دلیل خرابی‌های فنی، فورس ماژور یا استفاده نادرست؛\n- قطع یا اختلال در خدمات شخص ثالث (مثلاً رابط‌های API برای داده‌های قیمت)؛\n- خساراتی که از اتکا به صحت داده‌های نمایش‌داده‌شده ناشی می‌شود.\n\nاین محدودیت مسئولیت به نفع نمایندگان اجرایی ما نیز اعمال می‌شود.';

  @override
  String get termsDocUseTitle => 'تعهدات کاربر و استفاده مجاز';

  @override
  String get termsDocUseBody =>
      'شما متعهد می‌شوید از سرویس سوءاستفاده نکنید. به‌ویژه موارد زیر ممنوع است:\n\n- انجام اسکن خودکار، تست نفوذ یا حمله به زیرساخت؛\n- دور زدن یا غیرفعال کردن سازوکارهای امنیتی؛\n- استفاده از سرویس به‌گونه‌ای که دسترس‌پذیری آن را برای سایر کاربران کاهش دهد (مثلاً بار بیش‌ازحد از طریق اسکریپت‌ها)؛\n- بارگذاری یا انتقال محتوایی که غیرقانونی، مضر باشد یا حقوق شخص ثالث را نقض کند.\n\nدر صورت تخلف، ما حق مسدود کردن دسترسی به سرویس را بدون اطلاع قبلی برای خود محفوظ می‌داریم.';

  @override
  String get termsDocLicenseTitle => 'مجوز متن‌باز و سلب مسئولیت مجوز';

  @override
  String get termsDocLicenseBody =>
      'کد منبع این سرویس تحت مجوز GNU Affero General Public License v3.0 (AGPL-3.0) است. AGPL-3.0 سلب مسئولیت و محدودیت مسئولیت خاص خود را دارد (بخش‌های ۱۵ و ۱۶ مجوز) که مستقل از این شرایط استفاده و در تکمیل آن اعمال می‌شود. نسخه از نظر حقوقی الزام‌آور، متن اصلی انگلیسی AGPL-3.0 است.\n\nتا حدی که اشخاص ثالث کد منبع را بازاستفاده کنند، شرایط AGPL-3.0 اعمال می‌شود. این شرایط استفاده صرفاً بر استفاده از برنامه وبی که ما اداره می‌کنیم (سرویس) حاکم است، نه بر حقوق خود نرم‌افزار.';

  @override
  String get termsDocPrivacyTitle => 'حفاظت از داده';

  @override
  String get termsDocPrivacyBody =>
      'پردازش داده‌های شخصی (مثلاً نشانی ایمیل هنگام ثبت‌نام، نشانی IP) مطابق سیاست حفظ حریم خصوصی ما انجام می‌شود که به‌عنوان سندی جداگانه در وب‌سایت در دسترس است. اطلاعات مربوط به حقوق شما تحت GDPR نیز در همان‌جا آمده است.';

  @override
  String get termsDocChangesTitle => 'تغییرات این شرایط استفاده';

  @override
  String get termsDocChangesBody =>
      'ما حق تغییر این شرایط استفاده را با اثر برای آینده، تا حدی که به دلایل قانونی یا فنی ضروری باشد، برای خود محفوظ می‌داریم. کاربران ثبت‌نام‌شده از تغییرات اساسی از طریق ایمیل یا اطلاعیه در وب‌سایت مطلع می‌شوند. ادامه استفاده از سرویس پس از لازم‌الاجرا شدن تغییرات به‌معنای پذیرش آن است.';

  @override
  String get termsDocLawTitle => 'قانون حاکم و شرط تفکیک‌پذیری';

  @override
  String get termsDocLawBody =>
      'قانون آلمان اعمال می‌شود، با استثنای کنوانسیون سازمان ملل متحد درباره قراردادهای بیع بین‌المللی کالا (CISG).\n\nاگر برخی مقررات این شرایط استفاده نامعتبر باشند یا شوند، اعتبار سایر مقررات تحت‌تأثیر قرار نمی‌گیرد. مقررات قانونی جایگزین مقرره نامعتبر می‌شود.';

  @override
  String get termsDocContactTitle => 'تماس';

  @override
  String get termsDocContactBody =>
      'پرسش‌های مربوط به این شرایط استفاده و درخواست‌های حقوقی را به اپراتور نام‌برده در بالا ارسال کنید. پرسش‌های فنی درباره پروژه متن‌باز را می‌توان در مخزن GitHub مطرح کرد.';

  @override
  String get termsDocOpenLicense => 'خواندن AGPL-3.0';

  @override
  String get termsDocOpenPrivacy => 'باز کردن سیاست حفظ حریم خصوصی';

  @override
  String get termsDocBackToTop => 'بازگشت به بالا';

  @override
  String get landingFooterPrivacy => 'حریم خصوصی';

  @override
  String get landingPrivacyPolicyLink => 'خواندن سیاست حفظ حریم خصوصی';

  @override
  String get insightsWhitepaperEyebrow => 'مبانی بیت‌کوین';

  @override
  String get insightsWhitepaperTitle => 'وایت‌پیپر بیت‌کوین';

  @override
  String get insightsWhitepaperSubtitle =>
      'ساتوشی ناکاموتو · ۲۰۰۸ · بیت‌کوین: یک سیستم پول نقد الکترونیکی همتا به همتا';

  @override
  String get insightsLevelNonTechnical => 'بدون اصطلاح فنی';

  @override
  String get insightsLevelTechnical => 'فنی';

  @override
  String get insightsSectionExpand => 'نمایش بخش';

  @override
  String get insightsSectionCollapse => 'پنهان کردن بخش';

  @override
  String get insightsWhitepaperSimpleEyebrow => 'ایده بزرگ · بسیار ساده';

  @override
  String get insightsWhitepaperTechnicalEyebrow => 'چکیده · خلاصه فنی';

  @override
  String get insightsWhitepaperSimpleSummary =>
      'تصور کن دفترچه‌ای مشترک برای پول که افراد زیادی نسخه‌ای از آن را نگه می‌دارند. می‌توانی پول دیجیتال را مستقیم برای کسی بفرستی، بدون اینکه بانکی دفترچه را برایت نگه دارد. ایده بزرگ بیت‌کوین راهی است تا این افراد بر سر اینکه کدام پرداخت‌ها رخ داده‌اند توافق کنند، تا همان پول دو بار خرج نشود.';

  @override
  String get insightsWhitepaperTechnicalSummary =>
      'وایت‌پیپر یک سیستم پول نقد الکترونیکی همتا به همتا پیشنهاد می‌کند که بدون واسطه مالی مورد اعتماد از خرج دوباره جلوگیری می‌کند. امضاهای دیجیتال انتقال‌ها را مجاز می‌کنند؛ یک سرور زمان‌سنج توزیع‌شده تراکنش‌ها را در زنجیره اثبات کار متصل با هش مرتب می‌کند. گره‌ها بر زنجیره معتبری همگرا می‌شوند که بیشترین کار تجمعی را نشان می‌دهد، با فرض اینکه اکثریت صادق توان هش را در اختیار دارند.';

  @override
  String get insightsWhitepaperSimpleStep1 => 'یک پرداخت را امضا می‌کنی';

  @override
  String get insightsWhitepaperSimpleStep2 => 'شبکه آن را بررسی می‌کند';

  @override
  String get insightsWhitepaperSimpleStep3 =>
      'ماینرها پرداخت‌ها را دسته می‌کنند';

  @override
  String get insightsWhitepaperSimpleStep4 => 'یک بلوک به تاریخ می‌پیوندد';

  @override
  String get insightsWhitepaperTechnicalStep1 => 'ورودی‌های تراکنش را امضا کن';

  @override
  String get insightsWhitepaperTechnicalStep2 => 'پخش و اعتبارسنجی';

  @override
  String get insightsWhitepaperTechnicalStep3 => 'اثبات کار را بساز';

  @override
  String get insightsWhitepaperTechnicalStep4 => 'زنجیره معتبر را گسترش بده';

  @override
  String get insightsWhitepaperSimpleKeyReference => '§2 · تراکنش‌ها';

  @override
  String get insightsWhitepaperSimpleKeyTitle =>
      'کلید تو یک پرداخت را تأیید می‌کند';

  @override
  String get insightsWhitepaperSimpleKeyText =>
      'کیف پول تو با یک کلید مخفی پرداخت را تأیید می‌کند، مانند امضایی ویژه که فقط تو می‌توانی بسازی. همه می‌توانند امضا را بدون دانستن راز تو بررسی کنند. این امضا اجازه خرج کردن را ثابت می‌کند، نه هویت واقعی تو را.';

  @override
  String get insightsWhitepaperSimpleNotebookReference => '§3–5 · زمان و توافق';

  @override
  String get insightsWhitepaperSimpleNotebookTitle =>
      'همه همان دفترچه را بررسی می‌کنند';

  @override
  String get insightsWhitepaperSimpleNotebookText =>
      'پرداخت‌ها در صفحه‌هایی به نام بلوک دسته می‌شوند. هر صفحه به صفحه پیش از خود اشاره می‌کند. کسانی که بیت‌کوین را اجرا می‌کنند خودشان قوانین را بررسی می‌کنند. اگر دو نسخه ظاهر شود، از تاریخ معتبری پیروی می‌کنند که بیشترین کار استخراج کل را دارد — نه صرفاً بیشترین صفحه.';

  @override
  String get insightsWhitepaperSimpleWorkReference => '§4 و §6 · کار و پاداش';

  @override
  String get insightsWhitepaperSimpleWorkTitle =>
      'افزودن صفحه کار واقعی می‌خواهد';

  @override
  String get insightsWhitepaperSimpleWorkText =>
      'ماینرها برای حل یک معماي دشوار عددی حدس‌های زیادی می‌زنند. برنده می‌تواند یک بلوک اضافه کند و بیت‌کوین تازه به‌همراه کارمزدها را بگیرد. بازنویسی صفحه‌های قدیمی یعنی دوباره انجام دادن آن کار و رسیدن به دیگران، که تقلب را دشوار می‌کند.';

  @override
  String get insightsWhitepaperSimpleChangeReference =>
      '§7–9 · ذخیره‌سازی و پرداخت';

  @override
  String get insightsWhitepaperSimpleChangeTitle =>
      'پرداخت‌ها می‌توانند باقی‌مانده داشته باشند';

  @override
  String get insightsWhitepaperSimpleChangeText =>
      'مانند پرداخت با اسکناس بزرگ‌تر و گرفتن باقی‌مانده، یک پرداخت بیت‌کوین می‌تواند مبالغ قبلی را خرج کند، به کسی پرداخت کند و باقی را به تو برگرداند. مقاله همچنین راه‌هایی برای صرفه‌جویی در ذخیره‌سازی و نحوه بررسی پرداخت با داده کمتر توسط کیف پول سبک را توضیح می‌دهد، هرچند با تضمین‌هایی ضعیف‌تر از بررسی کامل.';

  @override
  String get insightsWhitepaperSimplePrivacyReference => '§10 · حریم خصوصی';

  @override
  String get insightsWhitepaperSimplePrivacyTitle =>
      'پرداخت‌های عمومی، نه دفتر خاطرات خصوصی';

  @override
  String get insightsWhitepaperSimplePrivacyText =>
      'تاریخ پرداخت‌ها عمومی است، اما به‌جای نام از کلید استفاده می‌کند. این بیت‌کوین را ناشناس نمی‌کند: پرداخت‌ها می‌توانند به هم و گاهی به یک شخص مرتبط شوند. مقاله پیشنهاد می‌کند از کلیدهای تازه استفاده شود تا پیوند دادن پرداخت‌ها سخت‌تر شود.';

  @override
  String get insightsWhitepaperSimpleSecurityReference => '§11–12 · امنیت';

  @override
  String get insightsWhitepaperSimpleSecurityTitle =>
      'بلوک‌های بیشتر یعنی اطمینان بیشتر';

  @override
  String get insightsWhitepaperSimpleSecurityText =>
      'هرچه بلوک‌های بیشتری پس از یک پرداخت اضافه شود، برگرداندن آن سخت‌تر می‌شود. این وعده نیست که تقلب ناممکن است. استدلال امنیتی مقاله فرض می‌کند ماینرهای صادق توان محاسباتی بیشتری از مهاجم دارند. موضوع پرداخت امن است، نه پیش‌بینی قیمت بیت‌کوین.';

  @override
  String get insightsWhitepaperTechnicalKeyReference => '§2 · تراکنش‌ها';

  @override
  String get insightsWhitepaperTechnicalKeyTitle => 'امضاهای دیجیتال و مالکیت';

  @override
  String get insightsWhitepaperTechnicalKeyText =>
      'مقاله یک سکه را زنجیره‌ای از امضاهای دیجیتال مدل می‌کند. هر مالک هش تراکنش قبلی و کلید عمومی مالک بعدی را امضا می‌کند. امضاها مجوز را ثابت می‌کنند، اما به‌تنهایی نمی‌توانند ثابت کنند ورودی قبلاً خرج نشده است؛ ترتیب تراکنش‌ها به اجماع شبکه نیاز دارد.';

  @override
  String get insightsWhitepaperTechnicalNotebookReference =>
      '§3–5 · زمان و توافق';

  @override
  String get insightsWhitepaperTechnicalNotebookTitle =>
      'زمان‌سنجی و انتخاب زنجیره';

  @override
  String get insightsWhitepaperTechnicalNotebookText =>
      'بلوک‌های متصل با هش تاریخ تراکنش‌ها را ثبت می‌کنند. گره‌ها تراکنش‌ها و اثبات کار را اعتبارسنجی می‌کنند و سپس زنجیره معتبر با بیشترین کار تجمعی را گسترش می‌دهند. اصطلاح «طولانی‌ترین زنجیره» در مقاله به کار تجمعی اشاره دارد، نه ترجیح بی‌قیدوشرط تعداد بلوک. شاخه‌های رقیب ممکن است تا حل شدن با کار بیشتر موقتاً هم‌زیستی کنند.';

  @override
  String get insightsWhitepaperTechnicalWorkReference =>
      '§4 و §6 · کار و پاداش';

  @override
  String get insightsWhitepaperTechnicalWorkTitle =>
      'اثبات کار و انگیزه‌های اقتصادی';

  @override
  String get insightsWhitepaperTechnicalWorkText =>
      'ماینرها به دنبال nonceای می‌گردند که هش بلوکش هدف دشواری را برآورده کند. تغییر یک بلوک تاریخی نیازمند محاسبه دوباره اثبات کار آن و بلوک‌های بعدی و سپس پیشی گرفتن از زنجیره صادق است. سکه‌های تازه صادرشده و کارمزد تراکنش‌ها انگیزه مشارکت می‌دهند؛ مقاله گذار به پاداش‌های مبتنی بر کارمزد را پیش‌بینی می‌کند.';

  @override
  String get insightsWhitepaperTechnicalChangeReference =>
      '§7–9 · ذخیره‌سازی و پرداخت';

  @override
  String get insightsWhitepaperTechnicalChangeTitle =>
      'اثبات‌های مرکل و ساختار تراکنش';

  @override
  String get insightsWhitepaperTechnicalChangeText =>
      'درخت‌های مرکل اثبات حضور تراکنش و هرس داده‌های قدیمی را ممکن می‌کنند. تأیید ساده پرداخت از سرآیند بلوک و شاخه‌های مرکل به‌جای اعتبارسنجی کامل استفاده می‌کند و در برابر مهاجم تضمین ضعیف‌تری می‌دهد. چند ورودی و خروجی امکان تجمیع ارزش و باقی‌مانده را می‌دهند؛ ورودی‌ها خروجی‌های خرج‌نشده قبلی را مصرف می‌کنند.';

  @override
  String get insightsWhitepaperTechnicalPrivacyReference => '§10 · حریم خصوصی';

  @override
  String get insightsWhitepaperTechnicalPrivacyTitle =>
      'شبه‌ناشناسی و قابلیت پیوند';

  @override
  String get insightsWhitepaperTechnicalPrivacyText =>
      'حریم خصوصی به جدا کردن کلیدهای عمومی از هویت‌های واقعی تکیه دارد، نه پنهان کردن گراف تراکنش‌ها. جفت‌کلیدهای تازه پیوند مستقیم را کم می‌کنند، اما تراکنش‌های چندورودی و روابط قابل مشاهده دیگر می‌توانند مالکیت مشترک را آشکار کنند. مدل پیشنهادی ناشناسی را تضمین نمی‌کند.';

  @override
  String get insightsWhitepaperTechnicalSecurityReference => '§11–12 · امنیت';

  @override
  String get insightsWhitepaperTechnicalSecurityTitle =>
      'تسویه احتمالاتی و فرض‌ها';

  @override
  String get insightsWhitepaperTechnicalSecurityText =>
      'تحلیل مهاجم مسابقه‌ای بین زنجیره‌های اثبات کار صادق و خصمانه را مدل می‌کند. وقتی سهم توان هش مهاجم کمتر از سهم صادق باشد، احتمال رسیدن با عمق تأییدها تحت فرض‌های مقاله کاهش می‌یابد. تأییدها نهایی‌بودن احتمالاتی می‌دهند، نه مطلق؛ تحلیل ارزش بازار یا بازده سرمایه‌گذاری را ثابت نمی‌کند.';

  @override
  String get insightsWhitepaperSimpleTakeaway =>
      'بیت‌کوین حسابدار مورد اعتماد واحد را با تاریخ عمومی، قوانین مستقلاً بررسی‌شده و کار استخراجی جایگزین می‌کند که بازنویسی آن تاریخ را دشوار می‌سازد.';

  @override
  String get insightsWhitepaperTechnicalTakeaway =>
      'سهم اصلی ترکیب مجوز مبتنی بر امضا، زمان‌سنجی اثبات کار، اعتبارسنجی مستقل و انگیزه‌ها برای رسیدن به اجماع احتمالاتی بدون واسطه مرکزی است.';

  @override
  String get insightsWhitepaperKeyTakeaway => 'نکته کلیدی:';

  @override
  String get insightsWhitepaperReadOriginal => 'متن اصلی را بخوان';

  @override
  String get insightsWhitepaperDiagramSimple1 =>
      'فقط کلید مخفی تو می‌تواند پرداختت را تأیید کند.';

  @override
  String get insightsWhitepaperDiagramSimple2 =>
      'هر صفحه تازه به صفحه پیش از خود پیوند دارد.';

  @override
  String get insightsWhitepaperDiagramSimple3 =>
      'ماینرها برای کسب بلوک بعدی حدس‌های زیادی می‌زنند.';

  @override
  String get insightsWhitepaperDiagramSimple4 =>
      'به کسی پرداخت کن و باقی‌مانده را به کیف پولت برگردان.';

  @override
  String get insightsWhitepaperDiagramSimple5 =>
      'نام‌ها پنهان‌اند، اما پرداخت‌ها باز هم قابل پیوند هستند.';

  @override
  String get insightsWhitepaperDiagramSimple6 =>
      'بلوک‌های بیشتر پس از یک پرداخت اطمینان را افزایش می‌دهند.';

  @override
  String get insightsWhitepaperDiagramTechnical1 =>
      'کلید خصوصی امضا می‌کند؛ کلید عمومی تأیید می‌کند.';

  @override
  String get insightsWhitepaperDiagramTechnical2 =>
      'هر بلوک به هش بلوک پیشین متعهد می‌شود.';

  @override
  String get insightsWhitepaperDiagramTechnical3 =>
      'تلاش‌های زیاد nonce؛ فقط هش معتبر هدف را برآورده می‌کند.';

  @override
  String get insightsWhitepaperDiagramTechnical4 =>
      'ورودی‌ها یک خروجی پرداخت و یک خروجی باقی‌مانده را تأمین می‌کنند.';

  @override
  String get insightsWhitepaperDiagramTechnical5 =>
      'کلیدهای عمومی دیده می‌شوند؛ پیوندهای هویتی باز هم می‌توانند پدیدار شوند.';

  @override
  String get insightsWhitepaperDiagramTechnical6 =>
      'اثبات کار بعدی بازنویسی تاریخ را دشوارتر می‌کند.';

  @override
  String get insightsLightningEyebrow => 'فراتر از زنجیره پایه';

  @override
  String get insightsLightningTitle => 'شبکه لایتنینگ';

  @override
  String get insightsLightningSubtitle =>
      'همان بیت‌کوین. راهی متفاوت برای پرداخت.';

  @override
  String get insightsLightningSimpleSummary =>
      'لایتنینگ به تو اجازه می‌دهد بیت‌کوین واقعی را از طریق کانال‌های پرداخت بفرستی، به‌جای ثبت هر پرداخت روی زنجیره اصلی بیت‌کوین. مثل یک حساب مشترک است: بیت‌کوین کنار می‌گذاری، هنگام پرداخت به‌روز می‌کنی که چه کسی چه مقدار دارد و هنگام بستن کانال، موجودی نهایی را روی زنجیره تسویه می‌کنی. این یک سکه جدید نیست.';

  @override
  String get insightsLightningTechnicalSummary =>
      'لایتنینگ یک پروتکل لایه دوم بیت‌کوین است که از کانال‌های پرداخت دوسویه ساخته شده. یک خروجی تأمین مالی روی زنجیره پشتوانه به‌روزرسانی‌های تعهدی خارج از زنجیره است. پرداخت‌های چندگامی معمولاً از قراردادهای قفل زمانی هش (HTLC) و مسیریابی پیازی استفاده می‌کنند تا ارسال را به راز پرداخت گیرنده مشروط کنند، بدون انتشار هر انتقال روی زنجیره پایه.';

  @override
  String get insightsLightningSimpleStage1Title => 'یک حساب مشترک باز کن';

  @override
  String get insightsLightningSimpleStage1Text =>
      'یک کانال بیت‌کوین را در یک تراکنش روی زنجیره قفل می‌کند. با کیف پول لایتنینگ خودحضانتی، کلیدها در اختیار تو هستند؛ برخی کیف پول‌ها کانال‌ها را برایت مدیریت می‌کنند.';

  @override
  String get insightsLightningSimpleStage2Title => 'سَت‌ها را در شبکه بفرست';

  @override
  String get insightsLightningSimpleStage2Text =>
      'پرداخت‌ها موجودی کانال‌ها را به‌روز می‌کنند. برای هر شخص به کانال مستقیم نیاز نداری: پرداخت می‌تواند از کانال‌های متصل عبور کند، با کارمزد مسیریابی اندک.';

  @override
  String get insightsLightningSimpleStage3Title => 'روی بیت‌کوین تسویه کن';

  @override
  String get insightsLightningSimpleStage3Text =>
      'بستن کانال موجودی‌های نهایی را به زنجیره برمی‌گرداند. بین باز و بسته شدن می‌توانند پرداخت‌های زیادی رخ دهند، بدون یک تراکنش جداگانه روی زنجیره برای هر بار.';

  @override
  String get insightsLightningTechnicalStage1Title =>
      'یک کانال را تأمین مالی کن';

  @override
  String get insightsLightningTechnicalStage1Text =>
      'یک تراکنش تأمین مالی معمولاً یک خروجی چندامضایی ۲ از ۲ می‌سازد. تراکنش‌های تعهدی موجودی طرفین را نشان می‌دهند؛ سازوکارهای ابطال مانع انتشار وضعیت‌های منسوخ می‌شوند.';

  @override
  String get insightsLightningTechnicalStage2Title =>
      'به‌روزرسانی و مسیریابی خارج زنجیره';

  @override
  String get insightsLightningTechnicalStage2Text =>
      'طرفین به‌روزرسانی‌های وضعیت امضاشده را مبادله می‌کنند. HTLCهای چندگامی انتقال‌های مشروط را بین کانال‌ها پیوند می‌دهند؛ preimage گیرنده تسویه در طول مسیر را ممکن می‌کند. کارمزد مسیریابی و نقدینگی جهت‌دار مسیرها را محدود می‌کنند.';

  @override
  String get insightsLightningTechnicalStage3Title => 'بستن و اجرا روی زنجیره';

  @override
  String get insightsLightningTechnicalStage3Text =>
      'بستن همکارانه موجودی‌های توافق‌شده را تسویه می‌کند. بستن یک‌طرفه یک تراکنش تعهدی منتشر می‌کند و ممکن است قفل‌های زمانی و تراکنش‌های اضافی داشته باشد، با کارمزد روی زنجیره و تأخیر در خرج کردن.';

  @override
  String get insightsLightningSimpleRouting =>
      'آلیس می‌تواند از طریق یک رله متصل به فروشگاهی پرداخت کند. رله پرداخت را هدایت می‌کند — پول فروشگاه را به‌عنوان مال خود دریافت نمی‌کند.';

  @override
  String get insightsLightningTechnicalRouting =>
      'یک پرداخت چندگامی موجودی‌های محلی هر کانال را جابه‌جا می‌کند. شرایط HTLC تسویه را هماهنگ می‌کند؛ مسیریابی پیازی دید هر گره ارسال‌کننده را محدود می‌کند، اما ناشناسی را تضمین نمی‌کند.';

  @override
  String get insightsLightningTradeoffTitle => 'مصالحه و هزینه‌ها';

  @override
  String get insightsLightningSimpleTradeoff =>
      'سریع بودن یعنی تضمین‌شده نبودن: یک مسیر به موجودی قابل خرج کافی در جهت درست نیاز دارد. پرداخت‌ها می‌توانند شکست بخورند و کارمزدها متغیرند. کانال‌های خودحضانتی به پایش (یا watchtower) نیاز دارند؛ بستن اجباری می‌تواند دسترسی به وجوه را به تأخیر بیندازد. کیف پول حضانتی اعتماد به ارائه‌دهنده را اضافه می‌کند.';

  @override
  String get insightsLightningTechnicalTradeoff =>
      'موفقیت به نقدینگی جهت‌دار کانال، همتایان قابل دسترس و محدودیت‌های مسیر بستگی دارد. دریافت به نقدینگی ورودی نیاز دارد. کاربران غیرحضانتی باید تعهدهای ابطال‌شده را پایش کنند یا پایش را به watchtower بسپارند. موجودی حضانتی ادعایی نسبت به ارائه‌دهنده است، نه وجوه کانال تحت کنترل مستقل.';

  @override
  String get insightsLightningResources => 'منابع لایتنینگ';

  @override
  String get insightsLightningSpeedTitle => 'سرعت';

  @override
  String get insightsLightningSpeedText =>
      'پرداخت‌های لایتنینگ اغلب در چند ثانیه کامل می‌شوند؛ تأیید روی زنجیره به قرار گرفتن در بلوک بستگی دارد.';

  @override
  String get insightsLightningFeesTitle => 'کارمزدها';

  @override
  String get insightsLightningFeesText =>
      'کارمزد مسیریابی معمولاً اندک است، اما همیشه صفر نیست. باز و بستن کانال‌ها کارمزد روی زنجیره دارد.';

  @override
  String get insightsLightningBestSuitedTitle => 'مناسب‌ترین برای';

  @override
  String get insightsLightningBestSuitedText =>
      'پرداخت‌های مکرر و کوچک‌تر. انتقال‌های بزرگ ممکن است با نقدینگی مسیر موجود محدود شوند.';

  @override
  String get insightsLightningAlice => 'آلیس';

  @override
  String get insightsLightningRelay => 'رله';

  @override
  String get insightsLightningShop => 'فروشگاه';

  @override
  String get insightsLightningSimpleAliceDetail => 'کیف پول تو';

  @override
  String get insightsLightningSimpleRelayDetail => 'کیف پول متصل';

  @override
  String get insightsLightningSimpleShopDetail => 'سَت‌هایت را می‌گیرد';

  @override
  String get insightsLightningTechnicalAliceDetail => 'فرستنده';

  @override
  String get insightsLightningTechnicalRelayDetail => 'گره ارسال‌کننده';

  @override
  String get insightsLightningTechnicalShopDetail => 'گیرنده';

  @override
  String get insightsLightningSimpleChannel1 => 'کانال ۱';

  @override
  String get insightsLightningSimpleChannel2 => 'کانال ۲';

  @override
  String get insightsLightningTechnicalChannel1 => 'HTLC · گام ۱';

  @override
  String get insightsLightningTechnicalChannel2 => 'HTLC · گام ۲';

  @override
  String get insightsLightningSimpleDiagramNote =>
      'به کانال مستقیم آلیس به فروشگاه نیازی نیست';

  @override
  String get insightsLightningTechnicalDiagramNote =>
      'به‌روزرسانی خارج زنجیره · اجرا روی زنجیره';

  @override
  String get insightsLightningDiagramAria =>
      'آلیس از طریق یک رله با دو کانال لایتنینگ متصل به فروشگاهی پرداخت می‌کند';

  @override
  String get authPasswordChangeStartFailed =>
      'سرور رمز عبور جدید خواست اما تغییر را آغاز نکرد. لطفاً دوباره وارد شوید.';

  @override
  String get authPasswordChangeExpired =>
      'زمان انتخاب رمز عبور جدید به پایان رسید. دوباره با رمز عبور موقت خود وارد شوید.';

  @override
  String get authPasswordChangeFailed =>
      'رمز عبور جدید شما ذخیره نشد. لطفاً دوباره تلاش کنید.';

  @override
  String get passwordChangeRequiredTitle => 'رمز عبور جدیدی انتخاب کنید';

  @override
  String get passwordChangeRequiredDescription =>
      'با رمز عبور موقتی که مدیر به شما داده وارد شده‌اید. برای ادامه، رمز عبور خودتان را انتخاب کنید.';

  @override
  String get passwordPolicyHint =>
      'دست‌کم ۸ نویسه شامل یک حرف بزرگ، یک حرف کوچک، یک رقم و یک نماد. باید با رمز عبور موقت متفاوت باشد.';

  @override
  String get passwordChangeRequiredSubmit => 'ذخیره و ادامه';

  @override
  String get deleteAccount => 'حذف حساب';

  @override
  String get deleteAccountTitle => 'حساب شما حذف شود؟';

  @override
  String get deleteAccountDescription =>
      'این کار حساب شما و همهٔ داده‌های آن را برای همیشه حذف می‌کند: سبد دارایی، کیف‌پول‌ها، تراکنش‌ها، اتصال‌های صرافی و تنظیمات. این عمل قابل بازگشت نیست.';

  @override
  String get deleteAccountTwoFactorCode => 'کد احراز هویت یا کد بازیابی';

  @override
  String get deleteAccountTwoFactorCodeOptional =>
      'کد احراز هویت (اگر ورود دومرحله‌ای فعال است)';

  @override
  String get deleteAccountConfirm => 'حذف دائمی';

  @override
  String get deleteAccountInvalidCredentials =>
      'رمز عبور یا کد دومرحله‌ای نادرست است.';

  @override
  String get deleteAccountFailed => 'حساب شما حذف نشد. لطفاً دوباره تلاش کنید.';

  @override
  String get deleteAccountSuccess => 'حساب شما و همهٔ داده‌های آن حذف شد.';

  @override
  String get administration => 'مدیریت';

  @override
  String get adminUsers => 'کاربران';

  @override
  String get adminMarketFeeds => 'اخبار و شاخص ترس و طمع';

  @override
  String get adminMarketFeedsDescription =>
      'سرخط‌های خبری بیت‌کوین و شاخص احساسات بازار را از سرویس‌های شخص ثالث نشان می‌دهد. آن را خاموش کنید تا سرور فقط با API اسپلورا و منابع قیمت شما ارتباط بگیرد.';

  @override
  String get adminForbidden => 'فقط مدیران می‌توانند این کار را انجام دهند.';

  @override
  String get adminLoadUsersFailed => 'بارگیری کاربران ممکن نشد.';

  @override
  String get adminActionFailed => 'تغییر ذخیره نشد. لطفاً دوباره تلاش کنید.';

  @override
  String get adminLoadSettingsFailed => 'بارگیری تنظیمات نمونه ممکن نشد.';

  @override
  String get adminSaveSettingsFailed => 'ذخیرهٔ تنظیمات نمونه ممکن نشد.';

  @override
  String get adminTemporaryPasswordTitle => 'رمز عبور موقت';

  @override
  String get adminTemporaryPasswordNote =>
      'این رمز عبور فقط یک بار نمایش داده می‌شود. آن را به‌صورت امن به اشتراک بگذارید: کاربر باید در اولین ورود رمز عبور جدیدی انتخاب کند.';

  @override
  String get adminCopyPassword => 'کپی رمز عبور';

  @override
  String get adminAddUser => 'افزودن کاربر';

  @override
  String get adminAddUserDescription =>
      'برای حساب یک رمز عبور موقت ساخته می‌شود که شما آن را تحویل می‌دهید. کاربر در اولین ورود رمز عبور خودش را انتخاب می‌کند.';

  @override
  String get adminAdministrator => 'مدیر';

  @override
  String get adminAdministratorDescription =>
      'می‌تواند کاربران و تنظیمات نمونه را مدیریت کند.';

  @override
  String get adminCreateUser => 'ایجاد کاربر';

  @override
  String get adminResetPassword => 'بازنشانی رمز عبور';

  @override
  String adminResetPasswordConfirm(String email) {
    return 'یک رمز عبور موقت جدید برای $email صادر شود؟ رمز عبور فعلی دیگر کار نمی‌کند و کاربر باید در ورود بعدی رمز جدیدی انتخاب کند.';
  }

  @override
  String get adminDeleteUser => 'حذف کاربر';

  @override
  String adminDeleteUserConfirm(String email) {
    return '$email برای همیشه حذف شود؟ همهٔ داده‌های این کاربر (سبد دارایی، کیف‌پول‌ها، تراکنش‌ها، اتصال‌های صرافی و تنظیمات) حذف می‌شود. این عمل قابل بازگشت نیست.';
  }

  @override
  String get adminRoleGranted => 'این کاربر اکنون مدیر است.';

  @override
  String get adminRoleRemoved => 'این کاربر دیگر مدیر نیست.';

  @override
  String get adminUserDeleted => 'کاربر و همهٔ داده‌هایش حذف شد.';

  @override
  String get adminYou => 'شما';

  @override
  String get adminBadgeAdmin => 'مدیر';

  @override
  String get adminBadgeMustChangePassword => 'باید رمز عبور را تغییر دهد';

  @override
  String get adminBadgeTwoFactor => 'ورود دومرحله‌ای';

  @override
  String get adminUserActions => 'عملیات کاربر';

  @override
  String get adminMakeAdmin => 'تبدیل به مدیر';

  @override
  String get adminRemoveAdmin => 'حذف نقش مدیر';

  @override
  String get desktopStartingTitle => 'در حال شروع Hodler';

  @override
  String get desktopStartingBody =>
      'در حال راه‌اندازی سرور محلی و پایگاه داده. اجرای اول ممکن است کمی طول بکشد.';

  @override
  String get desktopStagePreparing => 'در حال آماده‌سازی…';

  @override
  String get desktopStageInitializingDatabase =>
      'در حال مقداردهی اولیه پایگاه داده محلی…';

  @override
  String get desktopStageStartingDatabase =>
      'در حال راه‌اندازی پایگاه داده محلی…';

  @override
  String get desktopStageStartingApi => 'در حال راه‌اندازی سرور Hodler…';

  @override
  String get desktopStageWaitingForServer => 'در انتظار آماده شدن سرور…';

  @override
  String get desktopStageStopping => 'در حال توقف سرور محلی…';

  @override
  String get desktopStartupFailedTitle => 'Hodler نتوانست شروع شود';

  @override
  String get desktopStartupFailedBody => 'سرور محلی راه‌اندازی نشد.';

  @override
  String get desktopLogsLabel => 'گزارش‌ها در این مسیر ذخیره می‌شوند:';

  @override
  String get desktopRetry => 'تلاش دوباره';

  @override
  String get desktopQuit => 'خروج';

  @override
  String get desktopUpdateAvailable => 'به‌روزرسانی موجود است';

  @override
  String desktopUpdateAvailableWithVersion(String version) {
    return 'Hodler $version موجود است.';
  }

  @override
  String get desktopUpdateUpgrade => 'ارتقا';

  @override
  String get desktopUpdateDownloading => 'در حال دانلود به‌روزرسانی…';

  @override
  String get desktopUpdateInstalling => 'در حال نصب به‌روزرسانی…';

  @override
  String get desktopUpdateRestarting =>
      'Hodler برای تکمیل به‌روزرسانی دوباره راه‌اندازی می‌شود.';

  @override
  String get desktopUpdateFailed =>
      'نصب به‌روزرسانی ممکن نشد. دوباره تلاش کنید یا آن را از انتشارهای GitHub دانلود کنید.';

  @override
  String get desktopUpdateRetry => 'تلاش دوباره';

  @override
  String get desktopCheckForUpdates => 'بررسی به‌روزرسانی‌ها';

  @override
  String get desktopUpToDate => 'Hodler به‌روز است';

  @override
  String get desktopCheckingForUpdates => 'در حال بررسی به‌روزرسانی‌ها…';

  @override
  String get desktopUpdatesDescription =>
      'Hodler نسخه‌های GitHub را برای به‌روزرسانی‌های دسکتاپ بررسی می‌کند.';

  @override
  String get updates => 'به‌روزرسانی‌ها';
}
