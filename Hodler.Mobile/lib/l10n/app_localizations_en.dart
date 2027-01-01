// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hodler';

  @override
  String get login => 'Login';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get emailHint => 'example@mail.com';

  @override
  String get passwordHint => '********';

  @override
  String get createNewAccount => 'Create New Account';

  @override
  String get registrationClosedHint =>
      'Sign-up is closed on this instance. Ask its owner for an account.';

  @override
  String get validationErrorInvalid => 'Ups, am afraid this is not enough..';

  @override
  String get passwordValidation =>
      'Password must be at least 6 characters long';

  @override
  String get passwordPolicyRequirements =>
      'Use at least 8 characters, including an uppercase letter, a lowercase letter, a digit and a symbol.';

  @override
  String get emailValidation => 'Please enter a valid email';

  @override
  String get loading => 'Loading...';

  @override
  String get settings => 'Settings';

  @override
  String get personalInformation => 'Personal Information';

  @override
  String get profileDetails => 'Profile Details';

  @override
  String get security => 'Security';

  @override
  String get changePassword => 'Change Password';

  @override
  String get twoFactorAuth => 'Two-Factor Authentication';

  @override
  String get biometricLogin => 'Biometric Login';

  @override
  String get biometricLoginDescription =>
      'Unlock the app with your fingerprint or face.';

  @override
  String get biometricLoginUnavailable =>
      'Biometric login isn\'t available on this device.';

  @override
  String get biometricLoginEnableReason =>
      'Confirm your identity to enable biometric login';

  @override
  String get biometricLoginEnabled => 'Biometric login enabled';

  @override
  String get biometricLoginDisabled => 'Biometric login disabled';

  @override
  String get biometricLoginFailed =>
      'Biometric authentication failed. Please try again.';

  @override
  String get biometricUnlockTitle => 'Unlock Hodler';

  @override
  String get biometricUnlockReason =>
      'Verify your identity to access your portfolio';

  @override
  String get biometricUnlockButton => 'Unlock with biometrics';

  @override
  String get appPreferences => 'App Preferences';

  @override
  String get appearance => 'Appearance';

  @override
  String get language => 'Language';

  @override
  String get displayCurrency => 'Display Currency';

  @override
  String get supportAndLegal => 'Support & Legal';

  @override
  String get helpCenter => 'Help Center';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get appVersion => 'App Version';

  @override
  String get openLandingPage => 'Open landing page';

  @override
  String get logout => 'Logout';

  @override
  String get searchLanguages => 'Search languages';

  @override
  String get noLanguagesFound => 'No languages found';

  @override
  String get noCurrenciesFound => 'No currencies found';

  @override
  String get languageUpdated => 'Language updated successfully';

  @override
  String get currencyUpdated => 'Currency updated successfully';

  @override
  String get failedToChangeDisplayCurrency =>
      'Failed to change display currency';

  @override
  String get themeUpdated => 'Theme updated successfully';

  @override
  String get profileUpdated => 'Profile updated successfully';

  @override
  String get passwordChanged => 'Password changed successfully';

  @override
  String error(String message) {
    return 'Error: $message';
  }

  @override
  String get settingsServiceNotAvailable => 'Settings service not available';

  @override
  String get portfolioValue => 'Portfolio Value';

  @override
  String get portfolioOverview => 'Portfolio Overview';

  @override
  String get lastUpdated => 'Last updated';

  @override
  String get today => 'Today';

  @override
  String get transactions => 'Transactions';

  @override
  String get noTransactions => 'No transactions';

  @override
  String get addTransaction => 'Add Transaction';

  @override
  String get updateTransaction => 'Update Transaction';

  @override
  String get deleteTransaction => 'Delete Transaction';

  @override
  String get confirmDeletion => 'Confirm Deletion';

  @override
  String get deleteTransactionConfirm =>
      'Are you sure you want to delete this transaction?';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get edit => 'Edit';

  @override
  String get editNote => 'Edit note';

  @override
  String get editWallet => 'Edit wallet';

  @override
  String get notes => 'Notes';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get connect => 'Connect';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get transactionDetails => 'Transaction Details';

  @override
  String get fiatPrice => 'Fiat Price';

  @override
  String get confirmDeleteTransaction =>
      'Are you sure you want to delete this transaction?';

  @override
  String get connectBitcoinWallet => 'Connect Bitcoin Wallet';

  @override
  String get syncFromBitcoinWallet => 'Sync From Bitcoin Wallet';

  @override
  String get importFromExchange => 'Import From Exchange';

  @override
  String get selectExchangeHint => 'Select the exchange you want to connect';

  @override
  String get noWalletsConnected => 'No wallets connected yet.';

  @override
  String get connectFirstWallet => 'Connect your first wallet to get started!';

  @override
  String get noExchangesConnected => 'No exchanges connected yet.';

  @override
  String get disconnectWallet => 'Disconnect Wallet';

  @override
  String get disconnectExchange => 'Disconnect Exchange';

  @override
  String get copied => 'Copied!';

  @override
  String get addressCopied => 'Address copied!';

  @override
  String labelCopied(String label) {
    return '$label copied!';
  }

  @override
  String get pleaseEnterAddressAndName => 'Please enter both address and name';

  @override
  String get tapToChooseAvatar => 'Tap to choose a wallet avatar';

  @override
  String get saveAvatar => 'Save Avatar';

  @override
  String get bitcoinPriceCatalog => 'Bitcoin Price Catalog';

  @override
  String get waitingForPriceUpdates => 'Waiting for price updates...';

  @override
  String get sort => 'Sort';

  @override
  String get remove => 'Remove';

  @override
  String get removeAllTransactions =>
      'Remove all transactions from this source';

  @override
  String get helpCenterComingSoon => 'Help Center Page - Coming Soon';

  @override
  String get privacyPolicyComingSoon => 'Privacy Policy Page - Coming Soon';

  @override
  String get twoFactorAuthComingSoon =>
      'Two-Factor Authentication Page - Coming Soon';

  @override
  String get dark => 'Dark';

  @override
  String get light => 'Light';

  @override
  String get system => 'System';

  @override
  String get noTransactionsTitle => 'No Transactions';

  @override
  String get noTransactionsDescription =>
      'You still didn\'t add any transactions, start by adding them manually via plus button below or import them automatically from a crypto wallet or an exchange!';

  @override
  String get connectedWallets => 'Connected Wallets';

  @override
  String get connectedExchanges => 'Connected Exchanges';

  @override
  String get connectedExchange => 'Connected Exchange';

  @override
  String get active => 'Active';

  @override
  String get connectExchangeToSync =>
      'Connect an exchange to automatically sync your transactions!';

  @override
  String get exchangeConnectedSuccess => 'Exchange connected successfully!';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get account => 'Account';

  @override
  String get name => 'Name';

  @override
  String get balance => 'Balance';

  @override
  String get pleaseEnterBothAddressAndName =>
      'Please enter both address and name';

  @override
  String get areYouSureDisconnectWallet =>
      'Are you sure you want to disconnect this wallet?';

  @override
  String connectedSince(String date) {
    return 'Connected since $date';
  }

  @override
  String get filter => 'Filter';

  @override
  String get sortBy => 'Sort By';

  @override
  String get date => 'Date';

  @override
  String get amount => 'Amount';

  @override
  String get type => 'Type';

  @override
  String get ascending => 'Ascending';

  @override
  String get descending => 'Descending';

  @override
  String get apply => 'Apply';

  @override
  String get reset => 'Reset';

  @override
  String get filterTransactions => 'Filter Transactions';

  @override
  String get transactionType => 'Transaction Type';

  @override
  String get buy => 'Buy';

  @override
  String get sell => 'Sell';

  @override
  String get sent => 'Sent';

  @override
  String get received => 'Received';

  @override
  String get all => 'All';

  @override
  String get dateRange => 'Date Range';

  @override
  String get from => 'From';

  @override
  String get to => 'To';

  @override
  String get source => 'Source';

  @override
  String get wallet => 'Wallet';

  @override
  String get exchange => 'Exchange';

  @override
  String get manual => 'Manual';

  @override
  String get editTransaction => 'Edit Transaction';

  @override
  String get bitcoinAmount => 'Bitcoin Amount';

  @override
  String get fiatAmount => 'Fiat Amount';

  @override
  String get fiatCurrency => 'Fiat Currency';

  @override
  String get sourceType => 'Source Type';

  @override
  String get walletName => 'Wallet Name';

  @override
  String get walletAddress => 'Wallet Address';

  @override
  String get exchangeName => 'Exchange Name';

  @override
  String get transactionAdded => 'Transaction added successfully';

  @override
  String get savingTransaction => 'Saving…';

  @override
  String get optionalNotesHint => 'Optional notes…';

  @override
  String get transactionSaveSlow =>
      'The server is taking longer than usual. Hold on.';

  @override
  String get transactionSaveTimedOut =>
      'The server did not confirm in time. The transaction may not have been saved — check the ledger before adding it again.';

  @override
  String get transactionSaveFailed =>
      'The transaction could not be saved. Your entries are still here — try again.';

  @override
  String get transactionUpdated => 'Transaction updated successfully';

  @override
  String get transactionDeleted => 'Transaction deleted successfully';

  @override
  String get exportTransactions => 'Export';

  @override
  String get transactionsExportSuccess => 'Transactions exported successfully';

  @override
  String get transactionsExportError => 'Failed to export transactions';

  @override
  String get pleaseSelectTransactionType => 'Please select a transaction type';

  @override
  String get pleaseEnterBitcoinAmount => 'Please enter Bitcoin amount';

  @override
  String get pleaseEnterFiatAmount => 'Please enter fiat amount';

  @override
  String get pleaseSelectSourceType => 'Please select source type';

  @override
  String get total => 'Total';

  @override
  String get details => 'Details';

  @override
  String get timestamp => 'Timestamp';

  @override
  String get confirmDelete => 'Confirm Delete';

  @override
  String get areYouSureDeleteTransaction =>
      'Are you sure you want to delete this transaction?';

  @override
  String get metrics => 'Metrics';

  @override
  String get overview => 'Overview';

  @override
  String get totalValue => 'Total Value';

  @override
  String get returnLabel => 'Return';

  @override
  String get roi => 'ROI';

  @override
  String get connectExchange => 'Connect Exchange';

  @override
  String get connectWallet => 'Connect Wallet';

  @override
  String get enterWalletAddress => 'Enter wallet address';

  @override
  String get enterWalletName => 'Enter wallet name';

  @override
  String get finish => 'Finish';

  @override
  String step(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get selectExchange => 'Select Exchange';

  @override
  String get enterApiKey => 'Enter API Key';

  @override
  String get enterApiKeyHint =>
      'You can find your API keys in your exchange account settings';

  @override
  String get apiKeyRequired => 'API Key is required';

  @override
  String get enterApiSecret => 'Enter API Secret';

  @override
  String get apiSecretRequired => 'API Secret is required';

  @override
  String get apiKey => 'API Key';

  @override
  String get apiSecret => 'API Secret';

  @override
  String get enterPassphrase => 'Enter passphrase or memo';

  @override
  String get passphraseRequired => 'Passphrase is required';

  @override
  String get passphrase => 'Passphrase';

  @override
  String get verifying => 'Verifying...';

  @override
  String get verified => 'Verified';

  @override
  String get connectionFailed => 'Connection failed';

  @override
  String get weekly => 'weekly';

  @override
  String get yearly => 'yearly';

  @override
  String get monthly => 'monthly';

  @override
  String get january => 'January';

  @override
  String get february => 'February';

  @override
  String get march => 'march';

  @override
  String get april => 'april';

  @override
  String get may => 'may';

  @override
  String get june => 'june';

  @override
  String get july => 'july';

  @override
  String get august => 'august';

  @override
  String get september => 'september';

  @override
  String get october => 'october';

  @override
  String get november => 'november';

  @override
  String get december => 'December';

  @override
  String get retry => 'Retry';

  @override
  String get noData => 'No data available';

  @override
  String get refresh => 'Refresh';

  @override
  String get search => 'Search';

  @override
  String get searchCurrencies => 'Search currencies...';

  @override
  String get searchCurrenciesHint => 'Start typing for the currency';

  @override
  String get optional => 'Optional';

  @override
  String get fiatAmountRange => 'Fiat Amount Range';

  @override
  String get bitcoinAmountRange => 'Bitcoin Amount Range';

  @override
  String filterWithCount(int count) {
    return 'Filter ($count)';
  }

  @override
  String get netFiatSpent => 'Net Fiat Spent';

  @override
  String get noTransactionsMatchFilters => 'No transactions match your filters';

  @override
  String get tryAdjustingFilters => 'Try adjusting your filter criteria';

  @override
  String get transactionSource => 'Transaction Source';

  @override
  String get dateTime => 'Date & Time';

  @override
  String get whenDidYouBuySell => 'When did you buy/sell?';

  @override
  String get howMuchBitcoin => 'How much bitcoin?';

  @override
  String get howMuchFiat => 'How much fiat?';

  @override
  String get walletNameOptional => 'Wallet Name (Optional)';

  @override
  String get connectedWalletOptional => 'Connected Wallet (Optional)';

  @override
  String get sortTransactions => 'Sort Transactions';

  @override
  String get pleaseEnterValidNumber => 'Please enter a valid number';

  @override
  String get connected => 'Connected';

  @override
  String get notSyncedYet => 'Not synced yet';

  @override
  String get exchangeNotSupported => 'Not supported by Hodler';

  @override
  String get confirmDisconnectWallet =>
      'Are you sure you want to disconnect this wallet?';

  @override
  String get confirmDisconnectExchange =>
      'Are you sure you want to disconnect this exchange?';

  @override
  String get removeAllTransactionsFromSource =>
      'Remove all transactions from this source';

  @override
  String get lastSynced => 'Last Synced';

  @override
  String get chooseExchange => 'Choose Exchange';

  @override
  String get enterApiKeys => 'Enter API Keys';

  @override
  String get choose => 'Choose';

  @override
  String get configure => 'Configure';

  @override
  String get enterAddressAndName => 'Enter address and name';

  @override
  String get treatTransactionsAsInvestments =>
      'Treat transactions as investments';

  @override
  String get treatTransactionsAsInvestmentsInfo =>
      'Incoming transactions count as buys and outgoing transactions as sells, so this wallet\'s activity is included in your portfolio value and returns.';

  @override
  String get walletDetails => 'Wallet Details';

  @override
  String get recentTransactions => 'Recent Transactions';

  @override
  String get address => 'Address';

  @override
  String get copy => 'Copy';

  @override
  String get explore => 'Explore';

  @override
  String get copyAddress => 'Copy Address';

  @override
  String get timePeriod => 'Time Period';

  @override
  String get selectDateRange => 'Select Date Range';

  @override
  String get resetFilters => 'Reset Filters';

  @override
  String get chain => 'Chain';

  @override
  String get status => 'Status';

  @override
  String get transactionHash => 'Transaction Hash';

  @override
  String get pricePerCoin => 'Price per Coin';

  @override
  String get fee => 'Fee';

  @override
  String get noFee => 'No fee';

  @override
  String get marketPrice => 'Market Price';

  @override
  String get currency => 'Currency';

  @override
  String get transactionId => 'Transaction ID';

  @override
  String get selectServer => 'Select Server';

  @override
  String get selectServerSubtitle =>
      'Enter your Hodler server address to connect.';

  @override
  String get serverAddress => 'Server Address';

  @override
  String get serverAddressHint => 'https://your-server.com';

  @override
  String get changeServer => 'Change Server';

  @override
  String get serverUrlValidationRequired => 'Server address is required.';

  @override
  String get serverUrlValidationInvalid =>
      'Enter a valid URL starting with http:// or https://.';

  @override
  String get dataManagement => 'Data Management';

  @override
  String get taxExemptionPeriod => 'Tax Exemption Period';

  @override
  String get taxExemptionAlwaysTaxable => 'Always taxable';

  @override
  String get taxExemptionPeriodDescription =>
      'Choose how long you must hold Bitcoin before a sale is tax-exempt. Select “Always taxable” if gains in your country are never exempt, 0 for no minimum holding period, or a number of years.';

  @override
  String taxExemptionPeriodYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
      zero: 'No minimum',
    );
    return '$_temp0';
  }

  @override
  String get taxExemptionPeriodUpdated => 'Tax exemption period updated';

  @override
  String get failedToChangeTaxExemptionPeriod =>
      'Failed to change the tax exemption period. Please try again.';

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
  String get backupWithoutEncryptionTitle => 'Export without encryption?';

  @override
  String get backupWithoutEncryptionBody =>
      'The file will contain your full transaction history in plain text. Anyone who opens it can read it. Continue?';

  @override
  String get backupWithoutEncryptionConfirm => 'Export unencrypted';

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
  String get helpCenterIntro =>
      'Answers to the most common questions about Hodler, wallets, exchanges and your portfolio. If you cannot find what you need, open an issue on GitHub.';

  @override
  String get helpWalletsTitle => 'Connecting Wallets';

  @override
  String get helpWalletsBody =>
      'To connect a Bitcoin wallet:\n1. Tap the + button on the dashboard\n2. Select Wallet\n3. Choose a hardware or software wallet and follow the prompts, or paste your Bitcoin address manually\n4. Give your wallet a name and choose an avatar\nYour wallet balance and transactions will sync automatically.';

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
      'For additional support, reach out to us on GitHub.';

  @override
  String get privacyLastUpdated => 'Last updated: November 2026';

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
  String get privacyExternalTitle => 'External Links & Support';

  @override
  String get privacyExternalBody =>
      'Hodler contains links to external websites, including the project\'s GitHub repository and the Buy Me a Coffee platform. When you open such a link, you leave Hodler and the respective provider\'s privacy policy applies. Hodler does not transmit personal data to these providers; your browser or device connects to them directly. We have no control over the content or data processing of these third-party sites.';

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
      'For questions about this Privacy Policy, please open an issue in our GitHub repository.';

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
  String get portfolioTitle => 'Portfolio';

  @override
  String get online => 'online';

  @override
  String get offline => 'Offline';

  @override
  String get live => 'Live';

  @override
  String get totalBitcoin => 'Total BTC acquired';

  @override
  String get totalPL => 'Total P/L';

  @override
  String get btcPrice => 'BTC Price';

  @override
  String get avgCost => 'Avg Cost';

  @override
  String get netInvested => 'Net Invested';

  @override
  String get taxFreeAmount => 'Tax-Free Amount';

  @override
  String get totalBitcoinTooltip =>
      'The BTC you acquired through buys, minus BTC sold. Wallet transactions count only when that wallet is marked as an investment.';

  @override
  String get totalPlTooltip =>
      'Current portfolio value minus your net invested amount. The percentage is the return relative to net invested.';

  @override
  String get btcPriceTooltip =>
      'The current market price of 1 BTC in your display currency.';

  @override
  String get avgCostTooltip =>
      'Your weighted average cost: net invested divided by the BTC you still hold. This is your break-even price.';

  @override
  String get netInvestedTooltip =>
      'Fiat spent on buys minus fiat received from sells.';

  @override
  String get taxFreeAmountTooltip =>
      'The fiat amount you could cash out tax-free today by selling the BTC you have held longer than your tax exemption period.';

  @override
  String get netBtcTooltip =>
      'Net BTC acquired through buys and sells. Wallet transfers count only when that wallet is marked as an investment.';

  @override
  String get netFiatTooltip => 'Net fiat invested: buys minus sells.';

  @override
  String get portfolioValueTooltip =>
      'The market value of your BTC at the current price.';

  @override
  String get gain => 'Gain';

  @override
  String get loss => 'Loss';

  @override
  String get viewLedger => 'View ledger';

  @override
  String get browseLedgerDescription =>
      'Browse the full ledger of buys, sells, and transfers across all sources.';

  @override
  String yearPerformanceTitle(int year) {
    return 'Year $year Performance';
  }

  @override
  String get netGain => 'Net gain';

  @override
  String get netLoss => 'Net loss';

  @override
  String get fiscalYear => 'Fiscal year';

  @override
  String get portfolioValueMonthly => 'Portfolio value · monthly';

  @override
  String get chartMonthlySubtitle => '12-month closing-price equivalent in ';

  @override
  String transactionsInYear(Object year) {
    return 'Transactions in $year';
  }

  @override
  String get transactionsInYearSubtitle =>
      'All buys, sells, and transfers booked to this fiscal year.';

  @override
  String get fiatPriceLabel => 'Fiat price:';

  @override
  String get synced => 'Synced';

  @override
  String get syncing => 'Syncing';

  @override
  String get syncFailed => 'Sync failed';

  @override
  String get invalidWalletAddress => 'Invalid wallet address';

  @override
  String get retrySync => 'Retry sync';

  @override
  String get syncFailedGeneric =>
      'The wallet could not be synced. Check your Esplora/mempool connection and try again.';

  @override
  String get syncFailedProvider =>
      'Hodler could not sync this wallet. Check that the address is valid and the Esplora/mempool server is reachable, then try again.';

  @override
  String get syncFailedInvalidAddress =>
      'This is not a valid Bitcoin address. Remove this wallet and connect it with the correct address.';

  @override
  String get syncFailedHistoryMismatch =>
      'The imported transactions do not match the wallet balance. Try syncing again.';

  @override
  String get retryRequestFailed =>
      'Could not start a sync retry. Try again shortly.';

  @override
  String get watchOnly => 'Watch-only';

  @override
  String get publicAddress => 'Public address';

  @override
  String get publicAddresses => 'Public addresses';

  @override
  String addressesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count addresses',
      one: '1 address',
    );
    return '$_temp0';
  }

  @override
  String get showAllAddresses => 'Show all addresses';

  @override
  String get primaryAddress => 'Primary';

  @override
  String get noAddresses => 'No address on file';

  @override
  String get showQrCode => 'Show QR code';

  @override
  String get network_label => 'Network';

  @override
  String get derivation => 'Derivation';

  @override
  String get recentActivity => 'Recent Activity';

  @override
  String get ledger => 'Ledger';

  @override
  String get transactionLedgerDescription =>
      'A consolidated record of every buy, sell, and on-chain movement across your connected sources.';

  @override
  String get netBtc => 'Net BTC';

  @override
  String get netFiat => 'Net Fiat';

  @override
  String get searchTransactionsHint => 'Search ID, source, hash...';

  @override
  String get transactionColumn => 'Transaction';

  @override
  String get valueColumn => 'Value';

  @override
  String showingTransactionsCount(int count, int total) {
    return 'Showing $count of $total transactions';
  }

  @override
  String get statusOK => 'OK';

  @override
  String get totalProceeds => 'Total proceeds';

  @override
  String get totalCost => 'Total cost';

  @override
  String get netMoved => 'Net moved';

  @override
  String get unitPrice => 'Unit price';

  @override
  String get onChain => 'On-chain';

  @override
  String get txHash => 'Tx hash';

  @override
  String get copiedToClipboard => 'Copied to clipboard';

  @override
  String get viewOnExplorer => 'View on explorer';

  @override
  String get verifiedAgainstSourceLedger => 'Verified against source ledger';

  @override
  String get closeAction => 'Close';

  @override
  String get newest => 'Newest';

  @override
  String get oldest => 'Oldest';

  @override
  String get highAmount => 'High';

  @override
  String get lowAmount => 'Low';

  @override
  String get amountSection => 'Amount';

  @override
  String get openIssueOnGithub => 'Open an issue on GitHub';

  @override
  String get communityAndSupport => 'Community & Support';

  @override
  String get githubStarTitle => 'Star Hodler on GitHub';

  @override
  String get githubStarSubtitle =>
      'Hodler is free and open source. A star helps others discover the project and motivates further development.';

  @override
  String get githubStarButton => 'Star on GitHub';

  @override
  String get donateTitle => 'Support Hodler';

  @override
  String get donateSubtitle =>
      'If Hodler helps you track your portfolio, you can say thank you in the way that suits you.';

  @override
  String get donationLegalNote =>
      'Voluntary support only. This is not a tax-deductible donation and gives no right to goods or services. Hodler remains free and fully functional without support. The coffee, Ko-fi, Patreon and Liberapay buttons open buymeacoffee.com (Buy Me a Coffee, USA), ko-fi.com (Ko-fi), patreon.com (Patreon) or liberapay.com (Liberapay) in your browser, where that provider\'s privacy policy and terms apply. The Bitcoin button opens this instance\'s on-chain address in a dialog; Hodler does not process the payment.';

  @override
  String get externalLinkOpenFailed =>
      'Could not open the link. Please try again.';

  @override
  String get genericErrorMessage => 'Something went wrong. Please try again.';

  @override
  String get serverUrlHint =>
      'Self-hosted servers can use http:// on your local network. Public addresses should use https://.';

  @override
  String get close => 'Close';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get syncTransactions => 'Sync transactions';

  @override
  String get selectDate => 'Select date';

  @override
  String get pasteAddress => 'Paste address';

  @override
  String get avatarColorOption => 'Avatar color';

  @override
  String get avatarIconOption => 'Avatar icon';

  @override
  String get useWalletLogo => 'Use wallet logo';

  @override
  String get discardChangesTitle => 'Discard changes?';

  @override
  String get discard => 'Discard';

  @override
  String get selectWalletHint =>
      'Choose how you want to connect your Bitcoin wallet.';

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
  String get walletMethodBitbox => 'Descriptor from the BitBox app';

  @override
  String get walletMethodColdcard => 'Descriptor straight from the device';

  @override
  String get walletMethodCoordinator => 'xpub through a coordinator';

  @override
  String get walletMethodKeystone => 'xpub by QR or microSD';

  @override
  String get walletMethodLiana => 'Miniscript descriptor file';

  @override
  String get walletMethodManual => 'Paste a receive address';

  @override
  String get walletTypeManual => 'Manual Entry';

  @override
  String get enterAddressManually => 'Enter the wallet address manually';

  @override
  String get walletManualHint =>
      'Copy the receive address from the wallet app and paste it below.';

  @override
  String get bitboxDefaultWalletName => 'BitBox Wallet';

  @override
  String get walletDescriptorLabel => 'Descriptor (wpkh) or xpub';

  @override
  String get walletDescriptorHint => 'Paste this wallet\'s descriptor or xpub';

  @override
  String get walletDescriptorHelper =>
      'Use the Native SegWit descriptor (starts with wpkh) or the extended public key. Watch-only: Hodler can read balances but cannot spend.';

  @override
  String get walletInstructionsTitle => 'Where to find it';

  @override
  String get bitboxInstructions =>
      'In the BitBox app, select your Bitcoin account, open Account info → View account details, then copy the Descriptor (wpkh) or Extended public key. This watch-only key lets Hodler read balances and addresses without the device; it cannot spend your funds.';

  @override
  String get coldcardInstructions =>
      'On the device, open Advanced/Tools → Export Wallet → Descriptor, pick your account, choose Segwit P2WPKH, then export to SD card, virtual disk, or QR. Paste the full wpkh() string, checksum included.';

  @override
  String get ledgerInstructions =>
      'Ledger exports the account xpub only. Connect it to a coordinator such as Sparrow, Specter, or Entropy Lab, export the xpub at m/84\'/0\'/0\', and approve it on the device. Paste the descriptor the coordinator builds, or the xpub itself.';

  @override
  String get trezorInstructions =>
      'Connect the Trezor to a coordinator such as Sparrow or Specter to export the xpub at m/84\'/0\'/0\', or run trezorctl btc get-descriptor -t wpkh -n 0. Paste the descriptor or xpub, then approve the export on the device.';

  @override
  String get keystoneInstructions =>
      'On the Keystone, open Receive BTC → […] → Export xPub to show the account xpub as a QR code, or export it to microSD. Paste the xpub, or the wpkh() descriptor a coordinator such as Sparrow, Specter, or Nunchuk builds from it.';

  @override
  String get lianaInstructions =>
      'In Liana, open Settings → Wallet → Export descriptor and save the descriptor file. Paste its contents. Liana wallets with a recovery path export Miniscript; import the wpkh() descriptor of a single-key wallet.';

  @override
  String get changeWallet => 'Change wallet';

  @override
  String get netOfBuysAndTransfers => 'Net of buys & transfers';

  @override
  String get aes256Encrypted => 'AES-256 encrypted';

  @override
  String get backToLogin => 'Back to login';

  @override
  String get twoFactorRequiredTitle => 'Two-factor authentication';

  @override
  String get twoFactorRequiredDescription =>
      'Enter the 6-digit code from your authenticator app to finish signing in.';

  @override
  String get twoFactorEnterCode => 'Authentication code';

  @override
  String get twoFactorRecoveryCode => 'Recovery code';

  @override
  String get twoFactorVerify => 'Verify';

  @override
  String get twoFactorUseRecoveryCode => 'Use a recovery code';

  @override
  String get twoFactorUseTotpCode => 'Use an authenticator code';

  @override
  String get twoFactorInvalidCode =>
      'That code is not valid. Please try again.';

  @override
  String get twoFactorChallengeExpired =>
      'The verification session has expired. Please sign in again.';

  @override
  String get twoFactorTooManyAttempts =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get twoFactorDisabled => 'Two-factor authentication is off';

  @override
  String get twoFactorNotEnabledDescription =>
      'Protect your account with an authenticator app. You will also receive single-use recovery codes.';

  @override
  String get twoFactorSetUp => 'Set up authenticator app';

  @override
  String get twoFactorSetupTitle => 'Set up your authenticator app';

  @override
  String get twoFactorSetupDescription =>
      'Scan the QR code with your authenticator app, then enter the 6-digit code it shows.';

  @override
  String get twoFactorScanQr =>
      'Scan this QR code with your authenticator app.';

  @override
  String get twoFactorManualKey => 'Can\'t scan? Enter this key manually:';

  @override
  String get twoFactorCopyKey => 'Copy key';

  @override
  String get twoFactorConfirmCode => '6-digit code';

  @override
  String get twoFactorEnable => 'Enable two-factor authentication';

  @override
  String get twoFactorRecoveryCodesTitle => 'Save your recovery codes';

  @override
  String get twoFactorRegenerateRecoveryCodes => 'Regenerate recovery codes';

  @override
  String get twoFactorRecoveryCodesWarning =>
      'These codes can be used once each to sign in if you lose access to your authenticator app.';

  @override
  String get twoFactorCopyAll => 'Copy all codes';

  @override
  String get twoFactorRecoveryCodesShownOnce =>
      'These codes are shown only once. Store them somewhere safe.';

  @override
  String get twoFactorDone => 'Done';

  @override
  String get twoFactorEnabled => 'Two-factor authentication is on';

  @override
  String get twoFactorEnabledDescription =>
      'You will be asked for a code from your authenticator app when signing in.';

  @override
  String get twoFactorRecoveryCodesRemaining => 'Recovery codes remaining';

  @override
  String get twoFactorDisableTitle => 'Disable two-factor authentication';

  @override
  String get twoFactorDisableConfirm => 'Disable';

  @override
  String get twoFactorDisableDialogDescription =>
      'You will sign in with just your password after this. Confirm your password and the current 6-digit code from your authenticator app.';

  @override
  String get twoFactorPasswordToDisable => 'Password';

  @override
  String get twoFactorCodeToDisable => 'Authentication code';

  @override
  String get twoFactorRegenerateDialogDescription =>
      'Enter a current authenticator or recovery code to replace your recovery codes.';

  @override
  String get twoFactorCurrentCode => 'Current code';

  @override
  String get twoFactorSetupFailed =>
      'Could not start two-factor setup. Please try again.';

  @override
  String get twoFactorEnableFailed =>
      'Could not enable two-factor authentication. Please try again.';

  @override
  String get twoFactorDisableFailed =>
      'Could not disable two-factor authentication. Please try again.';

  @override
  String get twoFactorRecoveryCodesFailed =>
      'Could not update recovery codes. Please try again.';

  @override
  String get twoFactorInvalidPassword => 'That password is not correct.';

  @override
  String get authInvalidCredentials => 'Invalid email or password.';

  @override
  String get authLoginFailed =>
      'Login failed. Please check your credentials and try again.';

  @override
  String get authRegistrationFailed => 'Registration failed. Please try again.';

  @override
  String get authTwoFactorStartFailed =>
      'Two-factor authentication could not be started. Please try again.';

  @override
  String get authUnexpectedError =>
      'An unexpected error occurred. Please try again.';

  @override
  String get authRequestTimeout =>
      'Request timeout. Please check your internet connection and try again.';

  @override
  String get authServerUnreachable =>
      'Cannot reach the server. Check your internet connection or the server address and try again.';

  @override
  String get authServerUnavailable =>
      'The server is temporarily unavailable. Please try again later.';

  @override
  String get authResourceNotFound =>
      'Resource not found. Please try again later.';

  @override
  String get authRequestCancelled => 'Request was cancelled. Please try again.';

  @override
  String get authTooManyAttempts =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get authUserCreated => 'User registered successfully!';

  @override
  String get hideValues => 'Hide values';

  @override
  String get showValues => 'Show values';

  @override
  String get valuesHidden => 'Values hidden';

  @override
  String get landingNavProduct => 'Product';

  @override
  String get landingNavPrivacy => 'Privacy';

  @override
  String get landingNavIntegrations => 'Integrations';

  @override
  String get landingNavFaq => 'FAQ';

  @override
  String get landingOpenApp => 'Open Hodler';

  @override
  String get landingOpenAppShort => 'Open app';

  @override
  String get landingViewGithub => 'View on GitHub';

  @override
  String get landingHeroTitleLead => 'Your Bitcoin.';

  @override
  String get landingHeroTitleAccent => 'In perspective.';

  @override
  String get landingHeroBody =>
      'Track every wallet and exchange in one private portfolio. See what you own, what it cost, and what you could sell tax-free — without handing your numbers to a vendor.';

  @override
  String get landingTrustSelfHosted => 'Self-hostable';

  @override
  String get landingTrustWatchOnly => 'Watch-only';

  @override
  String get landingTrustOpenSource => 'Open source';

  @override
  String get landingIllustrative =>
      'Illustrative data — your server supplies the real numbers.';

  @override
  String get landingWallets => 'Wallets';

  @override
  String get landingIntegrationsTitle =>
      'Bring your own wallets and exchanges.';

  @override
  String get landingIntegrationsBody =>
      'Connect wallets watch-only, add any Bitcoin address, or link an exchange account with read-only API keys. Hodler never asks for a seed phrase, a private key, or a signature.';

  @override
  String get landingIntegrationsPrev => 'Previous integrations';

  @override
  String get landingIntegrationsNext => 'Next integrations';

  @override
  String get landingAnyAddress => 'Any Bitcoin address';

  @override
  String get landingHowConnectionsWork => 'How connections work';

  @override
  String get landingFeaturesTitle => 'More clarity at every step.';

  @override
  String get landingFeature1Title => 'Every sat. One clear picture.';

  @override
  String get landingFeature1Body =>
      'Balance, average cost, profit and loss, net investment and yearly performance, all in one card that follows the live price.';

  @override
  String get landingFeature1Point1 =>
      'Portfolio value and P/L, with the percentage beside the amount';

  @override
  String get landingFeature1Point2 =>
      'Average cost and net investment for the whole portfolio';

  @override
  String get landingFeature1Point3 => 'Yearly gain and loss, year by year';

  @override
  String get landingFeature2Title => 'The whole ledger, from every source.';

  @override
  String get landingFeature2Body =>
      'Manual entries, exchange trades and on-chain wallet activity in one filterable ledger. Open a row for details, a note, or the block explorer.';

  @override
  String get landingFeature2Point1 => 'Filter by year, type or exchange';

  @override
  String get landingFeature2Point2 =>
      'On-chain rows stay read-only while the wallet is connected';

  @override
  String get landingFeature2Point3 =>
      'Wallet notes are editable without turning a chain row into a manual trade';

  @override
  String get landingFeature3Title => 'Know what you could sell tax-free.';

  @override
  String get landingFeature3Body =>
      'Set the holding period your jurisdiction uses. Hodler applies it to your ledger and shows the fiat amount you could cash out tax-free today.';

  @override
  String get landingFeature3Point1 =>
      'One year, five years, no minimum, or always taxable';

  @override
  String get landingFeature3Point2 =>
      'The tax-free amount follows the live BTC price';

  @override
  String get landingFeature3Point3 =>
      'One tap hides every portfolio figure across the app';

  @override
  String get landingEverywhereTitleLead => 'One portfolio.';

  @override
  String get landingEverywhereTitleAccent => 'Every screen.';

  @override
  String get landingEverywhereBody =>
      'At your desk or on the move. Every screen reads the same server, so the ledger, the chart and the tax figure never diverge.';

  @override
  String get landingEverywhereWeb => 'Web app (PWA)';

  @override
  String get landingEverywhereAndroid => 'Android (APK)';

  @override
  String get landingEverywhereAlt =>
      'The same portfolio shown on a desktop, a tablet and a phone.';

  @override
  String get landingTaxFreeAmount => 'Tax-free amount';

  @override
  String get landingHoldingPeriod => 'Holding period';

  @override
  String get landingHoldingNone => 'No minimum';

  @override
  String get landingHoldingOneYear => '1 year';

  @override
  String get landingHoldingFiveYears => '5 years';

  @override
  String get landingOfPortfolio => 'of portfolio';

  @override
  String get landingPrivacyToggle => 'Toggle privacy mode';

  @override
  String get landingPrivacyDemo =>
      'Try it — privacy mode is one tap in the app.';

  @override
  String get landingPrivacyTitle => 'Your server. Your keys. Your numbers.';

  @override
  String get landingPrivacyBody =>
      'Hodler has no account with us, no ads and no paywall. It asks for the address of a Hodler API, then talks to that server and nothing else. Run your own instance, or point it at one you trust.';

  @override
  String get landingPrivacyPoint1Title => 'Watch-only by design';

  @override
  String get landingPrivacyPoint1Body =>
      'Public descriptors, xpubs and addresses only. No signing, no seed phrases.';

  @override
  String get landingPrivacyPoint2Title => 'Self-hosted when you want';

  @override
  String get landingPrivacyPoint2Body =>
      'The web build ships as a Docker image. The Android app takes any server URL.';

  @override
  String get landingPrivacyPoint3Title => 'Private by default';

  @override
  String get landingPrivacyPoint3Body =>
      'Privacy mode masks your portfolio figures, charts and gain/loss chips across the app.';

  @override
  String get landingReadSource => 'Read the source';

  @override
  String get landingLanguagesTitle =>
      'Twelve currencies. Five languages. One Bitcoin.';

  @override
  String get landingLanguagesBody =>
      'Read every figure in the fiat currency you think in. The interface ships in English, German, Spanish, Persian and Arabic, with complete right-to-left layouts.';

  @override
  String get landingCurrencies => 'Currencies';

  @override
  String get landingLanguages => 'Languages';

  @override
  String get landingLanguageNote =>
      'The whole app follows the language you pick here.';

  @override
  String get landingFaqTitle => 'A few things worth knowing.';

  @override
  String get landingFaqConnectionsQ => 'How do connections work?';

  @override
  String get landingFaqConnectionsA =>
      'Choose a wallet or exchange, then paste what it gives you: a wallet\'s descriptor or extended public key, any single Bitcoin address, or read-only API keys for a supported exchange. Hodler passes it to your server, which reads balances and history from the chain or the exchange.\n\nNothing that can spend a coin passes through Hodler: no seed phrase, no private key, no signature. Remove a connection whenever you like, and revoke the exchange key there to cut it off at the source.';

  @override
  String get landingFaq1Q => 'Do I have to run my own server?';

  @override
  String get landingFaq1A =>
      'Hodler needs a Hodler API. You point the app at an instance you operate or trust; there is no account with us, and nothing is sent anywhere else.';

  @override
  String get landingFaq2Q => 'Does Hodler ever see my keys?';

  @override
  String get landingFaq2A =>
      'No. Wallet connections are watch-only: a descriptor, an extended public key or a single address. Hodler never asks for a seed phrase, a private key or a signature.';

  @override
  String get landingFaq3Q => 'What does it cost?';

  @override
  String get landingFaq3A =>
      'Nothing. Hodler is free and open source. If you self-host, you pay only for the machine it runs on.';

  @override
  String get landingFaq4Q => 'Is the tax figure tax advice?';

  @override
  String get landingFaq4A =>
      'No. Hodler tracks holding periods and shows the fiat amount you could sell tax-free under the period you set. Check your local rules with a qualified adviser.';

  @override
  String get landingFaq5Q => 'Which coins are supported?';

  @override
  String get landingFaq5A =>
      'Bitcoin. Only Bitcoin. No altcoins, no tokens, no “crypto” dashboard.';

  @override
  String get landingGithubTitle => 'Open source, end to end.';

  @override
  String get landingGithubBody =>
      'Read every line before you trust it with a number. Hodler is developed in the open; issues and pull requests are welcome.';

  @override
  String get landingStarGithub => 'Star on GitHub';

  @override
  String get landingReportIssue => 'Report an issue';

  @override
  String get landingSupportTitle => 'Support the project';

  @override
  String get landingSupportBody =>
      'Hodler is free and open source, with no ads, no account and no paywall. If it saves you time, a one-off tip keeps the work going. Nothing in the app is locked behind it.';

  @override
  String get supportCoffeeButton => 'Buy me a coffee';

  @override
  String get landingSupportKofi => 'Ko-fi';

  @override
  String get supportBitcoinButton => 'Donate';

  @override
  String get supportBitcoinTooltip => 'Donate bitcoin';

  @override
  String get donateBitcoinIntro =>
      'Scan the QR code or open your Bitcoin wallet. You can optionally prefill an amount below.';

  @override
  String get donateBitcoinSendWith => 'Send with Bitcoin';

  @override
  String get donateBitcoinOnly => 'BITCOIN ONLY · ON-CHAIN';

  @override
  String get donateBitcoinOpenInWallet => 'Open in wallet';

  @override
  String get donateBitcoinCopyAddress => 'Copy address';

  @override
  String get donateBitcoinPrefillAmount => 'Prefill an amount (optional)';

  @override
  String get donateBitcoinBtcAmount => 'BTC amount';

  @override
  String get donateBitcoinQrLabel => 'Bitcoin donation address QR code';

  @override
  String donateBitcoinPresetBtc(String btc) {
    return '≈ $btc BTC';
  }

  @override
  String get supportKofiButton => 'Support me on Ko-fi';

  @override
  String get supportPatreonButton => 'Support me on Patreon';

  @override
  String get supportLiberapayButton => 'Support me on Liberapay';

  @override
  String get supportWaysButton => 'Ways to support';

  @override
  String get landingFinalTitle => 'See Bitcoin more clearly.';

  @override
  String get landingFinalBody =>
      'Open Hodler, point it at your server, and get your numbers back.';

  @override
  String get landingFinalCta => 'Open Hodler';

  @override
  String get landingGetCta => 'Get Hodler';

  @override
  String get landingGetTitle => 'Run it your way.';

  @override
  String get landingGetBody =>
      'Put the Android app on your phone, start a server in one click, or install Hodler from your home server\'s app store. Every route runs the same open-source code.';

  @override
  String get landingGetMobileTitle => 'Get the mobile app';

  @override
  String get landingGetMobileBody =>
      'The Android app for phones and tablets. Download the APK from GitHub, or let Obtainium install it and keep it updated from the same releases.';

  @override
  String get landingGetDeployTitle => 'Deploy with one click';

  @override
  String get landingGetDeployBody =>
      'A hosting platform starts your own Hodler server with the database and secrets already set up. The instance is yours; the platform only runs the machine.';

  @override
  String get landingGetStoresTitle => 'Available on';

  @override
  String get landingGetStoresBody =>
      'Already run a home server? Install Hodler from its community app store and keep the numbers on hardware you own.';

  @override
  String get landingDesktopTitle => 'Get the desktop app';

  @override
  String get landingDesktopBody =>
      'Installers for Windows, macOS and Linux. The All-in-One edition includes its own local server and database; the Client connects to a server you already run.';

  @override
  String landingDesktopLatestVersion(String version) {
    return 'Latest release $version';
  }

  @override
  String get landingDesktopLatestRelease => 'Latest release on GitHub';

  @override
  String get landingDesktopWindows => 'Windows';

  @override
  String get landingDesktopMacos => 'macOS';

  @override
  String get landingDesktopLinux => 'Linux';

  @override
  String get landingDesktopAllInOneTitle => 'All-in-One';

  @override
  String get landingDesktopRecommended => 'Recommended';

  @override
  String get landingDesktopAllInOneBody =>
      'Hodler desktop plus its own local server and PostgreSQL database. Your portfolio stays on this computer.';

  @override
  String get landingDesktopClientTitle => 'Desktop Client';

  @override
  String get landingDesktopClientBody =>
      'Just the desktop app. Connect it to a Hodler server you already run.';

  @override
  String get landingDesktopArchX64 => 'x64';

  @override
  String get landingDesktopArchArm64 => 'ARM64';

  @override
  String landingDesktopDownload(String format) {
    return 'Download $format';
  }

  @override
  String get landingDesktopChecksums => 'SHA256 checksums';

  @override
  String get landingDesktopAllReleases => 'All releases';

  @override
  String get landingBadgeGetItOn => 'Get it on';

  @override
  String get landingBadgeDeployOn => 'Deploy on';

  @override
  String get landingBadgeAvailableOn => 'Available on';

  @override
  String get landingBadgeComingSoon => 'Coming soon';

  @override
  String get landingBadgeVoteFor => 'Vote for';

  @override
  String get landingSiteFinalBody =>
      'Install the app, start your own server, and get your numbers back.';

  @override
  String get landingFooterSource => 'Source';

  @override
  String get landingFooterBitcoinOnly => 'Bitcoin only.';

  @override
  String get landingFooterImpressum => 'Impressum';

  @override
  String get landingFooterTerms => 'Terms of Use';

  @override
  String get impressumTitle => 'Impressum';

  @override
  String get impressumIntro => 'Operator information for this Hodler instance.';

  @override
  String get impressumOperatorLabel => 'Operator';

  @override
  String get impressumAddressLabel => 'Address';

  @override
  String get impressumContactLabel => 'Contact';

  @override
  String get insights => 'Insights';

  @override
  String get insightsHeadline => 'Understand what moves Bitcoin';

  @override
  String get insightsIntro =>
      'Plain-language context for the number on your dashboard: where the price stands, how the market feels, what a sat is, why the supply shrinks every four years — and what any of it means for your holdings.';

  @override
  String get insightsPromoTitle => 'Learn & Insights';

  @override
  String get insightsPromoBody =>
      'Understand Bitcoin with clear guides, market context, and answers to your questions.';

  @override
  String get insightsPromoAction => 'Explore insights';

  @override
  String get seeAll => 'See all';

  @override
  String get insightsPriceNow => 'Bitcoin price now';

  @override
  String get insightsChange7d => '7 days';

  @override
  String get insightsChange30d => '30 days';

  @override
  String get insightsChange1y => '1 year';

  @override
  String get insightsPriceChartLabel => 'Bitcoin price chart';

  @override
  String get insightsPriceHistoryUnavailable => 'Price history unavailable';

  @override
  String get insightsSentimentTitle => 'Fear & Greed';

  @override
  String get insightsSentimentIntro =>
      'Where the bitcoin crowd sits today, between fear and greed.';

  @override
  String get insightsSentimentNote => 'Source: alternative.me';

  @override
  String get insightsSentimentUnavailable =>
      'No reading right now. It comes back with the next daily update.';

  @override
  String get insightsSentimentMeasured => 'Updated';

  @override
  String get insightsSentimentContrarian =>
      'It describes the crowd, not the price. It is not a signal to trade on.';

  @override
  String get insightsSentimentExtremeFear => 'Extreme fear';

  @override
  String get insightsSentimentFear => 'Fear';

  @override
  String get insightsSentimentNeutral => 'Neutral';

  @override
  String get insightsSentimentGreed => 'Greed';

  @override
  String get insightsSentimentExtremeGreed => 'Extreme greed';

  @override
  String get insightsSentimentExtremeFearMeaning =>
      'Investors are scared and selling. Fear runs highest when prices are falling.';

  @override
  String get insightsSentimentFearMeaning =>
      'Investors are cautious and buying less. Trust in the market is thin.';

  @override
  String get insightsSentimentNeutralMeaning =>
      'Investors are unsure, so the mood pulls neither way.';

  @override
  String get insightsSentimentGreedMeaning =>
      'Investors are confident and buying. Greed runs highest when prices are climbing.';

  @override
  String get insightsSentimentExtremeGreedMeaning =>
      'Investors are euphoric and piling in after a long run-up.';

  @override
  String get insightsNewsTitle => 'Bitcoin news';

  @override
  String get insightsNewsIntro =>
      'Headlines from the Bitcoin feeds this instance follows, merged and refreshed here.';

  @override
  String get insightsNewsEmpty =>
      'No headlines right now. This card fills in as soon as a feed can be reached.';

  @override
  String get insightsYourHoldings => 'Your holdings';

  @override
  String get insightsAverageCost => 'Average cost';

  @override
  String get insightsHoldingsAtPriceTitle => 'Your holdings at any price';

  @override
  String get insightsHoldingsAtPriceIntro =>
      'Drag to see what your bitcoin is worth at another price.';

  @override
  String insightsAtPrice(String price) {
    return 'BTC at $price';
  }

  @override
  String insightsNetInvestedNote(String amount) {
    return 'You put in $amount.';
  }

  @override
  String get insightsHypotheticalNote =>
      'A hypothetical, not a forecast or advice. Bitcoin can fall as well as rise.';

  @override
  String get insightsSatsTitle => 'BTC ↔ Sats Converter';

  @override
  String get insightsSatsIntro =>
      '1 BTC = 100,000,000 sats. Think of sats as the cents of Bitcoin.';

  @override
  String get insightsSatsBitcoinLabel => 'Bitcoin';

  @override
  String get insightsSatsLabel => 'Satoshis';

  @override
  String get insightsSatsFiatLabel => 'Value';

  @override
  String insightsSatsFiatLabelCurrency(String currency) {
    return '$currency value';
  }

  @override
  String get insightsHalvingTitle => 'The halving cycle';

  @override
  String get insightsHalvingIntro =>
      'Every 210,000 blocks — roughly four years — the bitcoin paid to miners halves. New supply shrinks on a schedule nobody can edit.';

  @override
  String get insightsHalvingReward => 'Reward';

  @override
  String get insightsHalvingPriceThen => 'Price then';

  @override
  String get insightsHalvingPriceAfter => '12 months later';

  @override
  String get insightsNextHalving => 'Next halving';

  @override
  String get insightsNextHalvingValue => '≈ 2028 · block 1,050,000';

  @override
  String get insightsConceptsTitle => 'The short version';

  @override
  String get insightsConceptPriceTitle => 'Why the price moves';

  @override
  String get insightsConceptPriceBody =>
      'Bitcoin has no earnings and no management. Its price comes from supply (capped at 21 million coins), demand (ETFs, exchanges, miners, holders), liquidity (interest rates and the dollar) and attention (news, regulation, sentiment). Most sharp moves are demand and leverage, not the supply schedule.';

  @override
  String get insightsConceptSatoshiTitle => 'What is a satoshi?';

  @override
  String get insightsConceptSatoshiBody =>
      'The smallest unit of bitcoin: 0.00000001 BTC. It is named after Satoshi Nakamoto. Prices are quoted per whole coin, but you can own, send and stack fractions — most people never own a full bitcoin.';

  @override
  String get insightsConceptHalvingTitle => 'What is the halving?';

  @override
  String get insightsConceptHalvingBody =>
      'Every 210,000 blocks the reward miners get for producing a block is cut in half, so new bitcoin enters circulation more slowly each cycle. It is code, not policy: no government or company can change the schedule.';

  @override
  String get insightsConceptSupplyTitle => 'Why 21 million?';

  @override
  String get insightsConceptSupplyBody =>
      'The cap is written into the protocol and enforced by every node. Scarcity is fixed in a way no central bank can match — but scarce does not mean stable, and few other markets are priced by so few sellers.';

  @override
  String get insightsConceptSentimentTitle => 'What is the Fear & Greed score?';

  @override
  String get insightsConceptSentimentBody =>
      'A score from 0 to 100 for the bitcoin crowd\'s mood. Low means people are scared and selling; high means they are confident and buying. It says how the crowd feels, not where the price goes next.';

  @override
  String get insightsConceptDashboardTitle => 'How to read your dashboard';

  @override
  String get insightsConceptDashboardBody =>
      'Portfolio value is what your bitcoin is worth at the current price. Net invested is what you paid, fees included. Yearly performance compares value between years, so buying or selling moves it too. Tax-free amount is the part you could sell without tax after your holding period.';

  @override
  String get insightsDisclaimer =>
      'Educational content only. Hodler is not an investment adviser and does not predict prices.';

  @override
  String get insightsAllWalletsHint =>
      'Everything connected to this portfolio. Swipe a wallet to edit or disconnect it.';

  @override
  String get insightsAllExchangesHint =>
      'Everything connected to this portfolio. Swipe an exchange to disconnect it.';

  @override
  String insightsBreakEven(String price) {
    return 'Break-even at $price';
  }

  @override
  String get insightsSatsQuick => 'Try a few amounts';

  @override
  String get privacyDocTitle => 'Privacy Policy';

  @override
  String get privacyDocLastUpdated => 'Last updated: December 2026';

  @override
  String get privacyDocIntro =>
      'Hodler is a self-hostable, open-source Bitcoin portfolio tracker. This policy explains which personal data the Hodler web app and API process, why, and what rights you have under the EU General Data Protection Regulation (GDPR).';

  @override
  String get privacyDocContents => 'Contents';

  @override
  String get privacyDocScopeTitle => 'Who is responsible';

  @override
  String get privacyDocScopeBody =>
      'Personal data is processed by the operator of the Hodler instance you are using. That operator decides on the purposes and means of processing and is the controller within the meaning of Art. 4(7) GDPR.\n\nThe project\'s public landing page and the open-source repository are maintained by the project maintainer. If you run your own Hodler instance, you are the controller for the data stored in it.';

  @override
  String get privacyDocWebsiteTitle => 'When you visit this website';

  @override
  String get privacyDocWebsiteBody =>
      'The web server that delivers Hodler automatically processes the data your browser sends so the page can be served: IP address, date and time of the request, requested file or endpoint, referrer, browser and operating system. The API also records request metadata to detect abuse.\n\nWe use this data to deliver the page, keep the service secure and diagnose faults. The legal basis is Art. 6(1)(f) GDPR (legitimate interest in secure, reliable operation). No profiles are built from it.\n\nServer logs are deleted after 7 days unless a longer period is needed to investigate an attack.';

  @override
  String get privacyDocStorageTitle => 'Cookies and local storage';

  @override
  String get privacyDocStorageBody =>
      'Hodler sets no advertising, analytics or tracking cookies and uses no third-party analytics.\n\nThe web app stores strictly necessary information in your browser: the address of the API you chose, your session token, and your language and theme preference. These entries are required for the app to work (Art. 6(1)(b) GDPR and § 25(2) TDDDG) and are removed when you sign out or clear site data.\n\nBecause no non-essential cookies are used, no consent banner is shown.';

  @override
  String get privacyDocAccountTitle => 'Account and authentication';

  @override
  String get privacyDocAccountBody =>
      'To use a Hodler instance you create an account. We process your email address, a hash of your password and — if you enable it — a TOTP secret for two-factor authentication. Sessions are authorised with a JSON Web Token.\n\nThe legal basis is Art. 6(1)(b) GDPR (performance of the service you requested). Account data is kept until you delete your account; security-relevant logs follow the periods above.\n\nPasswords are stored only as a hash and cannot be read by the operator.';

  @override
  String get privacyDocPortfolioTitle => 'Portfolio and connection data';

  @override
  String get privacyDocPortfolioBody =>
      'Hodler stores what you add or connect so it can calculate your portfolio: manual transactions (amounts, dates, notes), exchange API keys, wallet addresses, extended public keys or watch-only descriptors, and imported on-chain transactions.\n\nExchange API keys are requested read-only. Wallet connections use public addresses, xpubs and descriptors only; Hodler never asks for a seed phrase or a signing device.\n\nThe legal basis is Art. 6(1)(b) GDPR. Imported transaction data is deleted with the connected wallet or exchange and with your account.';

  @override
  String get privacyDocRecipientsTitle => 'Recipients and processors';

  @override
  String get privacyDocRecipientsBody =>
      'Running a Hodler instance can involve these recipients:\n\n- Hosting provider: hosts this instance and processes data on the operator\'s behalf under Art. 28 GDPR.\n- CoinGecko: fetches Bitcoin market prices. Requests contain no account or portfolio data, but the provider sees the IP address of the server or your device.\n- Esplora API (mempool.space by default): looks up on-chain transactions. The addresses you connect are sent to the configured service, which reveals that this instance is watching them.\n- Connected exchanges: only when you connect one. The API key is used to read balances and trades.\n\nNo data is sold. There is no advertising, no analytics and no tracking.';

  @override
  String get privacyDocTransfersTitle => 'Transfers outside the EU/EEA';

  @override
  String get privacyDocTransfersBody =>
      'Some recipients may be based outside the EU/EEA (CoinGecko, GitHub, Buy Me a Coffee, Ko-fi and the configured Esplora provider). A transfer takes place when the instance contacts these services or when you open an external link.\n\nWhere required, transfers are based on an adequacy decision such as the EU-US Data Privacy Framework or on standard contractual clauses (Art. 46 GDPR). If neither applies, the transfer is based on Art. 49(1)(b) GDPR, because it is necessary to provide the service you requested.\n\nSelf-hosting keeps more of this inside your own infrastructure: run the API and a self-hosted Esplora instance, and addresses no longer leave your server.';

  @override
  String get privacyDocRetentionTitle => 'How long data is kept';

  @override
  String get privacyDocRetentionBody =>
      'The operator of the instance configures retention. Unless configured otherwise:\n\n- Account, portfolio and connection data: until you delete them or your account.\n- Session tokens: until they expire or you sign out.\n- Server logs: 7 days.\n- Backups: up to 30 days.\n- Cached prices and market data: minutes to hours; they contain no personal data.\n\nDeleted data may remain in backups until those backups expire.';

  @override
  String get privacyDocSecurityTitle => 'Security';

  @override
  String get privacyDocSecurityBody =>
      'Hodler transmits data over HTTPS, stores exchange API keys encrypted, keeps passwords only as a hash, and protects sessions with signed tokens and optional two-factor authentication. Access to the server is limited to the operator.\n\nNo system is completely secure. If you self-host, the security of the data also depends on how you run and update the instance.';

  @override
  String get privacyDocRightsTitle => 'Your rights';

  @override
  String get privacyDocRightsBody =>
      'Under the GDPR you can request access to your data (Art. 15), rectification (Art. 16), erasure (Art. 17), restriction of processing (Art. 18) and data portability (Art. 20). You can object to processing based on legitimate interests (Art. 21) and withdraw consent at any time with effect for the future (Art. 7(3)).\n\nTo exercise these rights, contact the operator using the address above. If you believe your data is processed unlawfully, you may complain to a supervisory authority (Art. 77), in particular in the EU member state of your habitual residence, your workplace or the place of the alleged infringement.';

  @override
  String get privacyDocObjectTitle => 'Right to object';

  @override
  String get privacyDocObjectBody =>
      'Where processing is based on Art. 6(1)(f) GDPR, you have the right to object at any time on grounds relating to your particular situation. The operator must then stop processing unless it can demonstrate compelling legitimate grounds that outweigh your interests, or the processing serves to assert, exercise or defend legal claims. Objecting to processing that is strictly necessary to run the service may mean the service can no longer be provided.';

  @override
  String get privacyDocAutomatedTitle => 'No automated decisions';

  @override
  String get privacyDocAutomatedBody =>
      'Hodler does not use automated decision-making, including profiling, that produces legal effects or similarly significantly affects you (Art. 22 GDPR). Market sentiment and portfolio figures are informational calculations; they do not decide anything about you.';

  @override
  String get privacyDocProvisionTitle => 'Providing data and children';

  @override
  String get privacyDocProvisionBody =>
      'You provide data voluntarily. Account and connection data is required for portfolio tracking; without it the app cannot work. There is no legal or contractual obligation to provide it.\n\nHodler is not directed at children. The operator does not knowingly process data of children below the age of consent set by the GDPR (16 in Germany, lower where member states provide otherwise).';

  @override
  String get privacyDocChangesTitle => 'Changes to this policy';

  @override
  String get privacyDocChangesBody =>
      'This policy is updated when the processing changes or the law requires it. The date at the top shows the current version. Material changes are announced on this page; if you have an account, the operator should also inform you in the app.';

  @override
  String get privacyDocContactTitle => 'Contact';

  @override
  String get privacyDocContactBody =>
      'Questions about this policy and requests concerning your data go to the operator named above. Technical questions about the open-source project can be raised in the GitHub repository.';

  @override
  String get privacyDocBackToTop => 'Back to top';

  @override
  String get termsDocTitle => 'Terms of Use and Disclaimer';

  @override
  String get termsDocLastUpdated => 'Last updated: December 2026';

  @override
  String get termsDocIntro =>
      'These terms govern the use of this Hodler instance. They describe what the service is, what it does not promise, and the rules that apply while you use it.';

  @override
  String get termsDocContents => 'Contents';

  @override
  String get termsDocScopeTitle => 'Scope and provider';

  @override
  String get termsDocScopeBody =>
      'This service is operated by Assem Hussein (hereinafter “we” or “us”) as a purely open-source project. Use of the web application provided at this instance\'s address (hereinafter “the Service”) is subject exclusively to these Terms of Use.\n\nThe Service is a Bitcoin portfolio tracker that allows users to record their crypto holdings and track their value development.';

  @override
  String get termsDocFreeTitle => 'Free provision and donations';

  @override
  String get termsDocFreeBody =>
      'Use of the Service is free of charge. There is no obligation to pay. Voluntary donations serve exclusively to cover operating costs (server, maintenance) and do not establish any claim to specific features, support, or a specific level of availability of the Service.';

  @override
  String get termsDocAdviceTitle => 'No investment, financial, or tax advice';

  @override
  String get termsDocAdviceBody =>
      'The Service expressly does not constitute investment advice, financial advice, tax advice, or any other form of professional advice. All information, price data, and calculations displayed in the Service are for general information and entertainment purposes only. They are not suitable as a basis for financial decisions.\n\nWe accept no liability for financial losses, lost profits, or other disadvantages arising from the use of the displayed data or decisions derived from it. No guarantee is given for the accuracy, completeness, or timeliness of the displayed price data. For financial and tax questions, please consult a qualified professional advisor.';

  @override
  String get termsDocAsIsTitle => 'Provision “as is”';

  @override
  String get termsDocAsIsBody =>
      'The Service is provided “as is” and “as available.” We make no express or implied warranty regarding the availability, freedom from errors, security, or fitness of the Service for a particular purpose.\n\nWe reserve the right to change, restrict, suspend, or permanently discontinue the Service at any time and without prior notice. There is no claim to a specific duration of availability.';

  @override
  String get termsDocLiabilityTitle => 'Limitation of liability';

  @override
  String get termsDocLiabilityBody =>
      'We are liable without limitation for intent and gross negligence, as well as for injury to life, body, or health.\n\nFor damages caused by slight negligence, we are liable only in the event of a breach of a material contractual obligation (an obligation whose fulfillment is essential to the proper performance of the contract and on whose compliance the user may regularly rely). In such a case, liability is limited to the foreseeable damage typical for the contract.\n\nSince the Service is provided free of charge, liability for slight negligence is limited—to the extent permitted by law—to the amount of donations you have made to us in the last twelve months. For users who have not made any donations, this liability shall be excluded to the extent permitted by law.\n\nWe are in particular not liable for:\n\n- Data loss caused by technical failures, force majeure, or improper use;\n- Failures or malfunctions of third-party services (e.g., API interfaces for price data);\n- Damages arising from your reliance on the accuracy of the displayed data.\n\nThis limitation of liability also applies in favor of our vicarious agents.';

  @override
  String get termsDocUseTitle => 'User obligations and permitted use';

  @override
  String get termsDocUseBody =>
      'You undertake not to misuse the Service. In particular, it is prohibited to:\n\n- Carry out automated scanning, penetration testing, or attacks on the infrastructure;\n- Circumvent or disable security mechanisms;\n- Use the Service in a manner that impairs availability for other users (e.g., excessive load through scripts);\n- Upload or transmit content that is illegal, harmful, or infringes the rights of third parties.\n\nIn the event of violations, we reserve the right to block access to the Service without prior notice.';

  @override
  String get termsDocLicenseTitle =>
      'Open-source license and license disclaimer';

  @override
  String get termsDocLicenseBody =>
      'The source code of this Service is licensed under the GNU Affero General Public License v3.0 (AGPL-3.0). The AGPL-3.0 contains its own disclaimer of warranty and limitation of liability (Sections 15 and 16 of the license), which apply independently of and in addition to these Terms of Use. The legally binding version is the original English text of the AGPL-3.0.\n\nTo the extent the source code is reused by third parties, the terms of the AGPL-3.0 apply. These Terms of Use govern exclusively the use of the web application operated by us (the Service) and not the rights to the software itself.';

  @override
  String get termsDocPrivacyTitle => 'Data protection';

  @override
  String get termsDocPrivacyBody =>
      'The processing of personal data (e.g., email address upon registration, IP address) is carried out in accordance with our Privacy Policy, which is available as a separate document on the website. There you will also find information about your rights under the GDPR.';

  @override
  String get termsDocChangesTitle => 'Changes to these Terms of Use';

  @override
  String get termsDocChangesBody =>
      'We reserve the right to change these Terms of Use with effect for the future, insofar as this is necessary for legal or technical reasons. Registered users will be informed of material changes by email or by a notice on the website. Continued use of the Service after the changes take effect constitutes acceptance.';

  @override
  String get termsDocLawTitle => 'Applicable law and severability clause';

  @override
  String get termsDocLawBody =>
      'German law applies, excluding the UN Convention on Contracts for the International Sale of Goods (CISG).\n\nShould individual provisions of these Terms of Use be or become invalid, the validity of the remaining provisions shall remain unaffected. The statutory provision shall take the place of the invalid provision.';

  @override
  String get termsDocContactTitle => 'Contact';

  @override
  String get termsDocContactBody =>
      'Questions about these Terms of Use and legal requests go to the operator named above. Technical questions about the open-source project can be raised in the GitHub repository.';

  @override
  String get termsDocOpenLicense => 'Read the AGPL-3.0';

  @override
  String get termsDocOpenPrivacy => 'Open the privacy policy';

  @override
  String get termsDocBackToTop => 'Back to top';

  @override
  String get landingFooterPrivacy => 'Privacy';

  @override
  String get landingPrivacyPolicyLink => 'Read the privacy policy';

  @override
  String get insightsWhitepaperEyebrow => 'Bitcoin foundations';

  @override
  String get insightsWhitepaperTitle => 'The Bitcoin white paper';

  @override
  String get insightsWhitepaperSubtitle =>
      'Satoshi Nakamoto · 2008 · Bitcoin: A Peer-to-Peer Electronic Cash System';

  @override
  String get insightsLevelNonTechnical => 'Non-Technical';

  @override
  String get insightsLevelTechnical => 'Technical';

  @override
  String get insightsSectionExpand => 'Show section';

  @override
  String get insightsSectionCollapse => 'Hide section';

  @override
  String get insightsWhitepaperSimpleEyebrow => 'The big idea · ELI5';

  @override
  String get insightsWhitepaperTechnicalEyebrow =>
      'Abstract · Technical summary';

  @override
  String get insightsWhitepaperSimpleSummary =>
      'Imagine a shared notebook for money that lots of people keep a copy of. You can send digital money directly to someone else, without a bank keeping the notebook for you. Bitcoin’s big idea is a way for those people to agree on which payments happened, so the same money cannot be spent twice.';

  @override
  String get insightsWhitepaperTechnicalSummary =>
      'The white paper proposes a peer-to-peer electronic cash system that prevents double-spending without a trusted financial intermediary. Digital signatures authorize transfers; a distributed timestamp server orders transactions into a hash-linked proof-of-work chain. Nodes converge on the valid chain representing the greatest cumulative proof of work, under an honest-majority hash-power assumption.';

  @override
  String get insightsWhitepaperSimpleStep1 => 'You sign a payment';

  @override
  String get insightsWhitepaperSimpleStep2 => 'The network checks it';

  @override
  String get insightsWhitepaperSimpleStep3 => 'Miners group payments';

  @override
  String get insightsWhitepaperSimpleStep4 => 'A block joins the history';

  @override
  String get insightsWhitepaperTechnicalStep1 => 'Sign transaction inputs';

  @override
  String get insightsWhitepaperTechnicalStep2 => 'Broadcast & validate';

  @override
  String get insightsWhitepaperTechnicalStep3 => 'Construct proof of work';

  @override
  String get insightsWhitepaperTechnicalStep4 => 'Extend the valid chain';

  @override
  String get insightsWhitepaperSimpleKeyReference => '§2 · Transactions';

  @override
  String get insightsWhitepaperSimpleKeyTitle => 'Your key approves a payment';

  @override
  String get insightsWhitepaperSimpleKeyText =>
      'Your wallet uses a secret key to approve a payment, like a special signature only you can make. Everyone can check the signature without knowing your secret. It proves permission to spend, not your real-world identity.';

  @override
  String get insightsWhitepaperSimpleNotebookReference =>
      '§3–5 · Time & agreement';

  @override
  String get insightsWhitepaperSimpleNotebookTitle =>
      'Everyone checks the same notebook';

  @override
  String get insightsWhitepaperSimpleNotebookText =>
      'Payments are grouped into pages called blocks. Each page points back to the one before it. People running Bitcoin check the rules themselves. If two versions appear, they follow the valid history with the most total mining work—not simply the most pages.';

  @override
  String get insightsWhitepaperSimpleWorkReference =>
      '§4 & §6 · Work & rewards';

  @override
  String get insightsWhitepaperSimpleWorkTitle =>
      'Adding a page takes real work';

  @override
  String get insightsWhitepaperSimpleWorkText =>
      'Miners make lots of guesses to solve a difficult number puzzle. The winner can add a block and collect new bitcoin plus payment fees. Rewriting old pages means doing that work again and catching up with everyone else, which makes cheating difficult.';

  @override
  String get insightsWhitepaperSimpleChangeReference =>
      '§7–9 · Storage & payments';

  @override
  String get insightsWhitepaperSimpleChangeTitle =>
      'Payments can include change';

  @override
  String get insightsWhitepaperSimpleChangeText =>
      'Like paying with a larger note and getting change, a Bitcoin payment can spend earlier amounts, pay someone, and send the leftover back to you. The paper also explains ways to save storage and how a lightweight wallet can check a payment with less data, but with weaker guarantees than checking everything itself.';

  @override
  String get insightsWhitepaperSimplePrivacyReference => '§10 · Privacy';

  @override
  String get insightsWhitepaperSimplePrivacyTitle =>
      'Public payments, not a private diary';

  @override
  String get insightsWhitepaperSimplePrivacyText =>
      'The payment history is public, but it uses keys instead of names. That does not make Bitcoin anonymous: payments can be connected to one another, and sometimes to a person. The paper suggests using new keys to make linking payments harder.';

  @override
  String get insightsWhitepaperSimpleSecurityReference => '§11–12 · Security';

  @override
  String get insightsWhitepaperSimpleSecurityTitle =>
      'More blocks mean more confidence';

  @override
  String get insightsWhitepaperSimpleSecurityText =>
      'A payment becomes harder to undo as more blocks are added after it. This is not a promise that cheating is impossible. The paper’s security argument assumes honest miners control more computing power than an attacker. It is about secure payments—not predicting Bitcoin’s price.';

  @override
  String get insightsWhitepaperTechnicalKeyReference => '§2 · Transactions';

  @override
  String get insightsWhitepaperTechnicalKeyTitle =>
      'Digital signatures & ownership';

  @override
  String get insightsWhitepaperTechnicalKeyText =>
      'The paper models a coin as a chain of digital signatures. Each owner signs a hash of the preceding transaction and the next owner’s public key. Signatures establish authorization, but cannot independently establish that an input has not already been spent; transaction ordering requires network consensus.';

  @override
  String get insightsWhitepaperTechnicalNotebookReference =>
      '§3–5 · Time & agreement';

  @override
  String get insightsWhitepaperTechnicalNotebookTitle =>
      'Timestamping & chain selection';

  @override
  String get insightsWhitepaperTechnicalNotebookText =>
      'Hash-linked blocks commit to transaction history. Nodes validate transactions and proof of work, then extend the valid chain with the greatest cumulative work. The paper’s “longest chain” terminology refers to accumulated proof of work, not an unconditional preference for block count. Competing branches may temporarily coexist before additional work resolves them.';

  @override
  String get insightsWhitepaperTechnicalWorkReference =>
      '§4 & §6 · Work & rewards';

  @override
  String get insightsWhitepaperTechnicalWorkTitle =>
      'Proof of work & economic incentives';

  @override
  String get insightsWhitepaperTechnicalWorkText =>
      'Miners search for a nonce whose block hash satisfies the difficulty target. Altering a historical block requires recomputing its proof of work and that of subsequent blocks, then overtaking the honest chain. Newly issued coins and transaction fees incentivize participation; the paper anticipates a transition toward fee-funded rewards.';

  @override
  String get insightsWhitepaperTechnicalChangeReference =>
      '§7–9 · Storage & payments';

  @override
  String get insightsWhitepaperTechnicalChangeTitle =>
      'Merkle proofs & transaction structure';

  @override
  String get insightsWhitepaperTechnicalChangeText =>
      'Merkle trees permit transaction inclusion proofs and pruning of old transaction data. Simplified Payment Verification uses block headers and Merkle branches rather than full validation, providing weaker assurances against an attacker. Multiple inputs and outputs allow value aggregation and change; inputs consume previously unspent transaction outputs.';

  @override
  String get insightsWhitepaperTechnicalPrivacyReference => '§10 · Privacy';

  @override
  String get insightsWhitepaperTechnicalPrivacyTitle =>
      'Pseudonymity & linkability';

  @override
  String get insightsWhitepaperTechnicalPrivacyText =>
      'Privacy relies on separating public keys from real-world identities rather than concealing the transaction graph. New key pairs reduce direct linkage, but multi-input transactions and other observable relationships can reveal common ownership. The proposed model does not guarantee anonymity.';

  @override
  String get insightsWhitepaperTechnicalSecurityReference =>
      '§11–12 · Security';

  @override
  String get insightsWhitepaperTechnicalSecurityTitle =>
      'Probabilistic settlement & assumptions';

  @override
  String get insightsWhitepaperTechnicalSecurityText =>
      'The attacker analysis models a race between honest and adversarial proof-of-work chains. When the attacker’s hash-power share is below the honest share, the probability of catching up decreases with confirmation depth under the paper’s assumptions. Confirmations provide probabilistic, not absolute, finality; the analysis does not establish market value or investment returns.';

  @override
  String get insightsWhitepaperSimpleTakeaway =>
      'Bitcoin replaces a single trusted bookkeeper with a public history, independently checked rules, and mining work that makes rewriting that history difficult.';

  @override
  String get insightsWhitepaperTechnicalTakeaway =>
      'The contribution is the combination of signature-based authorization, proof-of-work timestamping, independent validation, and incentives to achieve probabilistic consensus without a central intermediary.';

  @override
  String get insightsWhitepaperKeyTakeaway => 'Key takeaway:';

  @override
  String get insightsWhitepaperReadOriginal => 'Read the original';

  @override
  String get insightsWhitepaperDiagramSimple1 =>
      'Only your secret key can approve your payment.';

  @override
  String get insightsWhitepaperDiagramSimple2 =>
      'Each new page is linked to the page before it.';

  @override
  String get insightsWhitepaperDiagramSimple3 =>
      'Miners try many guesses to earn the next block.';

  @override
  String get insightsWhitepaperDiagramSimple4 =>
      'Pay someone and return the leftover to your wallet.';

  @override
  String get insightsWhitepaperDiagramSimple5 =>
      'Names are hidden, but payments can still be linked.';

  @override
  String get insightsWhitepaperDiagramSimple6 =>
      'More blocks after a payment build more confidence.';

  @override
  String get insightsWhitepaperDiagramTechnical1 =>
      'A private key signs; the public key verifies.';

  @override
  String get insightsWhitepaperDiagramTechnical2 =>
      'Each block commits to the preceding block’s hash.';

  @override
  String get insightsWhitepaperDiagramTechnical3 =>
      'Many nonce attempts; only a valid hash meets the target.';

  @override
  String get insightsWhitepaperDiagramTechnical4 =>
      'Inputs fund a payment output and a change output.';

  @override
  String get insightsWhitepaperDiagramTechnical5 =>
      'Public keys are visible; identity links may still emerge.';

  @override
  String get insightsWhitepaperDiagramTechnical6 =>
      'Later proof of work makes rewriting history harder.';

  @override
  String get insightsLightningEyebrow => 'Beyond the base chain';

  @override
  String get insightsLightningTitle => 'The Lightning Network';

  @override
  String get insightsLightningSubtitle =>
      'Same bitcoin. A different way to pay.';

  @override
  String get insightsLightningSimpleSummary =>
      'Lightning lets you send real bitcoin through payment channels instead of recording every payment on Bitcoin’s main chain. Think of a shared tab: you set aside bitcoin, update who owns what as you pay, and settle the final balance on-chain when the channel closes. It is not a new coin.';

  @override
  String get insightsLightningTechnicalSummary =>
      'Lightning is a Bitcoin layer-2 protocol built from bidirectional payment channels. An on-chain funding output backs off-chain commitment updates. Multi-hop payments commonly use hash time-locked contracts (HTLCs) and onion routing to condition forwarding on a recipient’s payment secret, without publishing each transfer to the base chain.';

  @override
  String get insightsLightningSimpleStage1Title => 'Open a shared tab';

  @override
  String get insightsLightningSimpleStage1Text =>
      'A channel locks bitcoin in an on-chain transaction. With a self-custodial Lightning wallet, you control your keys; some wallets manage channels for you.';

  @override
  String get insightsLightningSimpleStage2Title =>
      'Send sats through the network';

  @override
  String get insightsLightningSimpleStage2Text =>
      'Payments update channel balances. You do not need a direct channel to every person: a payment can travel through connected channels, with small routing fees.';

  @override
  String get insightsLightningSimpleStage3Title => 'Settle on Bitcoin';

  @override
  String get insightsLightningSimpleStage3Text =>
      'Closing the channel returns the final balances on-chain. Many payments can happen between opening and closing, without a separate on-chain transaction each time.';

  @override
  String get insightsLightningTechnicalStage1Title => 'Fund a channel';

  @override
  String get insightsLightningTechnicalStage1Text =>
      'A funding transaction typically creates a 2-of-2 multisignature output. Commitment transactions represent the peers’ balances; revocation mechanisms deter publication of obsolete states.';

  @override
  String get insightsLightningTechnicalStage2Title =>
      'Update & route off-chain';

  @override
  String get insightsLightningTechnicalStage2Text =>
      'Peers exchange signed state updates. Multi-hop HTLCs link conditional transfers across channels; the recipient’s preimage enables settlement along the route. Routing fees and directional liquidity constrain paths.';

  @override
  String get insightsLightningTechnicalStage3Title =>
      'Close & enforce on-chain';

  @override
  String get insightsLightningTechnicalStage3Text =>
      'A cooperative close settles agreed balances. A unilateral close publishes a commitment transaction and may involve timelocks and additional transactions, with on-chain fees and delayed spendability.';

  @override
  String get insightsLightningSimpleRouting =>
      'Alice can pay a shop through a connected relay. The relay forwards the payment—it does not receive the shop’s money as its own.';

  @override
  String get insightsLightningTechnicalRouting =>
      'A multi-hop payment shifts local balances on each channel. HTLC conditions coordinate settlement; onion routing limits each forwarding node’s view, but does not guarantee anonymity.';

  @override
  String get insightsLightningTradeoffTitle => 'The trade-offs';

  @override
  String get insightsLightningSimpleTradeoff =>
      'Fast does not mean guaranteed: a route needs enough spendable balance in the right direction. Payments can fail, and fees vary. Self-custodial channels need monitoring (or a watchtower); a forced close can delay access to funds. A custodial wallet adds trust in its provider.';

  @override
  String get insightsLightningTechnicalTradeoff =>
      'Success depends on directional channel liquidity, reachable peers, and route constraints. Receiving requires inbound liquidity. Non-custodial users must monitor for revoked commitments or delegate monitoring to a watchtower. Custodial balances are claims on a provider, not independently controlled channel funds.';

  @override
  String get insightsLightningResources => 'Lightning resources';

  @override
  String get insightsLightningSpeedTitle => 'Speed';

  @override
  String get insightsLightningSpeedText =>
      'Lightning payments often complete in seconds; on-chain confirmation depends on block inclusion.';

  @override
  String get insightsLightningFeesTitle => 'Fees';

  @override
  String get insightsLightningFeesText =>
      'Routing fees are often small, not always zero. Opening and closing channels incurs on-chain fees.';

  @override
  String get insightsLightningBestSuitedTitle => 'Best suited to';

  @override
  String get insightsLightningBestSuitedText =>
      'Frequent, smaller payments. Large transfers may be constrained by available route liquidity.';

  @override
  String get insightsLightningAlice => 'Alice';

  @override
  String get insightsLightningRelay => 'Relay';

  @override
  String get insightsLightningShop => 'Shop';

  @override
  String get insightsLightningSimpleAliceDetail => 'Your wallet';

  @override
  String get insightsLightningSimpleRelayDetail => 'Connected wallet';

  @override
  String get insightsLightningSimpleShopDetail => 'Gets your sats';

  @override
  String get insightsLightningTechnicalAliceDetail => 'Sender';

  @override
  String get insightsLightningTechnicalRelayDetail => 'Forwarding node';

  @override
  String get insightsLightningTechnicalShopDetail => 'Recipient';

  @override
  String get insightsLightningSimpleChannel1 => 'Channel 1';

  @override
  String get insightsLightningSimpleChannel2 => 'Channel 2';

  @override
  String get insightsLightningTechnicalChannel1 => 'HTLC · hop 1';

  @override
  String get insightsLightningTechnicalChannel2 => 'HTLC · hop 2';

  @override
  String get insightsLightningSimpleDiagramNote =>
      'No direct Alice-to-shop channel needed';

  @override
  String get insightsLightningTechnicalDiagramNote =>
      'Off-chain updates · on-chain enforcement';

  @override
  String get insightsLightningDiagramAria =>
      'Alice pays a shop through a relay using two connected Lightning channels';

  @override
  String get authPasswordChangeStartFailed =>
      'The server asked for a new password but did not start the change. Please sign in again.';

  @override
  String get authPasswordChangeExpired =>
      'The time to choose a new password has run out. Sign in with your temporary password again.';

  @override
  String get authPasswordChangeFailed =>
      'Your new password could not be saved. Please try again.';

  @override
  String get passwordChangeRequiredTitle => 'Choose a new password';

  @override
  String get passwordChangeRequiredDescription =>
      'You signed in with a temporary password from your administrator. Choose your own password to continue.';

  @override
  String get passwordPolicyHint =>
      'At least 8 characters with an uppercase letter, a lowercase letter, a digit and a symbol. It must differ from the temporary password.';

  @override
  String get passwordChangeRequiredSubmit => 'Save and continue';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountDescription =>
      'This permanently deletes your account and all of its data: portfolio, wallets, transactions, exchange connections and settings. This cannot be undone.';

  @override
  String get deleteAccountTwoFactorCode => 'Authenticator or recovery code';

  @override
  String get deleteAccountTwoFactorCodeOptional =>
      'Authenticator code (if two-factor is on)';

  @override
  String get deleteAccountConfirm => 'Delete permanently';

  @override
  String get deleteAccountInvalidCredentials =>
      'The password or two-factor code is incorrect.';

  @override
  String get deleteAccountFailed =>
      'Your account could not be deleted. Please try again.';

  @override
  String get deleteAccountSuccess =>
      'Your account and all of its data were deleted.';

  @override
  String get administration => 'Administration';

  @override
  String get adminUsers => 'Users';

  @override
  String get adminMarketFeeds => 'News and fear & greed index';

  @override
  String get adminMarketFeedsDescription =>
      'Shows bitcoin headlines and the market sentiment index from third-party services. Turn off so the server only contacts your Esplora API and the price sources.';

  @override
  String get adminForbidden => 'Only administrators can do this.';

  @override
  String get adminLoadUsersFailed => 'The users could not be loaded.';

  @override
  String get adminActionFailed =>
      'The change could not be saved. Please try again.';

  @override
  String get adminLoadSettingsFailed =>
      'The instance settings could not be loaded.';

  @override
  String get adminSaveSettingsFailed =>
      'The instance settings could not be saved.';

  @override
  String get adminTemporaryPasswordTitle => 'Temporary password';

  @override
  String get adminTemporaryPasswordNote =>
      'This password is shown only once. Share it securely: the user must choose a new password at their first sign-in.';

  @override
  String get adminCopyPassword => 'Copy password';

  @override
  String get adminAddUser => 'Add user';

  @override
  String get adminAddUserDescription =>
      'The account gets a temporary password that you hand over. The user chooses their own password at the first sign-in.';

  @override
  String get adminAdministrator => 'Administrator';

  @override
  String get adminAdministratorDescription =>
      'Can manage users and instance settings.';

  @override
  String get adminCreateUser => 'Create user';

  @override
  String get adminResetPassword => 'Reset password';

  @override
  String adminResetPasswordConfirm(String email) {
    return 'Issue a new temporary password for $email? Their current password stops working and they must choose a new one at the next sign-in.';
  }

  @override
  String get adminDeleteUser => 'Delete user';

  @override
  String adminDeleteUserConfirm(String email) {
    return 'Delete $email permanently? All of their data (portfolio, wallets, transactions, exchange connections and settings) is deleted. This cannot be undone.';
  }

  @override
  String get adminRoleGranted => 'The user is now an administrator.';

  @override
  String get adminRoleRemoved => 'The user is no longer an administrator.';

  @override
  String get adminUserDeleted => 'The user and all of their data were deleted.';

  @override
  String get adminYou => 'You';

  @override
  String get adminBadgeAdmin => 'Admin';

  @override
  String get adminBadgeMustChangePassword => 'Must change password';

  @override
  String get adminBadgeTwoFactor => '2FA';

  @override
  String get adminUserActions => 'User actions';

  @override
  String get adminMakeAdmin => 'Make administrator';

  @override
  String get adminRemoveAdmin => 'Remove administrator';

  @override
  String get desktopStartingTitle => 'Starting Hodler';

  @override
  String get desktopStartingBody =>
      'Setting up the local server and database. The first launch can take a moment.';

  @override
  String get desktopStagePreparing => 'Preparing…';

  @override
  String get desktopStageInitializingDatabase =>
      'Initializing the local database…';

  @override
  String get desktopStageStartingDatabase => 'Starting the local database…';

  @override
  String get desktopStageStartingApi => 'Starting the Hodler server…';

  @override
  String get desktopStageWaitingForServer =>
      'Waiting for the server to be ready…';

  @override
  String get desktopStageStopping => 'Stopping the local server…';

  @override
  String get desktopStartupFailedTitle => 'Hodler could not start';

  @override
  String get desktopStartupFailedBody => 'The local server did not start.';

  @override
  String get desktopLogsLabel => 'Logs are saved in:';

  @override
  String get desktopRetry => 'Try again';

  @override
  String get desktopQuit => 'Quit';

  @override
  String get desktopUpdateAvailable => 'Update available';

  @override
  String desktopUpdateAvailableWithVersion(String version) {
    return 'Hodler $version is available.';
  }

  @override
  String get desktopUpdateUpgrade => 'Upgrade';

  @override
  String get desktopUpdateDownloading => 'Downloading update…';

  @override
  String get desktopUpdateInstalling => 'Installing update…';

  @override
  String get desktopUpdateRestarting =>
      'Hodler will restart to finish the update.';

  @override
  String get desktopUpdateFailed =>
      'The update could not be installed. Try again or download it from GitHub Releases.';

  @override
  String get desktopUpdateRetry => 'Retry';

  @override
  String get desktopCheckForUpdates => 'Check for updates';

  @override
  String get desktopUpToDate => 'Hodler is up to date';

  @override
  String get desktopCheckingForUpdates => 'Checking for updates…';

  @override
  String get desktopUpdatesDescription =>
      'Hodler checks GitHub Releases for desktop updates.';

  @override
  String get updates => 'Updates';
}
