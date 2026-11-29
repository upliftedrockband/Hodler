import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fa.dart';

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
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fa'),
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'Hodler'**
  String get appTitle;

  /// Login button text
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// Email field label
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// Password field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// Email field hint text
  ///
  /// In en, this message translates to:
  /// **'example@mail.com'**
  String get emailHint;

  /// Password field hint text
  ///
  /// In en, this message translates to:
  /// **'********'**
  String get passwordHint;

  /// Create account button text
  ///
  /// In en, this message translates to:
  /// **'Create New Account'**
  String get createNewAccount;

  /// Form validation error message
  ///
  /// In en, this message translates to:
  /// **'Ups, am afraid this is not enough..'**
  String get validationErrorInvalid;

  /// Password validation message
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters long'**
  String get passwordValidation;

  /// Email validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get emailValidation;

  /// Loading message
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// Settings page title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Personal information section header
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInformation;

  /// Profile details menu item
  ///
  /// In en, this message translates to:
  /// **'Profile Details'**
  String get profileDetails;

  /// Security section header
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// Change password menu item
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// Two-factor authentication menu item
  ///
  /// In en, this message translates to:
  /// **'Two-Factor Authentication'**
  String get twoFactorAuth;

  /// Biometric login switch item
  ///
  /// In en, this message translates to:
  /// **'Biometric Login'**
  String get biometricLogin;

  /// Subtitle for the biometric login switch
  ///
  /// In en, this message translates to:
  /// **'Unlock the app with your fingerprint or face.'**
  String get biometricLoginDescription;

  /// Shown when the device has no usable biometric authenticator
  ///
  /// In en, this message translates to:
  /// **'Biometric login isn\'t available on this device.'**
  String get biometricLoginUnavailable;

  /// System prompt reason while turning biometric login on
  ///
  /// In en, this message translates to:
  /// **'Confirm your identity to enable biometric login'**
  String get biometricLoginEnableReason;

  /// Confirmation that biometric login was enabled
  ///
  /// In en, this message translates to:
  /// **'Biometric login enabled'**
  String get biometricLoginEnabled;

  /// Confirmation that biometric login was disabled
  ///
  /// In en, this message translates to:
  /// **'Biometric login disabled'**
  String get biometricLoginDisabled;

  /// Shown when biometric authentication does not succeed
  ///
  /// In en, this message translates to:
  /// **'Biometric authentication failed. Please try again.'**
  String get biometricLoginFailed;

  /// Title of the biometric lock screen
  ///
  /// In en, this message translates to:
  /// **'Unlock Hodler'**
  String get biometricUnlockTitle;

  /// System prompt reason shown while unlocking the app
  ///
  /// In en, this message translates to:
  /// **'Verify your identity to access your portfolio'**
  String get biometricUnlockReason;

  /// Button that starts the biometric unlock
  ///
  /// In en, this message translates to:
  /// **'Unlock with biometrics'**
  String get biometricUnlockButton;

  /// App preferences section header
  ///
  /// In en, this message translates to:
  /// **'App Preferences'**
  String get appPreferences;

  /// Appearance menu item
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// Language menu item
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Display currency menu item
  ///
  /// In en, this message translates to:
  /// **'Display Currency'**
  String get displayCurrency;

  /// Support and legal section header
  ///
  /// In en, this message translates to:
  /// **'Support & Legal'**
  String get supportAndLegal;

  /// Help center menu item
  ///
  /// In en, this message translates to:
  /// **'Help Center'**
  String get helpCenter;

  /// Privacy policy menu item
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// App version label
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get appVersion;

  /// Logout button text
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// Search languages hint
  ///
  /// In en, this message translates to:
  /// **'Search languages'**
  String get searchLanguages;

  /// No languages found message
  ///
  /// In en, this message translates to:
  /// **'No languages found'**
  String get noLanguagesFound;

  /// No currencies found message
  ///
  /// In en, this message translates to:
  /// **'No currencies found'**
  String get noCurrenciesFound;

  /// Language update success message
  ///
  /// In en, this message translates to:
  /// **'Language updated successfully'**
  String get languageUpdated;

  /// Currency update success message
  ///
  /// In en, this message translates to:
  /// **'Currency updated successfully'**
  String get currencyUpdated;

  /// Error message shown when changing the display currency fails
  ///
  /// In en, this message translates to:
  /// **'Failed to change display currency'**
  String get failedToChangeDisplayCurrency;

  /// Theme update success message
  ///
  /// In en, this message translates to:
  /// **'Theme updated successfully'**
  String get themeUpdated;

  /// Profile update success message
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileUpdated;

  /// Password change success message
  ///
  /// In en, this message translates to:
  /// **'Password changed successfully'**
  String get passwordChanged;

  /// Error message
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String error(String message);

  /// Error message when settings service is not initialized
  ///
  /// In en, this message translates to:
  /// **'Settings service not available'**
  String get settingsServiceNotAvailable;

  /// Portfolio value label
  ///
  /// In en, this message translates to:
  /// **'Portfolio Value'**
  String get portfolioValue;

  /// Portfolio overview section title
  ///
  /// In en, this message translates to:
  /// **'Portfolio Overview'**
  String get portfolioOverview;

  /// Last updated label
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get lastUpdated;

  /// Today label for dates
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// Transactions tab label
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactions;

  /// No transactions message
  ///
  /// In en, this message translates to:
  /// **'No transactions'**
  String get noTransactions;

  /// Add transaction title
  ///
  /// In en, this message translates to:
  /// **'Add Transaction'**
  String get addTransaction;

  /// Update transaction button
  ///
  /// In en, this message translates to:
  /// **'Update Transaction'**
  String get updateTransaction;

  /// Delete transaction button
  ///
  /// In en, this message translates to:
  /// **'Delete Transaction'**
  String get deleteTransaction;

  /// Confirm deletion dialog title
  ///
  /// In en, this message translates to:
  /// **'Confirm Deletion'**
  String get confirmDeletion;

  /// Delete transaction confirmation message
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this transaction?'**
  String get deleteTransactionConfirm;

  /// Cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Delete button
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// Save button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Edit button text
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// Button that opens the note editor for an on-chain transaction
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get editNote;

  /// Notes section label
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// Next button
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// Back button
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// Connect button text on server selection
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// Disconnect button
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// Transaction details title
  ///
  /// In en, this message translates to:
  /// **'Transaction Details'**
  String get transactionDetails;

  /// Fiat price label
  ///
  /// In en, this message translates to:
  /// **'Fiat Price'**
  String get fiatPrice;

  /// Confirm delete transaction message
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this transaction?'**
  String get confirmDeleteTransaction;

  /// Connect Bitcoin wallet title
  ///
  /// In en, this message translates to:
  /// **'Connect Bitcoin Wallet'**
  String get connectBitcoinWallet;

  /// Sync from Bitcoin wallet button
  ///
  /// In en, this message translates to:
  /// **'Sync From Bitcoin Wallet'**
  String get syncFromBitcoinWallet;

  /// Import from exchange button
  ///
  /// In en, this message translates to:
  /// **'Import From Exchange'**
  String get importFromExchange;

  /// No description provided for @selectExchangeHint.
  ///
  /// In en, this message translates to:
  /// **'Select the exchange you want to connect'**
  String get selectExchangeHint;

  /// No wallets connected message
  ///
  /// In en, this message translates to:
  /// **'No wallets connected yet.'**
  String get noWalletsConnected;

  /// Connect first wallet prompt
  ///
  /// In en, this message translates to:
  /// **'Connect your first wallet to get started!'**
  String get connectFirstWallet;

  /// No exchanges connected message
  ///
  /// In en, this message translates to:
  /// **'No exchanges connected yet.'**
  String get noExchangesConnected;

  /// Disconnect wallet title
  ///
  /// In en, this message translates to:
  /// **'Disconnect Wallet'**
  String get disconnectWallet;

  /// Disconnect exchange title
  ///
  /// In en, this message translates to:
  /// **'Disconnect Exchange'**
  String get disconnectExchange;

  /// Copied to clipboard message
  ///
  /// In en, this message translates to:
  /// **'Copied!'**
  String get copied;

  /// Address copied notification
  ///
  /// In en, this message translates to:
  /// **'Address copied!'**
  String get addressCopied;

  /// Label copied to clipboard message
  ///
  /// In en, this message translates to:
  /// **'{label} copied!'**
  String labelCopied(String label);

  /// Validation message for wallet form
  ///
  /// In en, this message translates to:
  /// **'Please enter both address and name'**
  String get pleaseEnterAddressAndName;

  /// Instruction to choose avatar
  ///
  /// In en, this message translates to:
  /// **'Tap to choose a wallet avatar'**
  String get tapToChooseAvatar;

  /// Save avatar button
  ///
  /// In en, this message translates to:
  /// **'Save Avatar'**
  String get saveAvatar;

  /// Bitcoin price catalog title
  ///
  /// In en, this message translates to:
  /// **'Bitcoin Price Catalog'**
  String get bitcoinPriceCatalog;

  /// Waiting for price updates message
  ///
  /// In en, this message translates to:
  /// **'Waiting for price updates...'**
  String get waitingForPriceUpdates;

  /// Sort button/label
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// Remove button text
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// Warning about removing transactions
  ///
  /// In en, this message translates to:
  /// **'Remove all transactions from this source'**
  String get removeAllTransactions;

  /// Help center coming soon message
  ///
  /// In en, this message translates to:
  /// **'Help Center Page - Coming Soon'**
  String get helpCenterComingSoon;

  /// Privacy policy coming soon message
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy Page - Coming Soon'**
  String get privacyPolicyComingSoon;

  /// Two-factor authentication coming soon message
  ///
  /// In en, this message translates to:
  /// **'Two-Factor Authentication Page - Coming Soon'**
  String get twoFactorAuthComingSoon;

  /// Dark theme option
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// Light theme option
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// System theme option
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// Empty transactions title
  ///
  /// In en, this message translates to:
  /// **'No Transactions'**
  String get noTransactionsTitle;

  /// Empty transactions description
  ///
  /// In en, this message translates to:
  /// **'You still didn\'t add any transactions, start by adding them manually via plus button below or import them automatically from a crypto wallet or an exchange!'**
  String get noTransactionsDescription;

  /// Connected wallets section title
  ///
  /// In en, this message translates to:
  /// **'Connected Wallets'**
  String get connectedWallets;

  /// Connected exchanges section title
  ///
  /// In en, this message translates to:
  /// **'Connected Exchanges'**
  String get connectedExchanges;

  /// No description provided for @connectedExchange.
  ///
  /// In en, this message translates to:
  /// **'Connected Exchange'**
  String get connectedExchange;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// Message to connect exchange for auto sync
  ///
  /// In en, this message translates to:
  /// **'Connect an exchange to automatically sync your transactions!'**
  String get connectExchangeToSync;

  /// Exchange connected success message
  ///
  /// In en, this message translates to:
  /// **'Exchange connected successfully!'**
  String get exchangeConnectedSuccess;

  /// Dashboard navigation label
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// Account/Settings navigation label
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// Name label
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// Balance label
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// Validation message for wallet form
  ///
  /// In en, this message translates to:
  /// **'Please enter both address and name'**
  String get pleaseEnterBothAddressAndName;

  /// Confirm wallet disconnection
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to disconnect this wallet?'**
  String get areYouSureDisconnectWallet;

  /// Connected since date label
  ///
  /// In en, this message translates to:
  /// **'Connected since {date}'**
  String connectedSince(String date);

  /// Filter button/label
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// Sort by label
  ///
  /// In en, this message translates to:
  /// **'Sort By'**
  String get sortBy;

  /// Date label
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// Amount label
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// Type label
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// Ascending sort order
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get ascending;

  /// Descending sort order
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get descending;

  /// Apply button
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// Reset button
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// Filter transactions title
  ///
  /// In en, this message translates to:
  /// **'Filter Transactions'**
  String get filterTransactions;

  /// Transaction type label
  ///
  /// In en, this message translates to:
  /// **'Transaction Type'**
  String get transactionType;

  /// Buy transaction type
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get buy;

  /// Sell transaction type
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get sell;

  /// Sent transaction type
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sent;

  /// Received transaction type
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// All filter option
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// Date range label
  ///
  /// In en, this message translates to:
  /// **'Date Range'**
  String get dateRange;

  /// From label
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// To label
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// Source label
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get source;

  /// Wallet label
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get wallet;

  /// Exchange label
  ///
  /// In en, this message translates to:
  /// **'Exchange'**
  String get exchange;

  /// Manual entry label
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get manual;

  /// Edit transaction title
  ///
  /// In en, this message translates to:
  /// **'Edit Transaction'**
  String get editTransaction;

  /// Bitcoin amount label
  ///
  /// In en, this message translates to:
  /// **'Bitcoin Amount'**
  String get bitcoinAmount;

  /// Fiat amount label
  ///
  /// In en, this message translates to:
  /// **'Fiat Amount'**
  String get fiatAmount;

  /// Fiat currency label
  ///
  /// In en, this message translates to:
  /// **'Fiat Currency'**
  String get fiatCurrency;

  /// Source type label
  ///
  /// In en, this message translates to:
  /// **'Source Type'**
  String get sourceType;

  /// Wallet name label
  ///
  /// In en, this message translates to:
  /// **'Wallet Name'**
  String get walletName;

  /// Wallet address label
  ///
  /// In en, this message translates to:
  /// **'Wallet Address'**
  String get walletAddress;

  /// Exchange name label
  ///
  /// In en, this message translates to:
  /// **'Exchange Name'**
  String get exchangeName;

  /// Transaction added notification
  ///
  /// In en, this message translates to:
  /// **'Transaction added successfully'**
  String get transactionAdded;

  /// Submit button label while the save request is in flight
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get savingTransaction;

  /// Hint for the free-text notes field
  ///
  /// In en, this message translates to:
  /// **'Optional notes…'**
  String get optionalNotesHint;

  /// Shown under the submit button when the save takes more than a few seconds
  ///
  /// In en, this message translates to:
  /// **'The server is taking longer than usual. Hold on.'**
  String get transactionSaveSlow;

  /// Shown in the add/edit transaction form when the save request times out
  ///
  /// In en, this message translates to:
  /// **'The server did not confirm in time. The transaction may not have been saved — check the ledger before adding it again.'**
  String get transactionSaveTimedOut;

  /// Shown in the add/edit transaction form when the server rejects the save
  ///
  /// In en, this message translates to:
  /// **'The transaction could not be saved. Your entries are still here — try again.'**
  String get transactionSaveFailed;

  /// Transaction updated notification
  ///
  /// In en, this message translates to:
  /// **'Transaction updated successfully'**
  String get transactionUpdated;

  /// Transaction deleted notification
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted successfully'**
  String get transactionDeleted;

  /// Validation for transaction type
  ///
  /// In en, this message translates to:
  /// **'Please select a transaction type'**
  String get pleaseSelectTransactionType;

  /// Validation for Bitcoin amount
  ///
  /// In en, this message translates to:
  /// **'Please enter Bitcoin amount'**
  String get pleaseEnterBitcoinAmount;

  /// Validation for fiat amount
  ///
  /// In en, this message translates to:
  /// **'Please enter fiat amount'**
  String get pleaseEnterFiatAmount;

  /// Validation for source type
  ///
  /// In en, this message translates to:
  /// **'Please select source type'**
  String get pleaseSelectSourceType;

  /// Total label
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// Details label
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// Timestamp label
  ///
  /// In en, this message translates to:
  /// **'Timestamp'**
  String get timestamp;

  /// Confirm delete title
  ///
  /// In en, this message translates to:
  /// **'Confirm Delete'**
  String get confirmDelete;

  /// Confirm transaction deletion
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this transaction?'**
  String get areYouSureDeleteTransaction;

  /// Metrics label
  ///
  /// In en, this message translates to:
  /// **'Metrics'**
  String get metrics;

  /// Overview label
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// Total value label
  ///
  /// In en, this message translates to:
  /// **'Total Value'**
  String get totalValue;

  /// Return label
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get returnLabel;

  /// Return on investment label
  ///
  /// In en, this message translates to:
  /// **'ROI'**
  String get roi;

  /// Connect exchange button
  ///
  /// In en, this message translates to:
  /// **'Connect Exchange'**
  String get connectExchange;

  /// Connect wallet button
  ///
  /// In en, this message translates to:
  /// **'Connect Wallet'**
  String get connectWallet;

  /// Enter wallet address hint
  ///
  /// In en, this message translates to:
  /// **'Enter wallet address'**
  String get enterWalletAddress;

  /// Enter wallet name hint
  ///
  /// In en, this message translates to:
  /// **'Enter wallet name'**
  String get enterWalletName;

  /// Finish button
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// Step indicator
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String step(int current, int total);

  /// Select exchange label
  ///
  /// In en, this message translates to:
  /// **'Select Exchange'**
  String get selectExchange;

  /// Enter API key label
  ///
  /// In en, this message translates to:
  /// **'Enter API Key'**
  String get enterApiKey;

  /// No description provided for @enterApiKeyHint.
  ///
  /// In en, this message translates to:
  /// **'You can find your API keys in your exchange account settings'**
  String get enterApiKeyHint;

  /// No description provided for @apiKeyRequired.
  ///
  /// In en, this message translates to:
  /// **'API Key is required'**
  String get apiKeyRequired;

  /// Enter API secret label
  ///
  /// In en, this message translates to:
  /// **'Enter API Secret'**
  String get enterApiSecret;

  /// No description provided for @apiSecretRequired.
  ///
  /// In en, this message translates to:
  /// **'API Secret is required'**
  String get apiSecretRequired;

  /// API key label
  ///
  /// In en, this message translates to:
  /// **'API Key'**
  String get apiKey;

  /// API secret label
  ///
  /// In en, this message translates to:
  /// **'API Secret'**
  String get apiSecret;

  /// Verifying status
  ///
  /// In en, this message translates to:
  /// **'Verifying...'**
  String get verifying;

  /// Verified status
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// Connection failed message
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get connectionFailed;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'weekly'**
  String get weekly;

  /// No description provided for @yearly.
  ///
  /// In en, this message translates to:
  /// **'yearly'**
  String get yearly;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'monthly'**
  String get monthly;

  /// No description provided for @january.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get january;

  /// No description provided for @february.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get february;

  /// No description provided for @march.
  ///
  /// In en, this message translates to:
  /// **'march'**
  String get march;

  /// No description provided for @april.
  ///
  /// In en, this message translates to:
  /// **'april'**
  String get april;

  /// No description provided for @may.
  ///
  /// In en, this message translates to:
  /// **'may'**
  String get may;

  /// No description provided for @june.
  ///
  /// In en, this message translates to:
  /// **'june'**
  String get june;

  /// No description provided for @july.
  ///
  /// In en, this message translates to:
  /// **'july'**
  String get july;

  /// No description provided for @august.
  ///
  /// In en, this message translates to:
  /// **'august'**
  String get august;

  /// No description provided for @september.
  ///
  /// In en, this message translates to:
  /// **'september'**
  String get september;

  /// No description provided for @october.
  ///
  /// In en, this message translates to:
  /// **'october'**
  String get october;

  /// No description provided for @november.
  ///
  /// In en, this message translates to:
  /// **'november'**
  String get november;

  /// No description provided for @december.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get december;

  /// Retry button
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No data message
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noData;

  /// Refresh button
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// Search label
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchCurrencies.
  ///
  /// In en, this message translates to:
  /// **'Search currencies...'**
  String get searchCurrencies;

  /// No description provided for @searchCurrenciesHint.
  ///
  /// In en, this message translates to:
  /// **'Start typing for the currency'**
  String get searchCurrenciesHint;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// Fiat amount range filter label
  ///
  /// In en, this message translates to:
  /// **'Fiat Amount Range'**
  String get fiatAmountRange;

  /// Bitcoin amount range filter label
  ///
  /// In en, this message translates to:
  /// **'Bitcoin Amount Range'**
  String get bitcoinAmountRange;

  /// Filter button with active filter count
  ///
  /// In en, this message translates to:
  /// **'Filter ({count})'**
  String filterWithCount(int count);

  /// Net fiat spent label
  ///
  /// In en, this message translates to:
  /// **'Net Fiat Spent'**
  String get netFiatSpent;

  /// No transactions match filters message
  ///
  /// In en, this message translates to:
  /// **'No transactions match your filters'**
  String get noTransactionsMatchFilters;

  /// Try adjusting filters suggestion
  ///
  /// In en, this message translates to:
  /// **'Try adjusting your filter criteria'**
  String get tryAdjustingFilters;

  /// Transaction source label
  ///
  /// In en, this message translates to:
  /// **'Transaction Source'**
  String get transactionSource;

  /// Date and time label
  ///
  /// In en, this message translates to:
  /// **'Date & Time'**
  String get dateTime;

  /// Date validation message
  ///
  /// In en, this message translates to:
  /// **'When did you buy/sell?'**
  String get whenDidYouBuySell;

  /// Bitcoin amount validation
  ///
  /// In en, this message translates to:
  /// **'How much bitcoin?'**
  String get howMuchBitcoin;

  /// Fiat amount validation
  ///
  /// In en, this message translates to:
  /// **'How much fiat?'**
  String get howMuchFiat;

  /// Wallet name optional field
  ///
  /// In en, this message translates to:
  /// **'Wallet Name (Optional)'**
  String get walletNameOptional;

  /// Connected wallet optional field
  ///
  /// In en, this message translates to:
  /// **'Connected Wallet (Optional)'**
  String get connectedWalletOptional;

  /// Sort transactions title
  ///
  /// In en, this message translates to:
  /// **'Sort Transactions'**
  String get sortTransactions;

  /// Number validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid number'**
  String get pleaseEnterValidNumber;

  /// Connected status label
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// Not synced yet status
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get notSyncedYet;

  /// Confirm wallet disconnect dialog message
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to disconnect this wallet?'**
  String get confirmDisconnectWallet;

  /// Confirm exchange disconnect dialog message
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to disconnect this exchange?'**
  String get confirmDisconnectExchange;

  /// Remove transactions from source checkbox label
  ///
  /// In en, this message translates to:
  /// **'Remove all transactions from this source'**
  String get removeAllTransactionsFromSource;

  /// Last synced label
  ///
  /// In en, this message translates to:
  /// **'Last Synced'**
  String get lastSynced;

  /// Choose exchange title
  ///
  /// In en, this message translates to:
  /// **'Choose Exchange'**
  String get chooseExchange;

  /// Enter API keys label
  ///
  /// In en, this message translates to:
  /// **'Enter API Keys'**
  String get enterApiKeys;

  /// Short choose label
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get choose;

  /// Configure label
  ///
  /// In en, this message translates to:
  /// **'Configure'**
  String get configure;

  /// Enter wallet address and name
  ///
  /// In en, this message translates to:
  /// **'Enter address and name'**
  String get enterAddressAndName;

  /// Checkbox label to treat wallet transactions as investments
  ///
  /// In en, this message translates to:
  /// **'Treat transactions as investments'**
  String get treatTransactionsAsInvestments;

  /// Explanation of the treat transactions as investments option
  ///
  /// In en, this message translates to:
  /// **'Incoming transactions count as buys and outgoing transactions as sells, so this wallet\'s activity is included in your portfolio value and returns.'**
  String get treatTransactionsAsInvestmentsInfo;

  /// Wallet details title
  ///
  /// In en, this message translates to:
  /// **'Wallet Details'**
  String get walletDetails;

  /// Recent transactions label
  ///
  /// In en, this message translates to:
  /// **'Recent Transactions'**
  String get recentTransactions;

  /// Address label
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// Copy address action
  ///
  /// In en, this message translates to:
  /// **'Copy Address'**
  String get copyAddress;

  /// Time period label
  ///
  /// In en, this message translates to:
  /// **'Time Period'**
  String get timePeriod;

  /// Select date range label
  ///
  /// In en, this message translates to:
  /// **'Select Date Range'**
  String get selectDateRange;

  /// Reset filters button
  ///
  /// In en, this message translates to:
  /// **'Reset Filters'**
  String get resetFilters;

  /// Blockchain chain label
  ///
  /// In en, this message translates to:
  /// **'Chain'**
  String get chain;

  /// Status label
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// Transaction hash label
  ///
  /// In en, this message translates to:
  /// **'Transaction Hash'**
  String get transactionHash;

  /// Price per coin label
  ///
  /// In en, this message translates to:
  /// **'Price per Coin'**
  String get pricePerCoin;

  /// Fee label
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get fee;

  /// No fee label
  ///
  /// In en, this message translates to:
  /// **'No fee'**
  String get noFee;

  /// Market price label
  ///
  /// In en, this message translates to:
  /// **'Market Price'**
  String get marketPrice;

  /// Currency label
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// Transaction id label
  ///
  /// In en, this message translates to:
  /// **'Transaction ID'**
  String get transactionId;

  /// Server selection screen title
  ///
  /// In en, this message translates to:
  /// **'Select Server'**
  String get selectServer;

  /// Server selection screen subtitle
  ///
  /// In en, this message translates to:
  /// **'Enter your Hodler server address to connect.'**
  String get selectServerSubtitle;

  /// Server address field label
  ///
  /// In en, this message translates to:
  /// **'Server Address'**
  String get serverAddress;

  /// Server address field hint
  ///
  /// In en, this message translates to:
  /// **'https://your-server.com'**
  String get serverAddressHint;

  /// Change server link on login page
  ///
  /// In en, this message translates to:
  /// **'Change Server'**
  String get changeServer;

  /// Validation error when server address is empty
  ///
  /// In en, this message translates to:
  /// **'Server address is required.'**
  String get serverUrlValidationRequired;

  /// Validation error when server address is invalid
  ///
  /// In en, this message translates to:
  /// **'Enter a valid URL starting with http:// or https://.'**
  String get serverUrlValidationInvalid;

  /// Data management section header
  ///
  /// In en, this message translates to:
  /// **'Data Management'**
  String get dataManagement;

  /// Tax exemption period label
  ///
  /// In en, this message translates to:
  /// **'Tax Exemption Period'**
  String get taxExemptionPeriod;

  /// Option meaning gains are never tax-exempt
  ///
  /// In en, this message translates to:
  /// **'Always taxable'**
  String get taxExemptionAlwaysTaxable;

  /// Explanation shown above the tax exemption period picker
  ///
  /// In en, this message translates to:
  /// **'Choose how long you must hold Bitcoin before a sale is tax-exempt. Select “Always taxable” if gains in your country are never exempt, 0 for no minimum holding period, or a number of years.'**
  String get taxExemptionPeriodDescription;

  /// Selected tax exemption holding period, e.g. '1 year' or '5 years'. Zero means no minimum holding period.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No minimum} =1{1 year} other{{count} years}}'**
  String taxExemptionPeriodYears(int count);

  /// Confirmation shown after the tax exemption period was saved
  ///
  /// In en, this message translates to:
  /// **'Tax exemption period updated'**
  String get taxExemptionPeriodUpdated;

  /// Error shown when saving the tax exemption period fails
  ///
  /// In en, this message translates to:
  /// **'Failed to change the tax exemption period. Please try again.'**
  String get failedToChangeTaxExemptionPeriod;

  /// Backup portfolio menu item
  ///
  /// In en, this message translates to:
  /// **'Backup Portfolio'**
  String get backupPortfolio;

  /// Backup portfolio info text
  ///
  /// In en, this message translates to:
  /// **'Save a copy of your portfolio data as a JSON file'**
  String get backupPortfolioInfo;

  /// Restore portfolio menu item
  ///
  /// In en, this message translates to:
  /// **'Restore Portfolio'**
  String get restorePortfolio;

  /// Restore portfolio info text
  ///
  /// In en, this message translates to:
  /// **'Restore your portfolio from a previously saved backup file'**
  String get restorePortfolioInfo;

  /// Restore from a backup button label
  ///
  /// In en, this message translates to:
  /// **'Restore from a backup'**
  String get restoreFromBackup;

  /// Portfolio backup success message
  ///
  /// In en, this message translates to:
  /// **'Portfolio backup saved successfully'**
  String get portfolioBackupSuccess;

  /// Portfolio restore success message
  ///
  /// In en, this message translates to:
  /// **'Portfolio restored successfully'**
  String get portfolioRestoreSuccess;

  /// Portfolio backup error message
  ///
  /// In en, this message translates to:
  /// **'Failed to backup portfolio'**
  String get portfolioBackupError;

  /// Portfolio restore error message
  ///
  /// In en, this message translates to:
  /// **'Failed to restore portfolio'**
  String get portfolioRestoreError;

  /// Encryption key label
  ///
  /// In en, this message translates to:
  /// **'Encryption Key'**
  String get encryptionKey;

  /// Encryption key hint
  ///
  /// In en, this message translates to:
  /// **'Optional - use if your backup is encrypted'**
  String get encryptionKeyHint;

  /// Select backup file picker title
  ///
  /// In en, this message translates to:
  /// **'Select Backup File'**
  String get selectBackupFile;

  /// Default backup file name
  ///
  /// In en, this message translates to:
  /// **'portfolio-backup.json'**
  String get backupFileName;

  /// Error when loading profile fails
  ///
  /// In en, this message translates to:
  /// **'Failed to load profile'**
  String get failedToLoadProfile;

  /// Error when updating profile fails
  ///
  /// In en, this message translates to:
  /// **'Failed to update profile'**
  String get failedToUpdateProfile;

  /// Error when changing password fails
  ///
  /// In en, this message translates to:
  /// **'Failed to change password'**
  String get failedToChangePassword;

  /// Error when uploading avatar fails
  ///
  /// In en, this message translates to:
  /// **'Failed to upload avatar'**
  String get failedToUploadAvatar;

  /// Current password field label
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get currentPassword;

  /// New password field label
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// Confirm new password field label
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get confirmNewPassword;

  /// Display name field label
  ///
  /// In en, this message translates to:
  /// **'Display Name'**
  String get displayName;

  /// Change avatar button label
  ///
  /// In en, this message translates to:
  /// **'Change Avatar'**
  String get changeAvatar;

  /// Prompt to connect wallet or exchange on empty dashboard
  ///
  /// In en, this message translates to:
  /// **'Connect a wallet or exchange to start tracking your portfolio'**
  String get connectWalletOrExchange;

  /// Help center about section title
  ///
  /// In en, this message translates to:
  /// **'About Hodler'**
  String get helpAboutTitle;

  /// Help center about section body
  ///
  /// In en, this message translates to:
  /// **'Hodler is a privacy-focused Bitcoin portfolio tracker that helps you monitor your investments across wallets and exchanges. Track your BTC holdings, calculate gains and losses, and stay on top of your portfolio.'**
  String get helpAboutBody;

  /// Short introduction shown at the top of the help center
  ///
  /// In en, this message translates to:
  /// **'Answers to the most common questions about Hodler, wallets, exchanges and your portfolio. If you cannot find what you need, open an issue on GitHub.'**
  String get helpCenterIntro;

  /// Help center wallets section title
  ///
  /// In en, this message translates to:
  /// **'Connecting Wallets'**
  String get helpWalletsTitle;

  /// Help center wallets section body
  ///
  /// In en, this message translates to:
  /// **'To connect a Bitcoin wallet:\n1. Tap the + button on the dashboard\n2. Select Wallet\n3. Choose a hardware or software wallet and follow the prompts, or paste your Bitcoin address manually\n4. Give your wallet a name and choose an avatar\nYour wallet balance and transactions will sync automatically.'**
  String get helpWalletsBody;

  /// Help center exchanges section title
  ///
  /// In en, this message translates to:
  /// **'Connecting Exchanges'**
  String get helpExchangesTitle;

  /// Help center exchanges section body
  ///
  /// In en, this message translates to:
  /// **'To connect a crypto exchange:\n1. Tap the + button on the dashboard\n2. Select Exchange\n3. Choose your exchange from the list\n4. Enter your API key and secret\nYour exchange transactions will sync automatically.'**
  String get helpExchangesBody;

  /// Help center dashboard section title
  ///
  /// In en, this message translates to:
  /// **'Understanding the Dashboard'**
  String get helpDashboardTitle;

  /// Help center dashboard section body
  ///
  /// In en, this message translates to:
  /// **'The dashboard gives you a complete overview of your Bitcoin portfolio:\nPortfolio Value - total value of your BTC holdings\nP/L - profit or loss for the selected time period\nChart - visualizes portfolio value over time\nMetrics - key stats like total BTC, average price, net invested\nYearly Performance - annual gains and losses chart'**
  String get helpDashboardBody;

  /// Help center transactions section title
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get helpTransactionsTitle;

  /// Help center transactions section body
  ///
  /// In en, this message translates to:
  /// **'View all your Bitcoin transactions in the Transactions page. You can filter by type, date range, amount, and source. Sort by date or amount. Add manual transactions. Swipe to delete or edit transactions.'**
  String get helpTransactionsBody;

  /// Help center privacy section title
  ///
  /// In en, this message translates to:
  /// **'Privacy & Security'**
  String get helpPrivacyTitle;

  /// Help center privacy section body
  ///
  /// In en, this message translates to:
  /// **'Hodler takes your privacy seriously:\nYour API keys are stored securely and encrypted\nAll data is transmitted over HTTPS\nWe do not track or share your portfolio data\nYou maintain full control of your funds - Hodler is read-only'**
  String get helpPrivacyBody;

  /// Help center support section title
  ///
  /// In en, this message translates to:
  /// **'Need More Help?'**
  String get helpSupportTitle;

  /// Help center support section body
  ///
  /// In en, this message translates to:
  /// **'For additional support, reach out to us on GitHub.'**
  String get helpSupportBody;

  /// Privacy policy last updated date
  ///
  /// In en, this message translates to:
  /// **'Last updated: November 2026'**
  String get privacyLastUpdated;

  /// Privacy policy intro
  ///
  /// In en, this message translates to:
  /// **'Hodler is committed to protecting your privacy. This Privacy Policy explains how we collect, use, and safeguard your information.'**
  String get privacyIntro;

  /// Privacy policy collect section title
  ///
  /// In en, this message translates to:
  /// **'Information We Collect'**
  String get privacyCollectTitle;

  /// Privacy policy collect section body
  ///
  /// In en, this message translates to:
  /// **'We collect only the minimum information necessary:\nAccount Information: Email and password for authentication\nPortfolio Data: Bitcoin addresses, transaction history, exchange API keys\nPreferences: Display currency, theme preference, language selection\nWe do NOT collect personal identification information, location data, device identifiers, or usage analytics.'**
  String get privacyCollectBody;

  /// Privacy policy use section title
  ///
  /// In en, this message translates to:
  /// **'How We Use Your Information'**
  String get privacyUseTitle;

  /// Privacy policy use section body
  ///
  /// In en, this message translates to:
  /// **'Your information is used solely for providing portfolio tracking and visualization, syncing transaction data from connected exchanges, and personalizing your app experience. We never sell, trade, or share your personal information with third parties.'**
  String get privacyUseBody;

  /// Privacy policy security section title
  ///
  /// In en, this message translates to:
  /// **'Data Storage & Security'**
  String get privacySecurityTitle;

  /// Privacy policy security section body
  ///
  /// In en, this message translates to:
  /// **'We implement industry-standard security measures including end-to-end encryption for sensitive data in transit, encrypted storage for API keys and secrets, secure authentication using JWT tokens, and regular security audits.'**
  String get privacySecurityBody;

  /// Privacy policy third party section title
  ///
  /// In en, this message translates to:
  /// **'Third-Party Services'**
  String get privacyThirdPartyTitle;

  /// Privacy policy third party section body
  ///
  /// In en, this message translates to:
  /// **'Hodler integrates with third-party cryptocurrency exchanges solely at your request. Each integration requires explicit authorization via API keys. We only have read-only access to your transaction data.'**
  String get privacyThirdPartyBody;

  /// Privacy policy external links section title
  ///
  /// In en, this message translates to:
  /// **'External Links & Support'**
  String get privacyExternalTitle;

  /// Privacy policy external links section body
  ///
  /// In en, this message translates to:
  /// **'Hodler contains links to external websites, including the project\'s GitHub repository and the Buy Me a Coffee platform. When you open such a link, you leave Hodler and the respective provider\'s privacy policy applies. Hodler does not transmit personal data to these providers; your browser or device connects to them directly. We have no control over the content or data processing of these third-party sites.'**
  String get privacyExternalBody;

  /// Privacy policy rights section title
  ///
  /// In en, this message translates to:
  /// **'Your Rights'**
  String get privacyRightsTitle;

  /// Privacy policy rights section body
  ///
  /// In en, this message translates to:
  /// **'Under GDPR and applicable privacy laws, you have the right to access, correct, or delete your personal data, export your data, and object to data processing. To exercise these rights, contact us through our GitHub repository.'**
  String get privacyRightsBody;

  /// Privacy policy changes section title
  ///
  /// In en, this message translates to:
  /// **'Changes to This Policy'**
  String get privacyChangesTitle;

  /// Privacy policy changes section body
  ///
  /// In en, this message translates to:
  /// **'We may update this Privacy Policy from time to time. We will notify you of any changes by posting the new policy in the app. Continued use of Hodler after changes constitutes acceptance.'**
  String get privacyChangesBody;

  /// Privacy policy contact section title
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get privacyContactTitle;

  /// Privacy policy contact section body
  ///
  /// In en, this message translates to:
  /// **'For questions about this Privacy Policy, please open an issue in our GitHub repository.'**
  String get privacyContactBody;

  /// Current password field hint text
  ///
  /// In en, this message translates to:
  /// **'Enter current password'**
  String get currentPasswordHint;

  /// New password field hint text
  ///
  /// In en, this message translates to:
  /// **'Enter new password'**
  String get newPasswordHint;

  /// Confirm new password field hint text
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPasswordHint;

  /// Validation error: empty current password
  ///
  /// In en, this message translates to:
  /// **'Please enter your current password'**
  String get pleaseEnterCurrentPassword;

  /// Validation error: empty new password
  ///
  /// In en, this message translates to:
  /// **'Please enter a new password'**
  String get pleaseEnterNewPassword;

  /// Validation error: password too short
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get passwordAtLeast8Characters;

  /// Validation error: empty confirm password
  ///
  /// In en, this message translates to:
  /// **'Please confirm your new password'**
  String get pleaseConfirmNewPassword;

  /// Validation error: passwords mismatch
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// Display name field hint text
  ///
  /// In en, this message translates to:
  /// **'Enter your display name'**
  String get enterDisplayName;

  /// Validation error: empty display name
  ///
  /// In en, this message translates to:
  /// **'Please enter a display name'**
  String get pleaseEnterDisplayName;

  /// Avatar upload placeholder message
  ///
  /// In en, this message translates to:
  /// **'Avatar upload coming soon'**
  String get avatarUploadComingSoon;

  /// Yearly performance bar chart title
  ///
  /// In en, this message translates to:
  /// **'Yearly Performance'**
  String get yearlyPerformance;

  /// Tooltip for yearly performance chart info icon
  ///
  /// In en, this message translates to:
  /// **'Net gains/losses per year'**
  String get netGainsLossesPerYear;

  /// Short portfolio section title in dashboard header
  ///
  /// In en, this message translates to:
  /// **'Portfolio'**
  String get portfolioTitle;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'online'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// Live status badge text shown next to portfolio value
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get live;

  /// Metric label for total bitcoin amount held
  ///
  /// In en, this message translates to:
  /// **'Total BTC acquired'**
  String get totalBitcoin;

  /// Metric label for total profit and loss amount
  ///
  /// In en, this message translates to:
  /// **'Total P/L'**
  String get totalPL;

  /// Metric label for current Bitcoin market price
  ///
  /// In en, this message translates to:
  /// **'BTC Price'**
  String get btcPrice;

  /// Metric label for average Bitcoin purchase price
  ///
  /// In en, this message translates to:
  /// **'Avg BTC Price'**
  String get avgBtcPrice;

  /// Metric label for net fiat amount invested
  ///
  /// In en, this message translates to:
  /// **'Net Invested'**
  String get netInvested;

  /// Metric label for the fiat amount that can be cashed out tax-free
  ///
  /// In en, this message translates to:
  /// **'Tax-Free Amount'**
  String get taxFreeAmount;

  /// No description provided for @totalBitcoinTooltip.
  ///
  /// In en, this message translates to:
  /// **'The BTC you acquired through buys, minus BTC sold. Wallet transactions count only when that wallet is marked as an investment.'**
  String get totalBitcoinTooltip;

  /// No description provided for @totalPlTooltip.
  ///
  /// In en, this message translates to:
  /// **'Current portfolio value minus your net invested amount. The percentage is the return relative to net invested.'**
  String get totalPlTooltip;

  /// No description provided for @btcPriceTooltip.
  ///
  /// In en, this message translates to:
  /// **'The current market price of 1 BTC in your display currency.'**
  String get btcPriceTooltip;

  /// No description provided for @avgBtcPriceTooltip.
  ///
  /// In en, this message translates to:
  /// **'The average price you paid across your BTC transactions.'**
  String get avgBtcPriceTooltip;

  /// No description provided for @netInvestedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Fiat spent on buys minus fiat received from sells.'**
  String get netInvestedTooltip;

  /// No description provided for @taxFreeAmountTooltip.
  ///
  /// In en, this message translates to:
  /// **'The fiat amount you could cash out tax-free today by selling the BTC you have held longer than your tax exemption period.'**
  String get taxFreeAmountTooltip;

  /// No description provided for @netBtcTooltip.
  ///
  /// In en, this message translates to:
  /// **'Net BTC acquired through buys and sells. Wallet transfers count only when that wallet is marked as an investment.'**
  String get netBtcTooltip;

  /// No description provided for @netFiatTooltip.
  ///
  /// In en, this message translates to:
  /// **'Net fiat invested: buys minus sells.'**
  String get netFiatTooltip;

  /// No description provided for @portfolioValueTooltip.
  ///
  /// In en, this message translates to:
  /// **'The market value of your BTC at the current price.'**
  String get portfolioValueTooltip;

  /// Legend label for positive yearly performance bars
  ///
  /// In en, this message translates to:
  /// **'Gain'**
  String get gain;

  /// Legend label for negative yearly performance bars
  ///
  /// In en, this message translates to:
  /// **'Loss'**
  String get loss;

  /// CTA label to open full transactions ledger
  ///
  /// In en, this message translates to:
  /// **'View ledger'**
  String get viewLedger;

  /// Supporting text under transactions promo card title
  ///
  /// In en, this message translates to:
  /// **'Browse the full ledger of buys, sells, and transfers across all sources.'**
  String get browseLedgerDescription;

  /// Year detail page title
  ///
  /// In en, this message translates to:
  /// **'Year {year} Performance'**
  String yearPerformanceTitle(int year);

  /// netGain
  ///
  /// In en, this message translates to:
  /// **'Net gain'**
  String get netGain;

  /// netLoss
  ///
  /// In en, this message translates to:
  /// **'Net loss'**
  String get netLoss;

  /// fiscalYear
  ///
  /// In en, this message translates to:
  /// **'Fiscal year'**
  String get fiscalYear;

  /// portfolioValueMonthly
  ///
  /// In en, this message translates to:
  /// **'Portfolio value · monthly'**
  String get portfolioValueMonthly;

  /// chartMonthlySubtitle
  ///
  /// In en, this message translates to:
  /// **'12-month closing-price equivalent in '**
  String get chartMonthlySubtitle;

  /// transactionsInYear
  ///
  /// In en, this message translates to:
  /// **'Transactions in {year}'**
  String transactionsInYear(Object year);

  /// transactionsInYearSubtitle
  ///
  /// In en, this message translates to:
  /// **'All buys, sells, and transfers booked to this fiscal year.'**
  String get transactionsInYearSubtitle;

  /// fiatPriceLabel
  ///
  /// In en, this message translates to:
  /// **'Fiat price:'**
  String get fiatPriceLabel;

  /// Synced status badge label
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get synced;

  /// Watch-only status badge label
  ///
  /// In en, this message translates to:
  /// **'Watch-only'**
  String get watchOnly;

  /// Public address label
  ///
  /// In en, this message translates to:
  /// **'Public address'**
  String get publicAddress;

  /// Section label listing every address a wallet knows about
  ///
  /// In en, this message translates to:
  /// **'Public addresses'**
  String get publicAddresses;

  /// Number of addresses known for a wallet
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 address} other{{count} addresses}}'**
  String addressesCount(int count);

  /// Opens the full wallet address list
  ///
  /// In en, this message translates to:
  /// **'Show all addresses'**
  String get showAllAddresses;

  /// Tag marking the wallet's primary receive address
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get primaryAddress;

  /// Empty state when a wallet has no known addresses
  ///
  /// In en, this message translates to:
  /// **'No address on file'**
  String get noAddresses;

  /// Action label for the wallet address QR plate
  ///
  /// In en, this message translates to:
  /// **'Show QR code'**
  String get showQrCode;

  /// Network label
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get network_label;

  /// Derivation path label
  ///
  /// In en, this message translates to:
  /// **'Derivation'**
  String get derivation;

  /// Recent activity section title
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get recentActivity;

  /// Ledger section header
  ///
  /// In en, this message translates to:
  /// **'Ledger'**
  String get ledger;

  /// Description text under the transactions page title
  ///
  /// In en, this message translates to:
  /// **'A consolidated record of every buy, sell, and on-chain movement across your connected sources.'**
  String get transactionLedgerDescription;

  /// Net BTC metric label
  ///
  /// In en, this message translates to:
  /// **'Net BTC'**
  String get netBtc;

  /// Net fiat metric label
  ///
  /// In en, this message translates to:
  /// **'Net Fiat'**
  String get netFiat;

  /// Search bar hint text on transactions page
  ///
  /// In en, this message translates to:
  /// **'Search ID, source, hash...'**
  String get searchTransactionsHint;

  /// Column header for transaction
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get transactionColumn;

  /// Column header for value
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get valueColumn;

  /// Footer showing how many filtered transactions out of total
  ///
  /// In en, this message translates to:
  /// **'Showing {count} of {total} transactions'**
  String showingTransactionsCount(int count, int total);

  /// Status badge for confirmed transaction
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get statusOK;

  /// Total proceeds label for sell/sent transactions
  ///
  /// In en, this message translates to:
  /// **'Total proceeds'**
  String get totalProceeds;

  /// Total cost label for buy/receive transactions
  ///
  /// In en, this message translates to:
  /// **'Total cost'**
  String get totalCost;

  /// Net moved label for unknown transaction types
  ///
  /// In en, this message translates to:
  /// **'Net moved'**
  String get netMoved;

  /// Unit price detail row label
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get unitPrice;

  /// On-chain section header in transaction details
  ///
  /// In en, this message translates to:
  /// **'On-chain'**
  String get onChain;

  /// Transaction hash label (abbreviated)
  ///
  /// In en, this message translates to:
  /// **'Tx hash'**
  String get txHash;

  /// Snackbar message after copy
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedToClipboard;

  /// Link text to view transaction on blockchain explorer
  ///
  /// In en, this message translates to:
  /// **'View on explorer'**
  String get viewOnExplorer;

  /// Verification badge text in transaction details
  ///
  /// In en, this message translates to:
  /// **'Verified against source ledger'**
  String get verifiedAgainstSourceLedger;

  /// Close button label
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeAction;

  /// Sort direction: newest first
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get newest;

  /// Sort direction: oldest first
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get oldest;

  /// Sort direction: highest amount first
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get highAmount;

  /// Sort direction: lowest amount first
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get lowAmount;

  /// Amount section label in transaction details
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountSection;

  /// Button label for opening the project's GitHub issues page
  ///
  /// In en, this message translates to:
  /// **'Open an issue on GitHub'**
  String get openIssueOnGithub;

  /// Settings section header for community and donation actions
  ///
  /// In en, this message translates to:
  /// **'Community & Support'**
  String get communityAndSupport;

  /// Title of the GitHub star call to action
  ///
  /// In en, this message translates to:
  /// **'Star Hodler on GitHub'**
  String get githubStarTitle;

  /// Description of the GitHub star call to action
  ///
  /// In en, this message translates to:
  /// **'Hodler is free and open source. A star helps others discover the project and motivates further development.'**
  String get githubStarSubtitle;

  /// Button that opens the GitHub repository
  ///
  /// In en, this message translates to:
  /// **'Star on GitHub'**
  String get githubStarButton;

  /// Title of the voluntary donation call to action
  ///
  /// In en, this message translates to:
  /// **'Support Hodler'**
  String get donateTitle;

  /// Description of the voluntary donation call to action
  ///
  /// In en, this message translates to:
  /// **'If Hodler helps you track your portfolio, you can say thank you with a one-off coffee.'**
  String get donateSubtitle;

  /// Button that opens the Buy Me a Coffee page
  ///
  /// In en, this message translates to:
  /// **'Buy me a coffee'**
  String get donateButton;

  /// Legal disclosure shown under the donation action
  ///
  /// In en, this message translates to:
  /// **'Voluntary support only. This is not a tax-deductible donation and gives no right to goods or services. Hodler remains free and fully functional without support. The button opens buymeacoffee.com (Buy Me a Coffee, USA) in your browser, where that provider\'s privacy policy and terms apply.'**
  String get donationLegalNote;

  /// Title of the confirmation dialog before opening the donation page
  ///
  /// In en, this message translates to:
  /// **'Continue to Buy Me a Coffee?'**
  String get donationDialogTitle;

  /// Body of the confirmation dialog before opening the donation page
  ///
  /// In en, this message translates to:
  /// **'You are about to leave Hodler and open buymeacoffee.com. Support is voluntary, is not a tax-deductible donation and gives no right to goods or services. Buy Me a Coffee (USA) processes any payment; its privacy policy and terms apply.'**
  String get donationDialogBody;

  /// Cancel button in the donation confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get donationDialogCancel;

  /// Continue button in the donation confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get donationDialogContinue;

  /// Error shown when an external link cannot be opened
  ///
  /// In en, this message translates to:
  /// **'Could not open the link. Please try again.'**
  String get externalLinkOpenFailed;

  /// Fallback message when an error has no specific text
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get genericErrorMessage;

  /// Guidance under the server URL field about http vs https
  ///
  /// In en, this message translates to:
  /// **'Self-hosted servers can use http:// on your local network. Public addresses should use https://.'**
  String get serverUrlHint;

  /// Accessible label for close buttons
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// Accessible label for revealing a password field
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// Accessible label for hiding a password field
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// Accessible label for the exchange sync button
  ///
  /// In en, this message translates to:
  /// **'Sync transactions'**
  String get syncTransactions;

  /// Accessible label for the date picker button
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// Accessible label for pasting a wallet address
  ///
  /// In en, this message translates to:
  /// **'Paste address'**
  String get pasteAddress;

  /// Accessible label prefix for avatar color swatches
  ///
  /// In en, this message translates to:
  /// **'Avatar color'**
  String get avatarColorOption;

  /// Accessible label prefix for avatar icon swatches
  ///
  /// In en, this message translates to:
  /// **'Avatar icon'**
  String get avatarIconOption;

  /// Avatar option that restores the connected wallet's brand mark
  ///
  /// In en, this message translates to:
  /// **'Use wallet logo'**
  String get useWalletLogo;

  /// Dialog title when leaving a form with unsaved input
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChangesTitle;

  /// Button that throws away unsaved input
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// Instruction above the wallet type grid
  ///
  /// In en, this message translates to:
  /// **'Choose how you want to connect your Bitcoin wallet.'**
  String get selectWalletHint;

  /// BitBox wallet option
  ///
  /// In en, this message translates to:
  /// **'BitBox'**
  String get walletTypeBitbox;

  /// Ledger wallet option
  ///
  /// In en, this message translates to:
  /// **'Ledger'**
  String get walletTypeLedger;

  /// Trezor wallet option
  ///
  /// In en, this message translates to:
  /// **'Trezor'**
  String get walletTypeTrezor;

  /// Coldcard wallet option
  ///
  /// In en, this message translates to:
  /// **'Coldcard'**
  String get walletTypeColdcard;

  /// Keystone wallet option
  ///
  /// In en, this message translates to:
  /// **'Keystone'**
  String get walletTypeKeystone;

  /// Liana wallet option
  ///
  /// In en, this message translates to:
  /// **'Liana'**
  String get walletTypeLiana;

  /// Cake wallet option
  ///
  /// In en, this message translates to:
  /// **'Cake'**
  String get walletTypeCake;

  /// Trust wallet option
  ///
  /// In en, this message translates to:
  /// **'Trust'**
  String get walletTypeTrust;

  /// How a BitBox hands over its key
  ///
  /// In en, this message translates to:
  /// **'Descriptor from the BitBox app'**
  String get walletMethodBitbox;

  /// How a Coldcard hands over its key
  ///
  /// In en, this message translates to:
  /// **'Descriptor straight from the device'**
  String get walletMethodColdcard;

  /// How a wallet that only exposes an xpub connects
  ///
  /// In en, this message translates to:
  /// **'xpub through a coordinator'**
  String get walletMethodCoordinator;

  /// How a Keystone hands over its key
  ///
  /// In en, this message translates to:
  /// **'xpub by QR or microSD'**
  String get walletMethodKeystone;

  /// How a Liana wallet hands over its key
  ///
  /// In en, this message translates to:
  /// **'Miniscript descriptor file'**
  String get walletMethodLiana;

  /// What manual entry expects
  ///
  /// In en, this message translates to:
  /// **'Paste a receive address'**
  String get walletMethodManual;

  /// Manual address entry option
  ///
  /// In en, this message translates to:
  /// **'Manual Entry'**
  String get walletTypeManual;

  /// Label for the manual address mode
  ///
  /// In en, this message translates to:
  /// **'Enter the wallet address manually'**
  String get enterAddressManually;

  /// Instructions for copying an address from a wallet app
  ///
  /// In en, this message translates to:
  /// **'Copy the receive address from the wallet app and paste it below.'**
  String get walletManualHint;

  /// Default wallet name for a BitBox watch-only import
  ///
  /// In en, this message translates to:
  /// **'BitBox Wallet'**
  String get bitboxDefaultWalletName;

  /// Label for the watch-only descriptor or xpub field
  ///
  /// In en, this message translates to:
  /// **'Descriptor (wpkh) or xpub'**
  String get walletDescriptorLabel;

  /// Placeholder for pasting a descriptor or xpub
  ///
  /// In en, this message translates to:
  /// **'Paste this wallet\'s descriptor or xpub'**
  String get walletDescriptorHint;

  /// Hint explaining which key to use for a watch-only import
  ///
  /// In en, this message translates to:
  /// **'Use the Native SegWit descriptor (starts with wpkh) or the extended public key. Watch-only: Hodler can read balances but cannot spend.'**
  String get walletDescriptorHelper;

  /// Heading above a hardware wallet import guide
  ///
  /// In en, this message translates to:
  /// **'Where to find it'**
  String get walletInstructionsTitle;

  /// Instructions for finding the BitBox descriptor or xpub
  ///
  /// In en, this message translates to:
  /// **'In the BitBox app, select your Bitcoin account, open Account info → View account details, then copy the Descriptor (wpkh) or Extended public key. This watch-only key lets Hodler read balances and addresses without the device; it cannot spend your funds.'**
  String get bitboxInstructions;

  /// Instructions for exporting a Coldcard descriptor
  ///
  /// In en, this message translates to:
  /// **'On the device, open Advanced/Tools → Export Wallet → Descriptor, pick your account, choose Segwit P2WPKH, then export to SD card, virtual disk, or QR. Paste the full wpkh() string, checksum included.'**
  String get coldcardInstructions;

  /// Instructions for exporting a Ledger xpub through a coordinator
  ///
  /// In en, this message translates to:
  /// **'Ledger exports the account xpub only. Connect it to a coordinator such as Sparrow, Specter, or Entropy Lab, export the xpub at m/84\'/0\'/0\', and approve it on the device. Paste the descriptor the coordinator builds, or the xpub itself.'**
  String get ledgerInstructions;

  /// Instructions for exporting a Trezor descriptor or xpub
  ///
  /// In en, this message translates to:
  /// **'Connect the Trezor to a coordinator such as Sparrow or Specter to export the xpub at m/84\'/0\'/0\', or run trezorctl btc get-descriptor -t wpkh -n 0. Paste the descriptor or xpub, then approve the export on the device.'**
  String get trezorInstructions;

  /// Instructions for exporting a Keystone xpub
  ///
  /// In en, this message translates to:
  /// **'On the Keystone, open Receive BTC → […] → Export xPub to show the account xpub as a QR code, or export it to microSD. Paste the xpub, or the wpkh() descriptor a coordinator such as Sparrow, Specter, or Nunchuk builds from it.'**
  String get keystoneInstructions;

  /// Instructions for exporting a Liana descriptor
  ///
  /// In en, this message translates to:
  /// **'In Liana, open Settings → Wallet → Export descriptor and save the descriptor file. Paste its contents. Liana wallets with a recovery path export Miniscript; import the wpkh() descriptor of a single-key wallet.'**
  String get lianaInstructions;

  /// Button that returns to wallet selection
  ///
  /// In en, this message translates to:
  /// **'Change wallet'**
  String get changeWallet;

  /// Caption under the total BTC metric on the exchange details page
  ///
  /// In en, this message translates to:
  /// **'Net of buys & transfers'**
  String get netOfBuysAndTransfers;

  /// Caption under the API key metric on the exchange details page
  ///
  /// In en, this message translates to:
  /// **'AES-256 encrypted'**
  String get aes256Encrypted;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to login'**
  String get backToLogin;

  /// No description provided for @twoFactorRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication'**
  String get twoFactorRequiredTitle;

  /// No description provided for @twoFactorRequiredDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code from your authenticator app to finish signing in.'**
  String get twoFactorRequiredDescription;

  /// No description provided for @twoFactorEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Authentication code'**
  String get twoFactorEnterCode;

  /// No description provided for @twoFactorRecoveryCode.
  ///
  /// In en, this message translates to:
  /// **'Recovery code'**
  String get twoFactorRecoveryCode;

  /// No description provided for @twoFactorVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get twoFactorVerify;

  /// No description provided for @twoFactorUseRecoveryCode.
  ///
  /// In en, this message translates to:
  /// **'Use a recovery code'**
  String get twoFactorUseRecoveryCode;

  /// No description provided for @twoFactorUseTotpCode.
  ///
  /// In en, this message translates to:
  /// **'Use an authenticator code'**
  String get twoFactorUseTotpCode;

  /// No description provided for @twoFactorInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'That code is not valid. Please try again.'**
  String get twoFactorInvalidCode;

  /// No description provided for @twoFactorChallengeExpired.
  ///
  /// In en, this message translates to:
  /// **'The verification session has expired. Please sign in again.'**
  String get twoFactorChallengeExpired;

  /// No description provided for @twoFactorTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get twoFactorTooManyAttempts;

  /// No description provided for @twoFactorDisabled.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication is off'**
  String get twoFactorDisabled;

  /// No description provided for @twoFactorNotEnabledDescription.
  ///
  /// In en, this message translates to:
  /// **'Protect your account with an authenticator app. You will also receive single-use recovery codes.'**
  String get twoFactorNotEnabledDescription;

  /// No description provided for @twoFactorSetUp.
  ///
  /// In en, this message translates to:
  /// **'Set up authenticator app'**
  String get twoFactorSetUp;

  /// No description provided for @twoFactorSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your authenticator app'**
  String get twoFactorSetupTitle;

  /// No description provided for @twoFactorSetupDescription.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code with your authenticator app, then enter the 6-digit code it shows.'**
  String get twoFactorSetupDescription;

  /// No description provided for @twoFactorScanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan this QR code with your authenticator app.'**
  String get twoFactorScanQr;

  /// No description provided for @twoFactorManualKey.
  ///
  /// In en, this message translates to:
  /// **'Can\'t scan? Enter this key manually:'**
  String get twoFactorManualKey;

  /// No description provided for @twoFactorCopyKey.
  ///
  /// In en, this message translates to:
  /// **'Copy key'**
  String get twoFactorCopyKey;

  /// No description provided for @twoFactorConfirmCode.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get twoFactorConfirmCode;

  /// No description provided for @twoFactorEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable two-factor authentication'**
  String get twoFactorEnable;

  /// No description provided for @twoFactorRecoveryCodesTitle.
  ///
  /// In en, this message translates to:
  /// **'Save your recovery codes'**
  String get twoFactorRecoveryCodesTitle;

  /// No description provided for @twoFactorRegenerateRecoveryCodes.
  ///
  /// In en, this message translates to:
  /// **'Regenerate recovery codes'**
  String get twoFactorRegenerateRecoveryCodes;

  /// No description provided for @twoFactorRecoveryCodesWarning.
  ///
  /// In en, this message translates to:
  /// **'These codes can be used once each to sign in if you lose access to your authenticator app.'**
  String get twoFactorRecoveryCodesWarning;

  /// No description provided for @twoFactorCopyAll.
  ///
  /// In en, this message translates to:
  /// **'Copy all codes'**
  String get twoFactorCopyAll;

  /// No description provided for @twoFactorRecoveryCodesShownOnce.
  ///
  /// In en, this message translates to:
  /// **'These codes are shown only once. Store them somewhere safe.'**
  String get twoFactorRecoveryCodesShownOnce;

  /// No description provided for @twoFactorDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get twoFactorDone;

  /// No description provided for @twoFactorEnabled.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication is on'**
  String get twoFactorEnabled;

  /// No description provided for @twoFactorEnabledDescription.
  ///
  /// In en, this message translates to:
  /// **'You will be asked for a code from your authenticator app when signing in.'**
  String get twoFactorEnabledDescription;

  /// No description provided for @twoFactorRecoveryCodesRemaining.
  ///
  /// In en, this message translates to:
  /// **'Recovery codes remaining'**
  String get twoFactorRecoveryCodesRemaining;

  /// No description provided for @twoFactorDisableTitle.
  ///
  /// In en, this message translates to:
  /// **'Disable two-factor authentication'**
  String get twoFactorDisableTitle;

  /// No description provided for @twoFactorDisableConfirm.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get twoFactorDisableConfirm;

  /// No description provided for @twoFactorDisableDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'You will sign in with just your password after this. Confirm your password and the current 6-digit code from your authenticator app.'**
  String get twoFactorDisableDialogDescription;

  /// No description provided for @twoFactorPasswordToDisable.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get twoFactorPasswordToDisable;

  /// No description provided for @twoFactorCodeToDisable.
  ///
  /// In en, this message translates to:
  /// **'Authentication code'**
  String get twoFactorCodeToDisable;

  /// No description provided for @twoFactorRegenerateDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter a current authenticator or recovery code to replace your recovery codes.'**
  String get twoFactorRegenerateDialogDescription;

  /// No description provided for @twoFactorCurrentCode.
  ///
  /// In en, this message translates to:
  /// **'Current code'**
  String get twoFactorCurrentCode;

  /// No description provided for @twoFactorSetupFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start two-factor setup. Please try again.'**
  String get twoFactorSetupFailed;

  /// No description provided for @twoFactorEnableFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not enable two-factor authentication. Please try again.'**
  String get twoFactorEnableFailed;

  /// No description provided for @twoFactorDisableFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not disable two-factor authentication. Please try again.'**
  String get twoFactorDisableFailed;

  /// No description provided for @twoFactorRecoveryCodesFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update recovery codes. Please try again.'**
  String get twoFactorRecoveryCodesFailed;

  /// No description provided for @twoFactorInvalidPassword.
  ///
  /// In en, this message translates to:
  /// **'That password is not correct.'**
  String get twoFactorInvalidPassword;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password.'**
  String get authInvalidCredentials;

  /// No description provided for @authLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed. Please check your credentials and try again.'**
  String get authLoginFailed;

  /// No description provided for @authRegistrationFailed.
  ///
  /// In en, this message translates to:
  /// **'Registration failed. Please try again.'**
  String get authRegistrationFailed;

  /// No description provided for @authTwoFactorStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication could not be started. Please try again.'**
  String get authTwoFactorStartFailed;

  /// No description provided for @authUnexpectedError.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again.'**
  String get authUnexpectedError;

  /// No description provided for @authRequestTimeout.
  ///
  /// In en, this message translates to:
  /// **'Request timeout. Please check your internet connection and try again.'**
  String get authRequestTimeout;

  /// No description provided for @authServerUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check your internet connection or the server address and try again.'**
  String get authServerUnreachable;

  /// No description provided for @authServerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The server is temporarily unavailable. Please try again later.'**
  String get authServerUnavailable;

  /// No description provided for @authResourceNotFound.
  ///
  /// In en, this message translates to:
  /// **'Resource not found. Please try again later.'**
  String get authResourceNotFound;

  /// No description provided for @authRequestCancelled.
  ///
  /// In en, this message translates to:
  /// **'Request was cancelled. Please try again.'**
  String get authRequestCancelled;

  /// No description provided for @authTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get authTooManyAttempts;

  /// No description provided for @authUserCreated.
  ///
  /// In en, this message translates to:
  /// **'User registered successfully!'**
  String get authUserCreated;

  /// Tooltip and accessibility label for the dashboard privacy toggle while values are visible
  ///
  /// In en, this message translates to:
  /// **'Hide values'**
  String get hideValues;

  /// Tooltip and accessibility label for the dashboard privacy toggle while values are hidden
  ///
  /// In en, this message translates to:
  /// **'Show values'**
  String get showValues;

  /// Shown and announced in place of masked portfolio figures
  ///
  /// In en, this message translates to:
  /// **'Values hidden'**
  String get valuesHidden;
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
      <String>['ar', 'de', 'en', 'es', 'fa'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fa':
      return AppLocalizationsFa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
