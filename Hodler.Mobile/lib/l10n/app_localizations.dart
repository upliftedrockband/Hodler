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

  /// Shown on the login screen instead of the create-account button when the instance does not accept new accounts
  ///
  /// In en, this message translates to:
  /// **'Sign-up is closed on this instance. Ask its owner for an account.'**
  String get registrationClosedHint;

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

  /// Password policy shown on the registration form
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters, including an uppercase letter, a lowercase letter, a digit and a symbol.'**
  String get passwordPolicyRequirements;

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

  /// Tooltip on the dashboard logo that opens the public landing page
  ///
  /// In en, this message translates to:
  /// **'Open landing page'**
  String get openLandingPage;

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

  /// Title of the sheet that renames a connected wallet and changes its avatar
  ///
  /// In en, this message translates to:
  /// **'Edit wallet'**
  String get editWallet;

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

  /// Button that exports the transaction ledger as a CSV report
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportTransactions;

  /// Notification shown after a CSV export is saved
  ///
  /// In en, this message translates to:
  /// **'Transactions exported successfully'**
  String get transactionsExportSuccess;

  /// Notification shown when the CSV export could not be saved
  ///
  /// In en, this message translates to:
  /// **'Failed to export transactions'**
  String get transactionsExportError;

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

  /// Enter API passphrase label
  ///
  /// In en, this message translates to:
  /// **'Enter passphrase or memo'**
  String get enterPassphrase;

  /// No description provided for @passphraseRequired.
  ///
  /// In en, this message translates to:
  /// **'Passphrase is required'**
  String get passphraseRequired;

  /// API passphrase label
  ///
  /// In en, this message translates to:
  /// **'Passphrase'**
  String get passphrase;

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

  /// Status of a connected exchange whose trade history Hodler cannot import
  ///
  /// In en, this message translates to:
  /// **'Not supported by Hodler'**
  String get exchangeNotSupported;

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

  /// Confirmation title before exporting a plain-text backup
  ///
  /// In en, this message translates to:
  /// **'Export without encryption?'**
  String get backupWithoutEncryptionTitle;

  /// Confirmation body before exporting a plain-text backup
  ///
  /// In en, this message translates to:
  /// **'The file will contain your full transaction history in plain text. Anyone who opens it can read it. Continue?'**
  String get backupWithoutEncryptionBody;

  /// Confirmation action for exporting a plain-text backup
  ///
  /// In en, this message translates to:
  /// **'Export unencrypted'**
  String get backupWithoutEncryptionConfirm;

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

  /// Metric label for the weighted average cost per BTC held
  ///
  /// In en, this message translates to:
  /// **'Avg Cost'**
  String get avgCost;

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

  /// No description provided for @avgCostTooltip.
  ///
  /// In en, this message translates to:
  /// **'Your weighted average cost: net invested divided by the BTC you still hold. This is your break-even price.'**
  String get avgCostTooltip;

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

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing'**
  String get syncing;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get syncFailed;

  /// No description provided for @invalidWalletAddress.
  ///
  /// In en, this message translates to:
  /// **'Invalid wallet address'**
  String get invalidWalletAddress;

  /// No description provided for @retrySync.
  ///
  /// In en, this message translates to:
  /// **'Retry sync'**
  String get retrySync;

  /// No description provided for @syncFailedGeneric.
  ///
  /// In en, this message translates to:
  /// **'The wallet could not be synced. Check your Esplora/mempool connection and try again.'**
  String get syncFailedGeneric;

  /// No description provided for @syncFailedProvider.
  ///
  /// In en, this message translates to:
  /// **'Hodler could not sync this wallet. Check that the address is valid and the Esplora/mempool server is reachable, then try again.'**
  String get syncFailedProvider;

  /// No description provided for @syncFailedInvalidAddress.
  ///
  /// In en, this message translates to:
  /// **'This is not a valid Bitcoin address. Remove this wallet and connect it with the correct address.'**
  String get syncFailedInvalidAddress;

  /// No description provided for @syncFailedHistoryMismatch.
  ///
  /// In en, this message translates to:
  /// **'The imported transactions do not match the wallet balance. Try syncing again.'**
  String get syncFailedHistoryMismatch;

  /// No description provided for @retryRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start a sync retry. Try again shortly.'**
  String get retryRequestFailed;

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
  /// **'If Hodler helps you track your portfolio, you can say thank you in the way that suits you.'**
  String get donateSubtitle;

  /// Legal disclosure shown under the donation action
  ///
  /// In en, this message translates to:
  /// **'Voluntary support only. This is not a tax-deductible donation and gives no right to goods or services. Hodler remains free and fully functional without support. The coffee, Ko-fi, Patreon and Liberapay buttons open buymeacoffee.com (Buy Me a Coffee, USA), ko-fi.com (Ko-fi), patreon.com (Patreon) or liberapay.com (Liberapay) in your browser, where that provider\'s privacy policy and terms apply. The Bitcoin button opens this instance\'s on-chain address in a dialog; Hodler does not process the payment.'**
  String get donationLegalNote;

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

  /// No description provided for @landingNavProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get landingNavProduct;

  /// No description provided for @landingNavPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get landingNavPrivacy;

  /// No description provided for @landingNavIntegrations.
  ///
  /// In en, this message translates to:
  /// **'Integrations'**
  String get landingNavIntegrations;

  /// No description provided for @landingNavFaq.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get landingNavFaq;

  /// No description provided for @landingOpenApp.
  ///
  /// In en, this message translates to:
  /// **'Open Hodler'**
  String get landingOpenApp;

  /// No description provided for @landingOpenAppShort.
  ///
  /// In en, this message translates to:
  /// **'Open app'**
  String get landingOpenAppShort;

  /// No description provided for @landingViewGithub.
  ///
  /// In en, this message translates to:
  /// **'View on GitHub'**
  String get landingViewGithub;

  /// No description provided for @landingHeroTitleLead.
  ///
  /// In en, this message translates to:
  /// **'Your Bitcoin.'**
  String get landingHeroTitleLead;

  /// No description provided for @landingHeroTitleAccent.
  ///
  /// In en, this message translates to:
  /// **'In perspective.'**
  String get landingHeroTitleAccent;

  /// No description provided for @landingHeroBody.
  ///
  /// In en, this message translates to:
  /// **'Track every wallet and exchange in one private portfolio. See what you own, what it cost, and what you could sell tax-free — without handing your numbers to a vendor.'**
  String get landingHeroBody;

  /// No description provided for @landingTrustSelfHosted.
  ///
  /// In en, this message translates to:
  /// **'Self-hostable'**
  String get landingTrustSelfHosted;

  /// No description provided for @landingTrustWatchOnly.
  ///
  /// In en, this message translates to:
  /// **'Watch-only'**
  String get landingTrustWatchOnly;

  /// No description provided for @landingTrustOpenSource.
  ///
  /// In en, this message translates to:
  /// **'Open source'**
  String get landingTrustOpenSource;

  /// No description provided for @landingIllustrative.
  ///
  /// In en, this message translates to:
  /// **'Illustrative data — your server supplies the real numbers.'**
  String get landingIllustrative;

  /// No description provided for @landingWallets.
  ///
  /// In en, this message translates to:
  /// **'Wallets'**
  String get landingWallets;

  /// No description provided for @landingIntegrationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Bring your own wallets and exchanges.'**
  String get landingIntegrationsTitle;

  /// No description provided for @landingIntegrationsBody.
  ///
  /// In en, this message translates to:
  /// **'Connect wallets watch-only, add any Bitcoin address, or link an exchange account with read-only API keys. Hodler never asks for a seed phrase, a private key, or a signature.'**
  String get landingIntegrationsBody;

  /// No description provided for @landingIntegrationsPrev.
  ///
  /// In en, this message translates to:
  /// **'Previous integrations'**
  String get landingIntegrationsPrev;

  /// No description provided for @landingIntegrationsNext.
  ///
  /// In en, this message translates to:
  /// **'Next integrations'**
  String get landingIntegrationsNext;

  /// No description provided for @landingAnyAddress.
  ///
  /// In en, this message translates to:
  /// **'Any Bitcoin address'**
  String get landingAnyAddress;

  /// No description provided for @landingHowConnectionsWork.
  ///
  /// In en, this message translates to:
  /// **'How connections work'**
  String get landingHowConnectionsWork;

  /// No description provided for @landingFeaturesTitle.
  ///
  /// In en, this message translates to:
  /// **'More clarity at every step.'**
  String get landingFeaturesTitle;

  /// No description provided for @landingFeature1Title.
  ///
  /// In en, this message translates to:
  /// **'Every sat. One clear picture.'**
  String get landingFeature1Title;

  /// No description provided for @landingFeature1Body.
  ///
  /// In en, this message translates to:
  /// **'Balance, average cost, profit and loss, net investment and yearly performance, all in one card that follows the live price.'**
  String get landingFeature1Body;

  /// No description provided for @landingFeature1Point1.
  ///
  /// In en, this message translates to:
  /// **'Portfolio value and P/L, with the percentage beside the amount'**
  String get landingFeature1Point1;

  /// No description provided for @landingFeature1Point2.
  ///
  /// In en, this message translates to:
  /// **'Average cost and net investment for the whole portfolio'**
  String get landingFeature1Point2;

  /// No description provided for @landingFeature1Point3.
  ///
  /// In en, this message translates to:
  /// **'Yearly gain and loss, year by year'**
  String get landingFeature1Point3;

  /// No description provided for @landingFeature2Title.
  ///
  /// In en, this message translates to:
  /// **'The whole ledger, from every source.'**
  String get landingFeature2Title;

  /// No description provided for @landingFeature2Body.
  ///
  /// In en, this message translates to:
  /// **'Manual entries, exchange trades and on-chain wallet activity in one filterable ledger. Open a row for details, a note, or the block explorer.'**
  String get landingFeature2Body;

  /// No description provided for @landingFeature2Point1.
  ///
  /// In en, this message translates to:
  /// **'Filter by year, type or exchange'**
  String get landingFeature2Point1;

  /// No description provided for @landingFeature2Point2.
  ///
  /// In en, this message translates to:
  /// **'On-chain rows stay read-only while the wallet is connected'**
  String get landingFeature2Point2;

  /// No description provided for @landingFeature2Point3.
  ///
  /// In en, this message translates to:
  /// **'Wallet notes are editable without turning a chain row into a manual trade'**
  String get landingFeature2Point3;

  /// No description provided for @landingFeature3Title.
  ///
  /// In en, this message translates to:
  /// **'Know what you could sell tax-free.'**
  String get landingFeature3Title;

  /// No description provided for @landingFeature3Body.
  ///
  /// In en, this message translates to:
  /// **'Set the holding period your jurisdiction uses. Hodler applies it to your ledger and shows the fiat amount you could cash out tax-free today.'**
  String get landingFeature3Body;

  /// No description provided for @landingFeature3Point1.
  ///
  /// In en, this message translates to:
  /// **'One year, five years, no minimum, or always taxable'**
  String get landingFeature3Point1;

  /// No description provided for @landingFeature3Point2.
  ///
  /// In en, this message translates to:
  /// **'The tax-free amount follows the live BTC price'**
  String get landingFeature3Point2;

  /// No description provided for @landingFeature3Point3.
  ///
  /// In en, this message translates to:
  /// **'One tap hides every portfolio figure across the app'**
  String get landingFeature3Point3;

  /// No description provided for @landingEverywhereTitleLead.
  ///
  /// In en, this message translates to:
  /// **'One portfolio.'**
  String get landingEverywhereTitleLead;

  /// No description provided for @landingEverywhereTitleAccent.
  ///
  /// In en, this message translates to:
  /// **'Every screen.'**
  String get landingEverywhereTitleAccent;

  /// No description provided for @landingEverywhereBody.
  ///
  /// In en, this message translates to:
  /// **'At your desk or on the move. Every screen reads the same server, so the ledger, the chart and the tax figure never diverge.'**
  String get landingEverywhereBody;

  /// No description provided for @landingEverywhereWeb.
  ///
  /// In en, this message translates to:
  /// **'Web app (PWA)'**
  String get landingEverywhereWeb;

  /// No description provided for @landingEverywhereAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android (APK)'**
  String get landingEverywhereAndroid;

  /// No description provided for @landingEverywhereAlt.
  ///
  /// In en, this message translates to:
  /// **'The same portfolio shown on a desktop, a tablet and a phone.'**
  String get landingEverywhereAlt;

  /// No description provided for @landingTaxFreeAmount.
  ///
  /// In en, this message translates to:
  /// **'Tax-free amount'**
  String get landingTaxFreeAmount;

  /// No description provided for @landingHoldingPeriod.
  ///
  /// In en, this message translates to:
  /// **'Holding period'**
  String get landingHoldingPeriod;

  /// No description provided for @landingHoldingNone.
  ///
  /// In en, this message translates to:
  /// **'No minimum'**
  String get landingHoldingNone;

  /// No description provided for @landingHoldingOneYear.
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get landingHoldingOneYear;

  /// No description provided for @landingHoldingFiveYears.
  ///
  /// In en, this message translates to:
  /// **'5 years'**
  String get landingHoldingFiveYears;

  /// No description provided for @landingOfPortfolio.
  ///
  /// In en, this message translates to:
  /// **'of portfolio'**
  String get landingOfPortfolio;

  /// No description provided for @landingPrivacyToggle.
  ///
  /// In en, this message translates to:
  /// **'Toggle privacy mode'**
  String get landingPrivacyToggle;

  /// No description provided for @landingPrivacyDemo.
  ///
  /// In en, this message translates to:
  /// **'Try it — privacy mode is one tap in the app.'**
  String get landingPrivacyDemo;

  /// No description provided for @landingPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your server. Your keys. Your numbers.'**
  String get landingPrivacyTitle;

  /// No description provided for @landingPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'Hodler has no account with us, no ads and no paywall. It asks for the address of a Hodler API, then talks to that server and nothing else. Run your own instance, or point it at one you trust.'**
  String get landingPrivacyBody;

  /// No description provided for @landingPrivacyPoint1Title.
  ///
  /// In en, this message translates to:
  /// **'Watch-only by design'**
  String get landingPrivacyPoint1Title;

  /// No description provided for @landingPrivacyPoint1Body.
  ///
  /// In en, this message translates to:
  /// **'Public descriptors, xpubs and addresses only. No signing, no seed phrases.'**
  String get landingPrivacyPoint1Body;

  /// No description provided for @landingPrivacyPoint2Title.
  ///
  /// In en, this message translates to:
  /// **'Self-hosted when you want'**
  String get landingPrivacyPoint2Title;

  /// No description provided for @landingPrivacyPoint2Body.
  ///
  /// In en, this message translates to:
  /// **'The web build ships as a Docker image. The Android app takes any server URL.'**
  String get landingPrivacyPoint2Body;

  /// No description provided for @landingPrivacyPoint3Title.
  ///
  /// In en, this message translates to:
  /// **'Private by default'**
  String get landingPrivacyPoint3Title;

  /// No description provided for @landingPrivacyPoint3Body.
  ///
  /// In en, this message translates to:
  /// **'Privacy mode masks your portfolio figures, charts and gain/loss chips across the app.'**
  String get landingPrivacyPoint3Body;

  /// No description provided for @landingReadSource.
  ///
  /// In en, this message translates to:
  /// **'Read the source'**
  String get landingReadSource;

  /// No description provided for @landingLanguagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Twelve currencies. Five languages. One Bitcoin.'**
  String get landingLanguagesTitle;

  /// No description provided for @landingLanguagesBody.
  ///
  /// In en, this message translates to:
  /// **'Read every figure in the fiat currency you think in. The interface ships in English, German, Spanish, Persian and Arabic, with complete right-to-left layouts.'**
  String get landingLanguagesBody;

  /// No description provided for @landingCurrencies.
  ///
  /// In en, this message translates to:
  /// **'Currencies'**
  String get landingCurrencies;

  /// No description provided for @landingLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get landingLanguages;

  /// No description provided for @landingLanguageNote.
  ///
  /// In en, this message translates to:
  /// **'The whole app follows the language you pick here.'**
  String get landingLanguageNote;

  /// No description provided for @landingFaqTitle.
  ///
  /// In en, this message translates to:
  /// **'A few things worth knowing.'**
  String get landingFaqTitle;

  /// No description provided for @landingFaqConnectionsQ.
  ///
  /// In en, this message translates to:
  /// **'How do connections work?'**
  String get landingFaqConnectionsQ;

  /// No description provided for @landingFaqConnectionsA.
  ///
  /// In en, this message translates to:
  /// **'Choose a wallet or exchange, then paste what it gives you: a wallet\'s descriptor or extended public key, any single Bitcoin address, or read-only API keys for a supported exchange. Hodler passes it to your server, which reads balances and history from the chain or the exchange.\n\nNothing that can spend a coin passes through Hodler: no seed phrase, no private key, no signature. Remove a connection whenever you like, and revoke the exchange key there to cut it off at the source.'**
  String get landingFaqConnectionsA;

  /// No description provided for @landingFaq1Q.
  ///
  /// In en, this message translates to:
  /// **'Do I have to run my own server?'**
  String get landingFaq1Q;

  /// No description provided for @landingFaq1A.
  ///
  /// In en, this message translates to:
  /// **'Hodler needs a Hodler API. You point the app at an instance you operate or trust; there is no account with us, and nothing is sent anywhere else.'**
  String get landingFaq1A;

  /// No description provided for @landingFaq2Q.
  ///
  /// In en, this message translates to:
  /// **'Does Hodler ever see my keys?'**
  String get landingFaq2Q;

  /// No description provided for @landingFaq2A.
  ///
  /// In en, this message translates to:
  /// **'No. Wallet connections are watch-only: a descriptor, an extended public key or a single address. Hodler never asks for a seed phrase, a private key or a signature.'**
  String get landingFaq2A;

  /// No description provided for @landingFaq3Q.
  ///
  /// In en, this message translates to:
  /// **'What does it cost?'**
  String get landingFaq3Q;

  /// No description provided for @landingFaq3A.
  ///
  /// In en, this message translates to:
  /// **'Nothing. Hodler is free and open source. If you self-host, you pay only for the machine it runs on.'**
  String get landingFaq3A;

  /// No description provided for @landingFaq4Q.
  ///
  /// In en, this message translates to:
  /// **'Is the tax figure tax advice?'**
  String get landingFaq4Q;

  /// No description provided for @landingFaq4A.
  ///
  /// In en, this message translates to:
  /// **'No. Hodler tracks holding periods and shows the fiat amount you could sell tax-free under the period you set. Check your local rules with a qualified adviser.'**
  String get landingFaq4A;

  /// No description provided for @landingFaq5Q.
  ///
  /// In en, this message translates to:
  /// **'Which coins are supported?'**
  String get landingFaq5Q;

  /// No description provided for @landingFaq5A.
  ///
  /// In en, this message translates to:
  /// **'Bitcoin. Only Bitcoin. No altcoins, no tokens, no “crypto” dashboard.'**
  String get landingFaq5A;

  /// No description provided for @landingGithubTitle.
  ///
  /// In en, this message translates to:
  /// **'Open source, end to end.'**
  String get landingGithubTitle;

  /// No description provided for @landingGithubBody.
  ///
  /// In en, this message translates to:
  /// **'Read every line before you trust it with a number. Hodler is developed in the open; issues and pull requests are welcome.'**
  String get landingGithubBody;

  /// No description provided for @landingStarGithub.
  ///
  /// In en, this message translates to:
  /// **'Star on GitHub'**
  String get landingStarGithub;

  /// No description provided for @landingReportIssue.
  ///
  /// In en, this message translates to:
  /// **'Report an issue'**
  String get landingReportIssue;

  /// No description provided for @landingSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support the project'**
  String get landingSupportTitle;

  /// No description provided for @landingSupportBody.
  ///
  /// In en, this message translates to:
  /// **'Hodler is free and open source, with no ads, no account and no paywall. If it saves you time, a one-off tip keeps the work going. Nothing in the app is locked behind it.'**
  String get landingSupportBody;

  /// No description provided for @supportCoffeeButton.
  ///
  /// In en, this message translates to:
  /// **'Buy me a coffee'**
  String get supportCoffeeButton;

  /// No description provided for @landingSupportKofi.
  ///
  /// In en, this message translates to:
  /// **'Ko-fi'**
  String get landingSupportKofi;

  /// Label on the Bitcoin support button, completed by the Bitcoin word mark
  ///
  /// In en, this message translates to:
  /// **'Donate'**
  String get supportBitcoinButton;

  /// Full action name for the Bitcoin support button, used as tooltip and semantics label
  ///
  /// In en, this message translates to:
  /// **'Donate bitcoin'**
  String get supportBitcoinTooltip;

  /// Introduction in the Bitcoin donation dialog
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code or open your Bitcoin wallet. You can optionally prefill an amount below.'**
  String get donateBitcoinIntro;

  /// Heading above the wallet hand-off in the Bitcoin donation dialog
  ///
  /// In en, this message translates to:
  /// **'Send with Bitcoin'**
  String get donateBitcoinSendWith;

  /// Subheading marking the donation route as on-chain Bitcoin only
  ///
  /// In en, this message translates to:
  /// **'BITCOIN ONLY · ON-CHAIN'**
  String get donateBitcoinOnly;

  /// Button that opens a bitcoin: payment link in the user wallet
  ///
  /// In en, this message translates to:
  /// **'Open in wallet'**
  String get donateBitcoinOpenInWallet;

  /// Tooltip of the icon that copies the donation address
  ///
  /// In en, this message translates to:
  /// **'Copy address'**
  String get donateBitcoinCopyAddress;

  /// Heading of the optional amount preset section
  ///
  /// In en, this message translates to:
  /// **'Prefill an amount (optional)'**
  String get donateBitcoinPrefillAmount;

  /// Label of the BTC amount input
  ///
  /// In en, this message translates to:
  /// **'BTC amount'**
  String get donateBitcoinBtcAmount;

  /// Accessibility label of the donation QR code
  ///
  /// In en, this message translates to:
  /// **'Bitcoin donation address QR code'**
  String get donateBitcoinQrLabel;

  /// Second line of an amount preset: the bitcoin that fiat amount buys at the current price
  ///
  /// In en, this message translates to:
  /// **'≈ {btc} BTC'**
  String donateBitcoinPresetBtc(String btc);

  /// Button that opens the Ko-fi page
  ///
  /// In en, this message translates to:
  /// **'Support me on Ko-fi'**
  String get supportKofiButton;

  /// Button that opens the Patreon page
  ///
  /// In en, this message translates to:
  /// **'Support me on Patreon'**
  String get supportPatreonButton;

  /// Button that opens the Liberapay page
  ///
  /// In en, this message translates to:
  /// **'Support me on Liberapay'**
  String get supportLiberapayButton;

  /// Trigger that opens the dialog listing the voluntary support routes
  ///
  /// In en, this message translates to:
  /// **'Ways to support'**
  String get supportWaysButton;

  /// No description provided for @landingFinalTitle.
  ///
  /// In en, this message translates to:
  /// **'See Bitcoin more clearly.'**
  String get landingFinalTitle;

  /// No description provided for @landingFinalBody.
  ///
  /// In en, this message translates to:
  /// **'Open Hodler, point it at your server, and get your numbers back.'**
  String get landingFinalBody;

  /// No description provided for @landingFinalCta.
  ///
  /// In en, this message translates to:
  /// **'Open Hodler'**
  String get landingFinalCta;

  /// No description provided for @landingGetCta.
  ///
  /// In en, this message translates to:
  /// **'Get Hodler'**
  String get landingGetCta;

  /// No description provided for @landingGetTitle.
  ///
  /// In en, this message translates to:
  /// **'Run it your way.'**
  String get landingGetTitle;

  /// No description provided for @landingGetBody.
  ///
  /// In en, this message translates to:
  /// **'Put the Android app on your phone, start a server in one click, or install Hodler from your home server\'s app store. Every route runs the same open-source code.'**
  String get landingGetBody;

  /// No description provided for @landingGetMobileTitle.
  ///
  /// In en, this message translates to:
  /// **'Get the mobile app'**
  String get landingGetMobileTitle;

  /// No description provided for @landingGetMobileBody.
  ///
  /// In en, this message translates to:
  /// **'The Android app for phones and tablets. Download the APK from GitHub, or let Obtainium install it and keep it updated from the same releases.'**
  String get landingGetMobileBody;

  /// No description provided for @landingGetDeployTitle.
  ///
  /// In en, this message translates to:
  /// **'Deploy with one click'**
  String get landingGetDeployTitle;

  /// No description provided for @landingGetDeployBody.
  ///
  /// In en, this message translates to:
  /// **'A hosting platform starts your own Hodler server with the database and secrets already set up. The instance is yours; the platform only runs the machine.'**
  String get landingGetDeployBody;

  /// No description provided for @landingGetStoresTitle.
  ///
  /// In en, this message translates to:
  /// **'Available on'**
  String get landingGetStoresTitle;

  /// No description provided for @landingGetStoresBody.
  ///
  /// In en, this message translates to:
  /// **'Already run a home server? Install Hodler from its community app store and keep the numbers on hardware you own.'**
  String get landingGetStoresBody;

  /// No description provided for @landingDesktopTitle.
  ///
  /// In en, this message translates to:
  /// **'Get the desktop app'**
  String get landingDesktopTitle;

  /// No description provided for @landingDesktopBody.
  ///
  /// In en, this message translates to:
  /// **'Installers for Windows, macOS and Linux. The All-in-One edition includes its own local server and database; the Client connects to a server you already run.'**
  String get landingDesktopBody;

  /// Version badge showing the latest GitHub desktop release tag
  ///
  /// In en, this message translates to:
  /// **'Latest release {version}'**
  String landingDesktopLatestVersion(String version);

  /// Fallback version badge when no release tag was injected at build time
  ///
  /// In en, this message translates to:
  /// **'Latest release on GitHub'**
  String get landingDesktopLatestRelease;

  /// No description provided for @landingDesktopWindows.
  ///
  /// In en, this message translates to:
  /// **'Windows'**
  String get landingDesktopWindows;

  /// No description provided for @landingDesktopMacos.
  ///
  /// In en, this message translates to:
  /// **'macOS'**
  String get landingDesktopMacos;

  /// No description provided for @landingDesktopLinux.
  ///
  /// In en, this message translates to:
  /// **'Linux'**
  String get landingDesktopLinux;

  /// No description provided for @landingDesktopAllInOneTitle.
  ///
  /// In en, this message translates to:
  /// **'All-in-One'**
  String get landingDesktopAllInOneTitle;

  /// No description provided for @landingDesktopRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get landingDesktopRecommended;

  /// No description provided for @landingDesktopAllInOneBody.
  ///
  /// In en, this message translates to:
  /// **'Hodler desktop plus its own local server and PostgreSQL database. Your portfolio stays on this computer.'**
  String get landingDesktopAllInOneBody;

  /// No description provided for @landingDesktopClientTitle.
  ///
  /// In en, this message translates to:
  /// **'Desktop Client'**
  String get landingDesktopClientTitle;

  /// No description provided for @landingDesktopClientBody.
  ///
  /// In en, this message translates to:
  /// **'Just the desktop app. Connect it to a Hodler server you already run.'**
  String get landingDesktopClientBody;

  /// No description provided for @landingDesktopArchX64.
  ///
  /// In en, this message translates to:
  /// **'x64'**
  String get landingDesktopArchX64;

  /// No description provided for @landingDesktopArchArm64.
  ///
  /// In en, this message translates to:
  /// **'ARM64'**
  String get landingDesktopArchArm64;

  /// Download button label; {format} is the installer extension or package type
  ///
  /// In en, this message translates to:
  /// **'Download {format}'**
  String landingDesktopDownload(String format);

  /// No description provided for @landingDesktopChecksums.
  ///
  /// In en, this message translates to:
  /// **'SHA256 checksums'**
  String get landingDesktopChecksums;

  /// No description provided for @landingDesktopAllReleases.
  ///
  /// In en, this message translates to:
  /// **'All releases'**
  String get landingDesktopAllReleases;

  /// Small upper line of a store badge above the store name, as in GET IT ON GitHub
  ///
  /// In en, this message translates to:
  /// **'Get it on'**
  String get landingBadgeGetItOn;

  /// No description provided for @landingBadgeDeployOn.
  ///
  /// In en, this message translates to:
  /// **'Deploy on'**
  String get landingBadgeDeployOn;

  /// No description provided for @landingBadgeAvailableOn.
  ///
  /// In en, this message translates to:
  /// **'Available on'**
  String get landingBadgeAvailableOn;

  /// No description provided for @landingBadgeComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get landingBadgeComingSoon;

  /// Small upper line of a badge whose tap opens a page to vote for a listing, as in VOTE FOR PikaPods
  ///
  /// In en, this message translates to:
  /// **'Vote for'**
  String get landingBadgeVoteFor;

  /// No description provided for @landingSiteFinalBody.
  ///
  /// In en, this message translates to:
  /// **'Install the app, start your own server, and get your numbers back.'**
  String get landingSiteFinalBody;

  /// No description provided for @landingFooterSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get landingFooterSource;

  /// No description provided for @landingFooterBitcoinOnly.
  ///
  /// In en, this message translates to:
  /// **'Bitcoin only.'**
  String get landingFooterBitcoinOnly;

  /// Footer link that opens the legal notice
  ///
  /// In en, this message translates to:
  /// **'Impressum'**
  String get landingFooterImpressum;

  /// No description provided for @landingFooterTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get landingFooterTerms;

  /// Title of the public legal notice page
  ///
  /// In en, this message translates to:
  /// **'Impressum'**
  String get impressumTitle;

  /// Short lead-in above the operator details
  ///
  /// In en, this message translates to:
  /// **'Operator information for this Hodler instance.'**
  String get impressumIntro;

  /// Legal notice row label for the person or company operating Hodler
  ///
  /// In en, this message translates to:
  /// **'Operator'**
  String get impressumOperatorLabel;

  /// Legal notice row label for the operator's postal address
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get impressumAddressLabel;

  /// Legal notice row label for the operator's contact route
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get impressumContactLabel;

  /// Title of the insights page that explains Bitcoin market context
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insights;

  /// Headline of the insights page
  ///
  /// In en, this message translates to:
  /// **'Understand what moves Bitcoin'**
  String get insightsHeadline;

  /// Supporting paragraph under the insights headline
  ///
  /// In en, this message translates to:
  /// **'Plain-language context for the number on your dashboard: where the price stands, how the market feels, what a sat is, why the supply shrinks every four years — and what any of it means for your holdings.'**
  String get insightsIntro;

  /// Title of the dashboard band that opens the insights page
  ///
  /// In en, this message translates to:
  /// **'Learn & Insights'**
  String get insightsPromoTitle;

  /// Subtitle of the dashboard band that opens the insights page
  ///
  /// In en, this message translates to:
  /// **'Understand Bitcoin with clear guides, market context, and answers to your questions.'**
  String get insightsPromoBody;

  /// Action label on the insights promo card
  ///
  /// In en, this message translates to:
  /// **'Explore insights'**
  String get insightsPromoAction;

  /// Action in a section header that opens the full list of connected wallets or exchanges
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// Label above the current Bitcoin price
  ///
  /// In en, this message translates to:
  /// **'Bitcoin price now'**
  String get insightsPriceNow;

  /// Price change over the last seven days
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get insightsChange7d;

  /// Price change over the last thirty days
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get insightsChange30d;

  /// Price change over the last year
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get insightsChange1y;

  /// Accessibility label for the chart of the stored daily closes in the selected window
  ///
  /// In en, this message translates to:
  /// **'Bitcoin price chart'**
  String get insightsPriceChartLabel;

  /// Shown when the instance has no stored historical price for a period
  ///
  /// In en, this message translates to:
  /// **'Price history unavailable'**
  String get insightsPriceHistoryUnavailable;

  /// Title of the fear and greed card on the insights page
  ///
  /// In en, this message translates to:
  /// **'Fear & Greed'**
  String get insightsSentimentTitle;

  /// One-line explanation under the fear and greed card title
  ///
  /// In en, this message translates to:
  /// **'Where the bitcoin crowd sits today, between fear and greed.'**
  String get insightsSentimentIntro;

  /// Provenance line under the fear and greed gauge
  ///
  /// In en, this message translates to:
  /// **'Source: alternative.me'**
  String get insightsSentimentNote;

  /// Shown when the fear and greed index could not be fetched
  ///
  /// In en, this message translates to:
  /// **'No reading right now. It comes back with the next daily update.'**
  String get insightsSentimentUnavailable;

  /// Label before the time the fear and greed reading was measured
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get insightsSentimentMeasured;

  /// Footnote warning that sentiment is not a trading signal
  ///
  /// In en, this message translates to:
  /// **'It describes the crowd, not the price. It is not a signal to trade on.'**
  String get insightsSentimentContrarian;

  /// Lowest band of the fear and greed scale (0-24)
  ///
  /// In en, this message translates to:
  /// **'Extreme fear'**
  String get insightsSentimentExtremeFear;

  /// Second band of the fear and greed scale (25-44)
  ///
  /// In en, this message translates to:
  /// **'Fear'**
  String get insightsSentimentFear;

  /// Middle band of the fear and greed scale (45-55)
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get insightsSentimentNeutral;

  /// Fourth band of the fear and greed scale (56-75)
  ///
  /// In en, this message translates to:
  /// **'Greed'**
  String get insightsSentimentGreed;

  /// Highest band of the fear and greed scale (76-100)
  ///
  /// In en, this message translates to:
  /// **'Extreme greed'**
  String get insightsSentimentExtremeGreed;

  /// Plain-language meaning of a reading in the extreme fear band
  ///
  /// In en, this message translates to:
  /// **'Investors are scared and selling. Fear runs highest when prices are falling.'**
  String get insightsSentimentExtremeFearMeaning;

  /// Plain-language meaning of a reading in the fear band
  ///
  /// In en, this message translates to:
  /// **'Investors are cautious and buying less. Trust in the market is thin.'**
  String get insightsSentimentFearMeaning;

  /// Plain-language meaning of a reading in the neutral band
  ///
  /// In en, this message translates to:
  /// **'Investors are unsure, so the mood pulls neither way.'**
  String get insightsSentimentNeutralMeaning;

  /// Plain-language meaning of a reading in the greed band
  ///
  /// In en, this message translates to:
  /// **'Investors are confident and buying. Greed runs highest when prices are climbing.'**
  String get insightsSentimentGreedMeaning;

  /// Plain-language meaning of a reading in the extreme greed band
  ///
  /// In en, this message translates to:
  /// **'Investors are euphoric and piling in after a long run-up.'**
  String get insightsSentimentExtremeGreedMeaning;

  /// Title of the news card on the insights page
  ///
  /// In en, this message translates to:
  /// **'Bitcoin news'**
  String get insightsNewsTitle;

  /// One-line explanation under the news card title
  ///
  /// In en, this message translates to:
  /// **'Headlines from the Bitcoin feeds this instance follows, merged and refreshed here.'**
  String get insightsNewsIntro;

  /// Shown when no Bitcoin feed could be read
  ///
  /// In en, this message translates to:
  /// **'No headlines right now. This card fills in as soon as a feed can be reached.'**
  String get insightsNewsEmpty;

  /// Label above the amount of bitcoin the user holds
  ///
  /// In en, this message translates to:
  /// **'Your holdings'**
  String get insightsYourHoldings;

  /// Label for the average price the user paid per bitcoin
  ///
  /// In en, this message translates to:
  /// **'Average cost'**
  String get insightsAverageCost;

  /// Title of the card with the hypothetical price slider
  ///
  /// In en, this message translates to:
  /// **'Your holdings at any price'**
  String get insightsHoldingsAtPriceTitle;

  /// Helper text under the price scenario card title
  ///
  /// In en, this message translates to:
  /// **'Drag to see what your bitcoin is worth at another price.'**
  String get insightsHoldingsAtPriceIntro;

  /// Header of the price scenario slider, with a formatted fiat price
  ///
  /// In en, this message translates to:
  /// **'BTC at {price}'**
  String insightsAtPrice(String price);

  /// Line under the scenario value comparing it with the fiat amount invested
  ///
  /// In en, this message translates to:
  /// **'You put in {amount}.'**
  String insightsNetInvestedNote(String amount);

  /// Disclaimer under the hypothetical portfolio value
  ///
  /// In en, this message translates to:
  /// **'A hypothetical, not a forecast or advice. Bitcoin can fall as well as rise.'**
  String get insightsHypotheticalNote;

  /// Title of the bitcoin to satoshi converter card
  ///
  /// In en, this message translates to:
  /// **'BTC ↔ Sats Converter'**
  String get insightsSatsTitle;

  /// Explanation of the bitcoin to satoshi ratio
  ///
  /// In en, this message translates to:
  /// **'1 BTC = 100,000,000 sats. Think of sats as the cents of Bitcoin.'**
  String get insightsSatsIntro;

  /// Field label for the bitcoin amount in the sats converter
  ///
  /// In en, this message translates to:
  /// **'Bitcoin'**
  String get insightsSatsBitcoinLabel;

  /// Result label for the satoshi amount in the sats converter
  ///
  /// In en, this message translates to:
  /// **'Satoshis'**
  String get insightsSatsLabel;

  /// Result label for the fiat value in the sats converter when the currency is not known yet
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get insightsSatsFiatLabel;

  /// Result label for the fiat value in the sats converter, named after the selected currency
  ///
  /// In en, this message translates to:
  /// **'{currency} value'**
  String insightsSatsFiatLabelCurrency(String currency);

  /// Title of the halving schedule card
  ///
  /// In en, this message translates to:
  /// **'The halving cycle'**
  String get insightsHalvingTitle;

  /// Explanation of the halving schedule
  ///
  /// In en, this message translates to:
  /// **'Every 210,000 blocks — roughly four years — the bitcoin paid to miners halves. New supply shrinks on a schedule nobody can edit.'**
  String get insightsHalvingIntro;

  /// Column header for the block reward after a halving
  ///
  /// In en, this message translates to:
  /// **'Reward'**
  String get insightsHalvingReward;

  /// Column header for the bitcoin price on the halving day
  ///
  /// In en, this message translates to:
  /// **'Price then'**
  String get insightsHalvingPriceThen;

  /// Column header for the bitcoin price twelve months after a halving
  ///
  /// In en, this message translates to:
  /// **'12 months later'**
  String get insightsHalvingPriceAfter;

  /// Footer label for the estimated next halving
  ///
  /// In en, this message translates to:
  /// **'Next halving'**
  String get insightsNextHalving;

  /// Estimated date and block height of the next halving
  ///
  /// In en, this message translates to:
  /// **'≈ 2028 · block 1,050,000'**
  String get insightsNextHalvingValue;

  /// Title of the glossary card at the bottom of the insights page
  ///
  /// In en, this message translates to:
  /// **'The short version'**
  String get insightsConceptsTitle;

  /// Glossary entry title
  ///
  /// In en, this message translates to:
  /// **'Why the price moves'**
  String get insightsConceptPriceTitle;

  /// Glossary entry about price drivers
  ///
  /// In en, this message translates to:
  /// **'Bitcoin has no earnings and no management. Its price comes from supply (capped at 21 million coins), demand (ETFs, exchanges, miners, holders), liquidity (interest rates and the dollar) and attention (news, regulation, sentiment). Most sharp moves are demand and leverage, not the supply schedule.'**
  String get insightsConceptPriceBody;

  /// Glossary entry title
  ///
  /// In en, this message translates to:
  /// **'What is a satoshi?'**
  String get insightsConceptSatoshiTitle;

  /// Glossary entry about satoshis
  ///
  /// In en, this message translates to:
  /// **'The smallest unit of bitcoin: 0.00000001 BTC. It is named after Satoshi Nakamoto. Prices are quoted per whole coin, but you can own, send and stack fractions — most people never own a full bitcoin.'**
  String get insightsConceptSatoshiBody;

  /// Glossary entry title
  ///
  /// In en, this message translates to:
  /// **'What is the halving?'**
  String get insightsConceptHalvingTitle;

  /// Glossary entry about the halving
  ///
  /// In en, this message translates to:
  /// **'Every 210,000 blocks the reward miners get for producing a block is cut in half, so new bitcoin enters circulation more slowly each cycle. It is code, not policy: no government or company can change the schedule.'**
  String get insightsConceptHalvingBody;

  /// Glossary entry title
  ///
  /// In en, this message translates to:
  /// **'Why 21 million?'**
  String get insightsConceptSupplyTitle;

  /// Glossary entry about the supply cap
  ///
  /// In en, this message translates to:
  /// **'The cap is written into the protocol and enforced by every node. Scarcity is fixed in a way no central bank can match — but scarce does not mean stable, and few other markets are priced by so few sellers.'**
  String get insightsConceptSupplyBody;

  /// Glossary entry title for the fear and greed score
  ///
  /// In en, this message translates to:
  /// **'What is the Fear & Greed score?'**
  String get insightsConceptSentimentTitle;

  /// Glossary entry explaining what the fear and greed score means
  ///
  /// In en, this message translates to:
  /// **'A score from 0 to 100 for the bitcoin crowd\'s mood. Low means people are scared and selling; high means they are confident and buying. It says how the crowd feels, not where the price goes next.'**
  String get insightsConceptSentimentBody;

  /// Glossary entry title
  ///
  /// In en, this message translates to:
  /// **'How to read your dashboard'**
  String get insightsConceptDashboardTitle;

  /// Glossary entry explaining the dashboard metrics
  ///
  /// In en, this message translates to:
  /// **'Portfolio value is what your bitcoin is worth at the current price. Net invested is what you paid, fees included. Yearly performance compares value between years, so buying or selling moves it too. Tax-free amount is the part you could sell without tax after your holding period.'**
  String get insightsConceptDashboardBody;

  /// Footer disclaimer of the insights page
  ///
  /// In en, this message translates to:
  /// **'Educational content only. Hodler is not an investment adviser and does not predict prices.'**
  String get insightsDisclaimer;

  /// Description at the top of the all-wallets page
  ///
  /// In en, this message translates to:
  /// **'Everything connected to this portfolio. Swipe a wallet to edit or disconnect it.'**
  String get insightsAllWalletsHint;

  /// Description at the top of the all-exchanges page
  ///
  /// In en, this message translates to:
  /// **'Everything connected to this portfolio. Swipe an exchange to disconnect it.'**
  String get insightsAllExchangesHint;

  /// Line under the hypothetical portfolio value naming the price at which the holdings match the amount invested
  ///
  /// In en, this message translates to:
  /// **'Break-even at {price}'**
  String insightsBreakEven(String price);

  /// Accessibility label for the quick amount chips in the sats converter
  ///
  /// In en, this message translates to:
  /// **'Try a few amounts'**
  String get insightsSatsQuick;

  /// Title of the public GDPR privacy policy page
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyDocTitle;

  /// Version date shown on the privacy policy page
  ///
  /// In en, this message translates to:
  /// **'Last updated: December 2026'**
  String get privacyDocLastUpdated;

  /// Introductory paragraph of the privacy policy
  ///
  /// In en, this message translates to:
  /// **'Hodler is a self-hostable, open-source Bitcoin portfolio tracker. This policy explains which personal data the Hodler web app and API process, why, and what rights you have under the EU General Data Protection Regulation (GDPR).'**
  String get privacyDocIntro;

  /// Label of the privacy policy table of contents
  ///
  /// In en, this message translates to:
  /// **'Contents'**
  String get privacyDocContents;

  /// No description provided for @privacyDocScopeTitle.
  ///
  /// In en, this message translates to:
  /// **'Who is responsible'**
  String get privacyDocScopeTitle;

  /// No description provided for @privacyDocScopeBody.
  ///
  /// In en, this message translates to:
  /// **'Personal data is processed by the operator of the Hodler instance you are using. That operator decides on the purposes and means of processing and is the controller within the meaning of Art. 4(7) GDPR.\n\nThe project\'s public landing page and the open-source repository are maintained by the project maintainer. If you run your own Hodler instance, you are the controller for the data stored in it.'**
  String get privacyDocScopeBody;

  /// No description provided for @privacyDocWebsiteTitle.
  ///
  /// In en, this message translates to:
  /// **'When you visit this website'**
  String get privacyDocWebsiteTitle;

  /// No description provided for @privacyDocWebsiteBody.
  ///
  /// In en, this message translates to:
  /// **'The web server that delivers Hodler automatically processes the data your browser sends so the page can be served: IP address, date and time of the request, requested file or endpoint, referrer, browser and operating system. The API also records request metadata to detect abuse.\n\nWe use this data to deliver the page, keep the service secure and diagnose faults. The legal basis is Art. 6(1)(f) GDPR (legitimate interest in secure, reliable operation). No profiles are built from it.\n\nServer logs are deleted after 7 days unless a longer period is needed to investigate an attack.'**
  String get privacyDocWebsiteBody;

  /// No description provided for @privacyDocStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Cookies and local storage'**
  String get privacyDocStorageTitle;

  /// No description provided for @privacyDocStorageBody.
  ///
  /// In en, this message translates to:
  /// **'Hodler sets no advertising, analytics or tracking cookies and uses no third-party analytics.\n\nThe web app stores strictly necessary information in your browser: the address of the API you chose, your session token, and your language and theme preference. These entries are required for the app to work (Art. 6(1)(b) GDPR and § 25(2) TDDDG) and are removed when you sign out or clear site data.\n\nBecause no non-essential cookies are used, no consent banner is shown.'**
  String get privacyDocStorageBody;

  /// No description provided for @privacyDocAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account and authentication'**
  String get privacyDocAccountTitle;

  /// No description provided for @privacyDocAccountBody.
  ///
  /// In en, this message translates to:
  /// **'To use a Hodler instance you create an account. We process your email address, a hash of your password and — if you enable it — a TOTP secret for two-factor authentication. Sessions are authorised with a JSON Web Token.\n\nThe legal basis is Art. 6(1)(b) GDPR (performance of the service you requested). Account data is kept until you delete your account; security-relevant logs follow the periods above.\n\nPasswords are stored only as a hash and cannot be read by the operator.'**
  String get privacyDocAccountBody;

  /// No description provided for @privacyDocPortfolioTitle.
  ///
  /// In en, this message translates to:
  /// **'Portfolio and connection data'**
  String get privacyDocPortfolioTitle;

  /// No description provided for @privacyDocPortfolioBody.
  ///
  /// In en, this message translates to:
  /// **'Hodler stores what you add or connect so it can calculate your portfolio: manual transactions (amounts, dates, notes), exchange API keys, wallet addresses, extended public keys or watch-only descriptors, and imported on-chain transactions.\n\nExchange API keys are requested read-only. Wallet connections use public addresses, xpubs and descriptors only; Hodler never asks for a seed phrase or a signing device.\n\nThe legal basis is Art. 6(1)(b) GDPR. Imported transaction data is deleted with the connected wallet or exchange and with your account.'**
  String get privacyDocPortfolioBody;

  /// No description provided for @privacyDocRecipientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recipients and processors'**
  String get privacyDocRecipientsTitle;

  /// No description provided for @privacyDocRecipientsBody.
  ///
  /// In en, this message translates to:
  /// **'Running a Hodler instance can involve these recipients:\n\n- Hosting provider: hosts this instance and processes data on the operator\'s behalf under Art. 28 GDPR.\n- CoinGecko: fetches Bitcoin market prices. Requests contain no account or portfolio data, but the provider sees the IP address of the server or your device.\n- Esplora API (mempool.space by default): looks up on-chain transactions. The addresses you connect are sent to the configured service, which reveals that this instance is watching them.\n- Connected exchanges: only when you connect one. The API key is used to read balances and trades.\n\nNo data is sold. There is no advertising, no analytics and no tracking.'**
  String get privacyDocRecipientsBody;

  /// No description provided for @privacyDocTransfersTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfers outside the EU/EEA'**
  String get privacyDocTransfersTitle;

  /// No description provided for @privacyDocTransfersBody.
  ///
  /// In en, this message translates to:
  /// **'Some recipients may be based outside the EU/EEA (CoinGecko, GitHub, Buy Me a Coffee, Ko-fi and the configured Esplora provider). A transfer takes place when the instance contacts these services or when you open an external link.\n\nWhere required, transfers are based on an adequacy decision such as the EU-US Data Privacy Framework or on standard contractual clauses (Art. 46 GDPR). If neither applies, the transfer is based on Art. 49(1)(b) GDPR, because it is necessary to provide the service you requested.\n\nSelf-hosting keeps more of this inside your own infrastructure: run the API and a self-hosted Esplora instance, and addresses no longer leave your server.'**
  String get privacyDocTransfersBody;

  /// No description provided for @privacyDocRetentionTitle.
  ///
  /// In en, this message translates to:
  /// **'How long data is kept'**
  String get privacyDocRetentionTitle;

  /// No description provided for @privacyDocRetentionBody.
  ///
  /// In en, this message translates to:
  /// **'The operator of the instance configures retention. Unless configured otherwise:\n\n- Account, portfolio and connection data: until you delete them or your account.\n- Session tokens: until they expire or you sign out.\n- Server logs: 7 days.\n- Backups: up to 30 days.\n- Cached prices and market data: minutes to hours; they contain no personal data.\n\nDeleted data may remain in backups until those backups expire.'**
  String get privacyDocRetentionBody;

  /// No description provided for @privacyDocSecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get privacyDocSecurityTitle;

  /// No description provided for @privacyDocSecurityBody.
  ///
  /// In en, this message translates to:
  /// **'Hodler transmits data over HTTPS, stores exchange API keys encrypted, keeps passwords only as a hash, and protects sessions with signed tokens and optional two-factor authentication. Access to the server is limited to the operator.\n\nNo system is completely secure. If you self-host, the security of the data also depends on how you run and update the instance.'**
  String get privacyDocSecurityBody;

  /// No description provided for @privacyDocRightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your rights'**
  String get privacyDocRightsTitle;

  /// No description provided for @privacyDocRightsBody.
  ///
  /// In en, this message translates to:
  /// **'Under the GDPR you can request access to your data (Art. 15), rectification (Art. 16), erasure (Art. 17), restriction of processing (Art. 18) and data portability (Art. 20). You can object to processing based on legitimate interests (Art. 21) and withdraw consent at any time with effect for the future (Art. 7(3)).\n\nTo exercise these rights, contact the operator using the address above. If you believe your data is processed unlawfully, you may complain to a supervisory authority (Art. 77), in particular in the EU member state of your habitual residence, your workplace or the place of the alleged infringement.'**
  String get privacyDocRightsBody;

  /// No description provided for @privacyDocObjectTitle.
  ///
  /// In en, this message translates to:
  /// **'Right to object'**
  String get privacyDocObjectTitle;

  /// No description provided for @privacyDocObjectBody.
  ///
  /// In en, this message translates to:
  /// **'Where processing is based on Art. 6(1)(f) GDPR, you have the right to object at any time on grounds relating to your particular situation. The operator must then stop processing unless it can demonstrate compelling legitimate grounds that outweigh your interests, or the processing serves to assert, exercise or defend legal claims. Objecting to processing that is strictly necessary to run the service may mean the service can no longer be provided.'**
  String get privacyDocObjectBody;

  /// No description provided for @privacyDocAutomatedTitle.
  ///
  /// In en, this message translates to:
  /// **'No automated decisions'**
  String get privacyDocAutomatedTitle;

  /// No description provided for @privacyDocAutomatedBody.
  ///
  /// In en, this message translates to:
  /// **'Hodler does not use automated decision-making, including profiling, that produces legal effects or similarly significantly affects you (Art. 22 GDPR). Market sentiment and portfolio figures are informational calculations; they do not decide anything about you.'**
  String get privacyDocAutomatedBody;

  /// No description provided for @privacyDocProvisionTitle.
  ///
  /// In en, this message translates to:
  /// **'Providing data and children'**
  String get privacyDocProvisionTitle;

  /// No description provided for @privacyDocProvisionBody.
  ///
  /// In en, this message translates to:
  /// **'You provide data voluntarily. Account and connection data is required for portfolio tracking; without it the app cannot work. There is no legal or contractual obligation to provide it.\n\nHodler is not directed at children. The operator does not knowingly process data of children below the age of consent set by the GDPR (16 in Germany, lower where member states provide otherwise).'**
  String get privacyDocProvisionBody;

  /// No description provided for @privacyDocChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Changes to this policy'**
  String get privacyDocChangesTitle;

  /// No description provided for @privacyDocChangesBody.
  ///
  /// In en, this message translates to:
  /// **'This policy is updated when the processing changes or the law requires it. The date at the top shows the current version. Material changes are announced on this page; if you have an account, the operator should also inform you in the app.'**
  String get privacyDocChangesBody;

  /// No description provided for @privacyDocContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get privacyDocContactTitle;

  /// No description provided for @privacyDocContactBody.
  ///
  /// In en, this message translates to:
  /// **'Questions about this policy and requests concerning your data go to the operator named above. Technical questions about the open-source project can be raised in the GitHub repository.'**
  String get privacyDocContactBody;

  /// Link at the end of the long privacy policy that scrolls back up
  ///
  /// In en, this message translates to:
  /// **'Back to top'**
  String get privacyDocBackToTop;

  /// Title of the public terms of use page
  ///
  /// In en, this message translates to:
  /// **'Terms of Use and Disclaimer'**
  String get termsDocTitle;

  /// Version date shown under the terms of use title
  ///
  /// In en, this message translates to:
  /// **'Last updated: December 2026'**
  String get termsDocLastUpdated;

  /// Opening summary of the terms of use
  ///
  /// In en, this message translates to:
  /// **'These terms govern the use of this Hodler instance. They describe what the service is, what it does not promise, and the rules that apply while you use it.'**
  String get termsDocIntro;

  /// Label above the contents rail of the terms of use
  ///
  /// In en, this message translates to:
  /// **'Contents'**
  String get termsDocContents;

  /// No description provided for @termsDocScopeTitle.
  ///
  /// In en, this message translates to:
  /// **'Scope and provider'**
  String get termsDocScopeTitle;

  /// No description provided for @termsDocScopeBody.
  ///
  /// In en, this message translates to:
  /// **'This service is operated by Assem Hussein (hereinafter “we” or “us”) as a purely open-source project. Use of the web application provided at this instance\'s address (hereinafter “the Service”) is subject exclusively to these Terms of Use.\n\nThe Service is a Bitcoin portfolio tracker that allows users to record their crypto holdings and track their value development.'**
  String get termsDocScopeBody;

  /// No description provided for @termsDocFreeTitle.
  ///
  /// In en, this message translates to:
  /// **'Free provision and donations'**
  String get termsDocFreeTitle;

  /// No description provided for @termsDocFreeBody.
  ///
  /// In en, this message translates to:
  /// **'Use of the Service is free of charge. There is no obligation to pay. Voluntary donations serve exclusively to cover operating costs (server, maintenance) and do not establish any claim to specific features, support, or a specific level of availability of the Service.'**
  String get termsDocFreeBody;

  /// No description provided for @termsDocAdviceTitle.
  ///
  /// In en, this message translates to:
  /// **'No investment, financial, or tax advice'**
  String get termsDocAdviceTitle;

  /// No description provided for @termsDocAdviceBody.
  ///
  /// In en, this message translates to:
  /// **'The Service expressly does not constitute investment advice, financial advice, tax advice, or any other form of professional advice. All information, price data, and calculations displayed in the Service are for general information and entertainment purposes only. They are not suitable as a basis for financial decisions.\n\nWe accept no liability for financial losses, lost profits, or other disadvantages arising from the use of the displayed data or decisions derived from it. No guarantee is given for the accuracy, completeness, or timeliness of the displayed price data. For financial and tax questions, please consult a qualified professional advisor.'**
  String get termsDocAdviceBody;

  /// No description provided for @termsDocAsIsTitle.
  ///
  /// In en, this message translates to:
  /// **'Provision “as is”'**
  String get termsDocAsIsTitle;

  /// No description provided for @termsDocAsIsBody.
  ///
  /// In en, this message translates to:
  /// **'The Service is provided “as is” and “as available.” We make no express or implied warranty regarding the availability, freedom from errors, security, or fitness of the Service for a particular purpose.\n\nWe reserve the right to change, restrict, suspend, or permanently discontinue the Service at any time and without prior notice. There is no claim to a specific duration of availability.'**
  String get termsDocAsIsBody;

  /// No description provided for @termsDocLiabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Limitation of liability'**
  String get termsDocLiabilityTitle;

  /// No description provided for @termsDocLiabilityBody.
  ///
  /// In en, this message translates to:
  /// **'We are liable without limitation for intent and gross negligence, as well as for injury to life, body, or health.\n\nFor damages caused by slight negligence, we are liable only in the event of a breach of a material contractual obligation (an obligation whose fulfillment is essential to the proper performance of the contract and on whose compliance the user may regularly rely). In such a case, liability is limited to the foreseeable damage typical for the contract.\n\nSince the Service is provided free of charge, liability for slight negligence is limited—to the extent permitted by law—to the amount of donations you have made to us in the last twelve months. For users who have not made any donations, this liability shall be excluded to the extent permitted by law.\n\nWe are in particular not liable for:\n\n- Data loss caused by technical failures, force majeure, or improper use;\n- Failures or malfunctions of third-party services (e.g., API interfaces for price data);\n- Damages arising from your reliance on the accuracy of the displayed data.\n\nThis limitation of liability also applies in favor of our vicarious agents.'**
  String get termsDocLiabilityBody;

  /// No description provided for @termsDocUseTitle.
  ///
  /// In en, this message translates to:
  /// **'User obligations and permitted use'**
  String get termsDocUseTitle;

  /// No description provided for @termsDocUseBody.
  ///
  /// In en, this message translates to:
  /// **'You undertake not to misuse the Service. In particular, it is prohibited to:\n\n- Carry out automated scanning, penetration testing, or attacks on the infrastructure;\n- Circumvent or disable security mechanisms;\n- Use the Service in a manner that impairs availability for other users (e.g., excessive load through scripts);\n- Upload or transmit content that is illegal, harmful, or infringes the rights of third parties.\n\nIn the event of violations, we reserve the right to block access to the Service without prior notice.'**
  String get termsDocUseBody;

  /// No description provided for @termsDocLicenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Open-source license and license disclaimer'**
  String get termsDocLicenseTitle;

  /// No description provided for @termsDocLicenseBody.
  ///
  /// In en, this message translates to:
  /// **'The source code of this Service is licensed under the GNU Affero General Public License v3.0 (AGPL-3.0). The AGPL-3.0 contains its own disclaimer of warranty and limitation of liability (Sections 15 and 16 of the license), which apply independently of and in addition to these Terms of Use. The legally binding version is the original English text of the AGPL-3.0.\n\nTo the extent the source code is reused by third parties, the terms of the AGPL-3.0 apply. These Terms of Use govern exclusively the use of the web application operated by us (the Service) and not the rights to the software itself.'**
  String get termsDocLicenseBody;

  /// No description provided for @termsDocPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Data protection'**
  String get termsDocPrivacyTitle;

  /// No description provided for @termsDocPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'The processing of personal data (e.g., email address upon registration, IP address) is carried out in accordance with our Privacy Policy, which is available as a separate document on the website. There you will also find information about your rights under the GDPR.'**
  String get termsDocPrivacyBody;

  /// No description provided for @termsDocChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Changes to these Terms of Use'**
  String get termsDocChangesTitle;

  /// No description provided for @termsDocChangesBody.
  ///
  /// In en, this message translates to:
  /// **'We reserve the right to change these Terms of Use with effect for the future, insofar as this is necessary for legal or technical reasons. Registered users will be informed of material changes by email or by a notice on the website. Continued use of the Service after the changes take effect constitutes acceptance.'**
  String get termsDocChangesBody;

  /// No description provided for @termsDocLawTitle.
  ///
  /// In en, this message translates to:
  /// **'Applicable law and severability clause'**
  String get termsDocLawTitle;

  /// No description provided for @termsDocLawBody.
  ///
  /// In en, this message translates to:
  /// **'German law applies, excluding the UN Convention on Contracts for the International Sale of Goods (CISG).\n\nShould individual provisions of these Terms of Use be or become invalid, the validity of the remaining provisions shall remain unaffected. The statutory provision shall take the place of the invalid provision.'**
  String get termsDocLawBody;

  /// No description provided for @termsDocContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get termsDocContactTitle;

  /// No description provided for @termsDocContactBody.
  ///
  /// In en, this message translates to:
  /// **'Questions about these Terms of Use and legal requests go to the operator named above. Technical questions about the open-source project can be raised in the GitHub repository.'**
  String get termsDocContactBody;

  /// Link that opens the AGPL-3.0 license text
  ///
  /// In en, this message translates to:
  /// **'Read the AGPL-3.0'**
  String get termsDocOpenLicense;

  /// Link that opens the privacy policy from the terms of use
  ///
  /// In en, this message translates to:
  /// **'Open the privacy policy'**
  String get termsDocOpenPrivacy;

  /// Link at the end of the terms of use that scrolls back up
  ///
  /// In en, this message translates to:
  /// **'Back to top'**
  String get termsDocBackToTop;

  /// Footer link that opens the privacy policy
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get landingFooterPrivacy;

  /// Button in the privacy section that opens the full privacy policy
  ///
  /// In en, this message translates to:
  /// **'Read the privacy policy'**
  String get landingPrivacyPolicyLink;

  /// No description provided for @insightsWhitepaperEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Bitcoin foundations'**
  String get insightsWhitepaperEyebrow;

  /// No description provided for @insightsWhitepaperTitle.
  ///
  /// In en, this message translates to:
  /// **'The Bitcoin white paper'**
  String get insightsWhitepaperTitle;

  /// No description provided for @insightsWhitepaperSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Satoshi Nakamoto · 2008 · Bitcoin: A Peer-to-Peer Electronic Cash System'**
  String get insightsWhitepaperSubtitle;

  /// No description provided for @insightsLevelNonTechnical.
  ///
  /// In en, this message translates to:
  /// **'Non-Technical'**
  String get insightsLevelNonTechnical;

  /// No description provided for @insightsLevelTechnical.
  ///
  /// In en, this message translates to:
  /// **'Technical'**
  String get insightsLevelTechnical;

  /// No description provided for @insightsSectionExpand.
  ///
  /// In en, this message translates to:
  /// **'Show section'**
  String get insightsSectionExpand;

  /// No description provided for @insightsSectionCollapse.
  ///
  /// In en, this message translates to:
  /// **'Hide section'**
  String get insightsSectionCollapse;

  /// No description provided for @insightsWhitepaperSimpleEyebrow.
  ///
  /// In en, this message translates to:
  /// **'The big idea · ELI5'**
  String get insightsWhitepaperSimpleEyebrow;

  /// No description provided for @insightsWhitepaperTechnicalEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Abstract · Technical summary'**
  String get insightsWhitepaperTechnicalEyebrow;

  /// No description provided for @insightsWhitepaperSimpleSummary.
  ///
  /// In en, this message translates to:
  /// **'Imagine a shared notebook for money that lots of people keep a copy of. You can send digital money directly to someone else, without a bank keeping the notebook for you. Bitcoin’s big idea is a way for those people to agree on which payments happened, so the same money cannot be spent twice.'**
  String get insightsWhitepaperSimpleSummary;

  /// No description provided for @insightsWhitepaperTechnicalSummary.
  ///
  /// In en, this message translates to:
  /// **'The white paper proposes a peer-to-peer electronic cash system that prevents double-spending without a trusted financial intermediary. Digital signatures authorize transfers; a distributed timestamp server orders transactions into a hash-linked proof-of-work chain. Nodes converge on the valid chain representing the greatest cumulative proof of work, under an honest-majority hash-power assumption.'**
  String get insightsWhitepaperTechnicalSummary;

  /// No description provided for @insightsWhitepaperSimpleStep1.
  ///
  /// In en, this message translates to:
  /// **'You sign a payment'**
  String get insightsWhitepaperSimpleStep1;

  /// No description provided for @insightsWhitepaperSimpleStep2.
  ///
  /// In en, this message translates to:
  /// **'The network checks it'**
  String get insightsWhitepaperSimpleStep2;

  /// No description provided for @insightsWhitepaperSimpleStep3.
  ///
  /// In en, this message translates to:
  /// **'Miners group payments'**
  String get insightsWhitepaperSimpleStep3;

  /// No description provided for @insightsWhitepaperSimpleStep4.
  ///
  /// In en, this message translates to:
  /// **'A block joins the history'**
  String get insightsWhitepaperSimpleStep4;

  /// No description provided for @insightsWhitepaperTechnicalStep1.
  ///
  /// In en, this message translates to:
  /// **'Sign transaction inputs'**
  String get insightsWhitepaperTechnicalStep1;

  /// No description provided for @insightsWhitepaperTechnicalStep2.
  ///
  /// In en, this message translates to:
  /// **'Broadcast & validate'**
  String get insightsWhitepaperTechnicalStep2;

  /// No description provided for @insightsWhitepaperTechnicalStep3.
  ///
  /// In en, this message translates to:
  /// **'Construct proof of work'**
  String get insightsWhitepaperTechnicalStep3;

  /// No description provided for @insightsWhitepaperTechnicalStep4.
  ///
  /// In en, this message translates to:
  /// **'Extend the valid chain'**
  String get insightsWhitepaperTechnicalStep4;

  /// No description provided for @insightsWhitepaperSimpleKeyReference.
  ///
  /// In en, this message translates to:
  /// **'§2 · Transactions'**
  String get insightsWhitepaperSimpleKeyReference;

  /// No description provided for @insightsWhitepaperSimpleKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your key approves a payment'**
  String get insightsWhitepaperSimpleKeyTitle;

  /// No description provided for @insightsWhitepaperSimpleKeyText.
  ///
  /// In en, this message translates to:
  /// **'Your wallet uses a secret key to approve a payment, like a special signature only you can make. Everyone can check the signature without knowing your secret. It proves permission to spend, not your real-world identity.'**
  String get insightsWhitepaperSimpleKeyText;

  /// No description provided for @insightsWhitepaperSimpleNotebookReference.
  ///
  /// In en, this message translates to:
  /// **'§3–5 · Time & agreement'**
  String get insightsWhitepaperSimpleNotebookReference;

  /// No description provided for @insightsWhitepaperSimpleNotebookTitle.
  ///
  /// In en, this message translates to:
  /// **'Everyone checks the same notebook'**
  String get insightsWhitepaperSimpleNotebookTitle;

  /// No description provided for @insightsWhitepaperSimpleNotebookText.
  ///
  /// In en, this message translates to:
  /// **'Payments are grouped into pages called blocks. Each page points back to the one before it. People running Bitcoin check the rules themselves. If two versions appear, they follow the valid history with the most total mining work—not simply the most pages.'**
  String get insightsWhitepaperSimpleNotebookText;

  /// No description provided for @insightsWhitepaperSimpleWorkReference.
  ///
  /// In en, this message translates to:
  /// **'§4 & §6 · Work & rewards'**
  String get insightsWhitepaperSimpleWorkReference;

  /// No description provided for @insightsWhitepaperSimpleWorkTitle.
  ///
  /// In en, this message translates to:
  /// **'Adding a page takes real work'**
  String get insightsWhitepaperSimpleWorkTitle;

  /// No description provided for @insightsWhitepaperSimpleWorkText.
  ///
  /// In en, this message translates to:
  /// **'Miners make lots of guesses to solve a difficult number puzzle. The winner can add a block and collect new bitcoin plus payment fees. Rewriting old pages means doing that work again and catching up with everyone else, which makes cheating difficult.'**
  String get insightsWhitepaperSimpleWorkText;

  /// No description provided for @insightsWhitepaperSimpleChangeReference.
  ///
  /// In en, this message translates to:
  /// **'§7–9 · Storage & payments'**
  String get insightsWhitepaperSimpleChangeReference;

  /// No description provided for @insightsWhitepaperSimpleChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Payments can include change'**
  String get insightsWhitepaperSimpleChangeTitle;

  /// No description provided for @insightsWhitepaperSimpleChangeText.
  ///
  /// In en, this message translates to:
  /// **'Like paying with a larger note and getting change, a Bitcoin payment can spend earlier amounts, pay someone, and send the leftover back to you. The paper also explains ways to save storage and how a lightweight wallet can check a payment with less data, but with weaker guarantees than checking everything itself.'**
  String get insightsWhitepaperSimpleChangeText;

  /// No description provided for @insightsWhitepaperSimplePrivacyReference.
  ///
  /// In en, this message translates to:
  /// **'§10 · Privacy'**
  String get insightsWhitepaperSimplePrivacyReference;

  /// No description provided for @insightsWhitepaperSimplePrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Public payments, not a private diary'**
  String get insightsWhitepaperSimplePrivacyTitle;

  /// No description provided for @insightsWhitepaperSimplePrivacyText.
  ///
  /// In en, this message translates to:
  /// **'The payment history is public, but it uses keys instead of names. That does not make Bitcoin anonymous: payments can be connected to one another, and sometimes to a person. The paper suggests using new keys to make linking payments harder.'**
  String get insightsWhitepaperSimplePrivacyText;

  /// No description provided for @insightsWhitepaperSimpleSecurityReference.
  ///
  /// In en, this message translates to:
  /// **'§11–12 · Security'**
  String get insightsWhitepaperSimpleSecurityReference;

  /// No description provided for @insightsWhitepaperSimpleSecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'More blocks mean more confidence'**
  String get insightsWhitepaperSimpleSecurityTitle;

  /// No description provided for @insightsWhitepaperSimpleSecurityText.
  ///
  /// In en, this message translates to:
  /// **'A payment becomes harder to undo as more blocks are added after it. This is not a promise that cheating is impossible. The paper’s security argument assumes honest miners control more computing power than an attacker. It is about secure payments—not predicting Bitcoin’s price.'**
  String get insightsWhitepaperSimpleSecurityText;

  /// No description provided for @insightsWhitepaperTechnicalKeyReference.
  ///
  /// In en, this message translates to:
  /// **'§2 · Transactions'**
  String get insightsWhitepaperTechnicalKeyReference;

  /// No description provided for @insightsWhitepaperTechnicalKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Digital signatures & ownership'**
  String get insightsWhitepaperTechnicalKeyTitle;

  /// No description provided for @insightsWhitepaperTechnicalKeyText.
  ///
  /// In en, this message translates to:
  /// **'The paper models a coin as a chain of digital signatures. Each owner signs a hash of the preceding transaction and the next owner’s public key. Signatures establish authorization, but cannot independently establish that an input has not already been spent; transaction ordering requires network consensus.'**
  String get insightsWhitepaperTechnicalKeyText;

  /// No description provided for @insightsWhitepaperTechnicalNotebookReference.
  ///
  /// In en, this message translates to:
  /// **'§3–5 · Time & agreement'**
  String get insightsWhitepaperTechnicalNotebookReference;

  /// No description provided for @insightsWhitepaperTechnicalNotebookTitle.
  ///
  /// In en, this message translates to:
  /// **'Timestamping & chain selection'**
  String get insightsWhitepaperTechnicalNotebookTitle;

  /// No description provided for @insightsWhitepaperTechnicalNotebookText.
  ///
  /// In en, this message translates to:
  /// **'Hash-linked blocks commit to transaction history. Nodes validate transactions and proof of work, then extend the valid chain with the greatest cumulative work. The paper’s “longest chain” terminology refers to accumulated proof of work, not an unconditional preference for block count. Competing branches may temporarily coexist before additional work resolves them.'**
  String get insightsWhitepaperTechnicalNotebookText;

  /// No description provided for @insightsWhitepaperTechnicalWorkReference.
  ///
  /// In en, this message translates to:
  /// **'§4 & §6 · Work & rewards'**
  String get insightsWhitepaperTechnicalWorkReference;

  /// No description provided for @insightsWhitepaperTechnicalWorkTitle.
  ///
  /// In en, this message translates to:
  /// **'Proof of work & economic incentives'**
  String get insightsWhitepaperTechnicalWorkTitle;

  /// No description provided for @insightsWhitepaperTechnicalWorkText.
  ///
  /// In en, this message translates to:
  /// **'Miners search for a nonce whose block hash satisfies the difficulty target. Altering a historical block requires recomputing its proof of work and that of subsequent blocks, then overtaking the honest chain. Newly issued coins and transaction fees incentivize participation; the paper anticipates a transition toward fee-funded rewards.'**
  String get insightsWhitepaperTechnicalWorkText;

  /// No description provided for @insightsWhitepaperTechnicalChangeReference.
  ///
  /// In en, this message translates to:
  /// **'§7–9 · Storage & payments'**
  String get insightsWhitepaperTechnicalChangeReference;

  /// No description provided for @insightsWhitepaperTechnicalChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Merkle proofs & transaction structure'**
  String get insightsWhitepaperTechnicalChangeTitle;

  /// No description provided for @insightsWhitepaperTechnicalChangeText.
  ///
  /// In en, this message translates to:
  /// **'Merkle trees permit transaction inclusion proofs and pruning of old transaction data. Simplified Payment Verification uses block headers and Merkle branches rather than full validation, providing weaker assurances against an attacker. Multiple inputs and outputs allow value aggregation and change; inputs consume previously unspent transaction outputs.'**
  String get insightsWhitepaperTechnicalChangeText;

  /// No description provided for @insightsWhitepaperTechnicalPrivacyReference.
  ///
  /// In en, this message translates to:
  /// **'§10 · Privacy'**
  String get insightsWhitepaperTechnicalPrivacyReference;

  /// No description provided for @insightsWhitepaperTechnicalPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Pseudonymity & linkability'**
  String get insightsWhitepaperTechnicalPrivacyTitle;

  /// No description provided for @insightsWhitepaperTechnicalPrivacyText.
  ///
  /// In en, this message translates to:
  /// **'Privacy relies on separating public keys from real-world identities rather than concealing the transaction graph. New key pairs reduce direct linkage, but multi-input transactions and other observable relationships can reveal common ownership. The proposed model does not guarantee anonymity.'**
  String get insightsWhitepaperTechnicalPrivacyText;

  /// No description provided for @insightsWhitepaperTechnicalSecurityReference.
  ///
  /// In en, this message translates to:
  /// **'§11–12 · Security'**
  String get insightsWhitepaperTechnicalSecurityReference;

  /// No description provided for @insightsWhitepaperTechnicalSecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Probabilistic settlement & assumptions'**
  String get insightsWhitepaperTechnicalSecurityTitle;

  /// No description provided for @insightsWhitepaperTechnicalSecurityText.
  ///
  /// In en, this message translates to:
  /// **'The attacker analysis models a race between honest and adversarial proof-of-work chains. When the attacker’s hash-power share is below the honest share, the probability of catching up decreases with confirmation depth under the paper’s assumptions. Confirmations provide probabilistic, not absolute, finality; the analysis does not establish market value or investment returns.'**
  String get insightsWhitepaperTechnicalSecurityText;

  /// No description provided for @insightsWhitepaperSimpleTakeaway.
  ///
  /// In en, this message translates to:
  /// **'Bitcoin replaces a single trusted bookkeeper with a public history, independently checked rules, and mining work that makes rewriting that history difficult.'**
  String get insightsWhitepaperSimpleTakeaway;

  /// No description provided for @insightsWhitepaperTechnicalTakeaway.
  ///
  /// In en, this message translates to:
  /// **'The contribution is the combination of signature-based authorization, proof-of-work timestamping, independent validation, and incentives to achieve probabilistic consensus without a central intermediary.'**
  String get insightsWhitepaperTechnicalTakeaway;

  /// No description provided for @insightsWhitepaperKeyTakeaway.
  ///
  /// In en, this message translates to:
  /// **'Key takeaway:'**
  String get insightsWhitepaperKeyTakeaway;

  /// No description provided for @insightsWhitepaperReadOriginal.
  ///
  /// In en, this message translates to:
  /// **'Read the original'**
  String get insightsWhitepaperReadOriginal;

  /// No description provided for @insightsWhitepaperDiagramSimple1.
  ///
  /// In en, this message translates to:
  /// **'Only your secret key can approve your payment.'**
  String get insightsWhitepaperDiagramSimple1;

  /// No description provided for @insightsWhitepaperDiagramSimple2.
  ///
  /// In en, this message translates to:
  /// **'Each new page is linked to the page before it.'**
  String get insightsWhitepaperDiagramSimple2;

  /// No description provided for @insightsWhitepaperDiagramSimple3.
  ///
  /// In en, this message translates to:
  /// **'Miners try many guesses to earn the next block.'**
  String get insightsWhitepaperDiagramSimple3;

  /// No description provided for @insightsWhitepaperDiagramSimple4.
  ///
  /// In en, this message translates to:
  /// **'Pay someone and return the leftover to your wallet.'**
  String get insightsWhitepaperDiagramSimple4;

  /// No description provided for @insightsWhitepaperDiagramSimple5.
  ///
  /// In en, this message translates to:
  /// **'Names are hidden, but payments can still be linked.'**
  String get insightsWhitepaperDiagramSimple5;

  /// No description provided for @insightsWhitepaperDiagramSimple6.
  ///
  /// In en, this message translates to:
  /// **'More blocks after a payment build more confidence.'**
  String get insightsWhitepaperDiagramSimple6;

  /// No description provided for @insightsWhitepaperDiagramTechnical1.
  ///
  /// In en, this message translates to:
  /// **'A private key signs; the public key verifies.'**
  String get insightsWhitepaperDiagramTechnical1;

  /// No description provided for @insightsWhitepaperDiagramTechnical2.
  ///
  /// In en, this message translates to:
  /// **'Each block commits to the preceding block’s hash.'**
  String get insightsWhitepaperDiagramTechnical2;

  /// No description provided for @insightsWhitepaperDiagramTechnical3.
  ///
  /// In en, this message translates to:
  /// **'Many nonce attempts; only a valid hash meets the target.'**
  String get insightsWhitepaperDiagramTechnical3;

  /// No description provided for @insightsWhitepaperDiagramTechnical4.
  ///
  /// In en, this message translates to:
  /// **'Inputs fund a payment output and a change output.'**
  String get insightsWhitepaperDiagramTechnical4;

  /// No description provided for @insightsWhitepaperDiagramTechnical5.
  ///
  /// In en, this message translates to:
  /// **'Public keys are visible; identity links may still emerge.'**
  String get insightsWhitepaperDiagramTechnical5;

  /// No description provided for @insightsWhitepaperDiagramTechnical6.
  ///
  /// In en, this message translates to:
  /// **'Later proof of work makes rewriting history harder.'**
  String get insightsWhitepaperDiagramTechnical6;

  /// No description provided for @insightsLightningEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Beyond the base chain'**
  String get insightsLightningEyebrow;

  /// No description provided for @insightsLightningTitle.
  ///
  /// In en, this message translates to:
  /// **'The Lightning Network'**
  String get insightsLightningTitle;

  /// No description provided for @insightsLightningSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Same bitcoin. A different way to pay.'**
  String get insightsLightningSubtitle;

  /// No description provided for @insightsLightningSimpleSummary.
  ///
  /// In en, this message translates to:
  /// **'Lightning lets you send real bitcoin through payment channels instead of recording every payment on Bitcoin’s main chain. Think of a shared tab: you set aside bitcoin, update who owns what as you pay, and settle the final balance on-chain when the channel closes. It is not a new coin.'**
  String get insightsLightningSimpleSummary;

  /// No description provided for @insightsLightningTechnicalSummary.
  ///
  /// In en, this message translates to:
  /// **'Lightning is a Bitcoin layer-2 protocol built from bidirectional payment channels. An on-chain funding output backs off-chain commitment updates. Multi-hop payments commonly use hash time-locked contracts (HTLCs) and onion routing to condition forwarding on a recipient’s payment secret, without publishing each transfer to the base chain.'**
  String get insightsLightningTechnicalSummary;

  /// No description provided for @insightsLightningSimpleStage1Title.
  ///
  /// In en, this message translates to:
  /// **'Open a shared tab'**
  String get insightsLightningSimpleStage1Title;

  /// No description provided for @insightsLightningSimpleStage1Text.
  ///
  /// In en, this message translates to:
  /// **'A channel locks bitcoin in an on-chain transaction. With a self-custodial Lightning wallet, you control your keys; some wallets manage channels for you.'**
  String get insightsLightningSimpleStage1Text;

  /// No description provided for @insightsLightningSimpleStage2Title.
  ///
  /// In en, this message translates to:
  /// **'Send sats through the network'**
  String get insightsLightningSimpleStage2Title;

  /// No description provided for @insightsLightningSimpleStage2Text.
  ///
  /// In en, this message translates to:
  /// **'Payments update channel balances. You do not need a direct channel to every person: a payment can travel through connected channels, with small routing fees.'**
  String get insightsLightningSimpleStage2Text;

  /// No description provided for @insightsLightningSimpleStage3Title.
  ///
  /// In en, this message translates to:
  /// **'Settle on Bitcoin'**
  String get insightsLightningSimpleStage3Title;

  /// No description provided for @insightsLightningSimpleStage3Text.
  ///
  /// In en, this message translates to:
  /// **'Closing the channel returns the final balances on-chain. Many payments can happen between opening and closing, without a separate on-chain transaction each time.'**
  String get insightsLightningSimpleStage3Text;

  /// No description provided for @insightsLightningTechnicalStage1Title.
  ///
  /// In en, this message translates to:
  /// **'Fund a channel'**
  String get insightsLightningTechnicalStage1Title;

  /// No description provided for @insightsLightningTechnicalStage1Text.
  ///
  /// In en, this message translates to:
  /// **'A funding transaction typically creates a 2-of-2 multisignature output. Commitment transactions represent the peers’ balances; revocation mechanisms deter publication of obsolete states.'**
  String get insightsLightningTechnicalStage1Text;

  /// No description provided for @insightsLightningTechnicalStage2Title.
  ///
  /// In en, this message translates to:
  /// **'Update & route off-chain'**
  String get insightsLightningTechnicalStage2Title;

  /// No description provided for @insightsLightningTechnicalStage2Text.
  ///
  /// In en, this message translates to:
  /// **'Peers exchange signed state updates. Multi-hop HTLCs link conditional transfers across channels; the recipient’s preimage enables settlement along the route. Routing fees and directional liquidity constrain paths.'**
  String get insightsLightningTechnicalStage2Text;

  /// No description provided for @insightsLightningTechnicalStage3Title.
  ///
  /// In en, this message translates to:
  /// **'Close & enforce on-chain'**
  String get insightsLightningTechnicalStage3Title;

  /// No description provided for @insightsLightningTechnicalStage3Text.
  ///
  /// In en, this message translates to:
  /// **'A cooperative close settles agreed balances. A unilateral close publishes a commitment transaction and may involve timelocks and additional transactions, with on-chain fees and delayed spendability.'**
  String get insightsLightningTechnicalStage3Text;

  /// No description provided for @insightsLightningSimpleRouting.
  ///
  /// In en, this message translates to:
  /// **'Alice can pay a shop through a connected relay. The relay forwards the payment—it does not receive the shop’s money as its own.'**
  String get insightsLightningSimpleRouting;

  /// No description provided for @insightsLightningTechnicalRouting.
  ///
  /// In en, this message translates to:
  /// **'A multi-hop payment shifts local balances on each channel. HTLC conditions coordinate settlement; onion routing limits each forwarding node’s view, but does not guarantee anonymity.'**
  String get insightsLightningTechnicalRouting;

  /// No description provided for @insightsLightningTradeoffTitle.
  ///
  /// In en, this message translates to:
  /// **'The trade-offs'**
  String get insightsLightningTradeoffTitle;

  /// No description provided for @insightsLightningSimpleTradeoff.
  ///
  /// In en, this message translates to:
  /// **'Fast does not mean guaranteed: a route needs enough spendable balance in the right direction. Payments can fail, and fees vary. Self-custodial channels need monitoring (or a watchtower); a forced close can delay access to funds. A custodial wallet adds trust in its provider.'**
  String get insightsLightningSimpleTradeoff;

  /// No description provided for @insightsLightningTechnicalTradeoff.
  ///
  /// In en, this message translates to:
  /// **'Success depends on directional channel liquidity, reachable peers, and route constraints. Receiving requires inbound liquidity. Non-custodial users must monitor for revoked commitments or delegate monitoring to a watchtower. Custodial balances are claims on a provider, not independently controlled channel funds.'**
  String get insightsLightningTechnicalTradeoff;

  /// No description provided for @insightsLightningResources.
  ///
  /// In en, this message translates to:
  /// **'Lightning resources'**
  String get insightsLightningResources;

  /// No description provided for @insightsLightningSpeedTitle.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get insightsLightningSpeedTitle;

  /// No description provided for @insightsLightningSpeedText.
  ///
  /// In en, this message translates to:
  /// **'Lightning payments often complete in seconds; on-chain confirmation depends on block inclusion.'**
  String get insightsLightningSpeedText;

  /// No description provided for @insightsLightningFeesTitle.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get insightsLightningFeesTitle;

  /// No description provided for @insightsLightningFeesText.
  ///
  /// In en, this message translates to:
  /// **'Routing fees are often small, not always zero. Opening and closing channels incurs on-chain fees.'**
  String get insightsLightningFeesText;

  /// No description provided for @insightsLightningBestSuitedTitle.
  ///
  /// In en, this message translates to:
  /// **'Best suited to'**
  String get insightsLightningBestSuitedTitle;

  /// No description provided for @insightsLightningBestSuitedText.
  ///
  /// In en, this message translates to:
  /// **'Frequent, smaller payments. Large transfers may be constrained by available route liquidity.'**
  String get insightsLightningBestSuitedText;

  /// No description provided for @insightsLightningAlice.
  ///
  /// In en, this message translates to:
  /// **'Alice'**
  String get insightsLightningAlice;

  /// No description provided for @insightsLightningRelay.
  ///
  /// In en, this message translates to:
  /// **'Relay'**
  String get insightsLightningRelay;

  /// No description provided for @insightsLightningShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get insightsLightningShop;

  /// No description provided for @insightsLightningSimpleAliceDetail.
  ///
  /// In en, this message translates to:
  /// **'Your wallet'**
  String get insightsLightningSimpleAliceDetail;

  /// No description provided for @insightsLightningSimpleRelayDetail.
  ///
  /// In en, this message translates to:
  /// **'Connected wallet'**
  String get insightsLightningSimpleRelayDetail;

  /// No description provided for @insightsLightningSimpleShopDetail.
  ///
  /// In en, this message translates to:
  /// **'Gets your sats'**
  String get insightsLightningSimpleShopDetail;

  /// No description provided for @insightsLightningTechnicalAliceDetail.
  ///
  /// In en, this message translates to:
  /// **'Sender'**
  String get insightsLightningTechnicalAliceDetail;

  /// No description provided for @insightsLightningTechnicalRelayDetail.
  ///
  /// In en, this message translates to:
  /// **'Forwarding node'**
  String get insightsLightningTechnicalRelayDetail;

  /// No description provided for @insightsLightningTechnicalShopDetail.
  ///
  /// In en, this message translates to:
  /// **'Recipient'**
  String get insightsLightningTechnicalShopDetail;

  /// No description provided for @insightsLightningSimpleChannel1.
  ///
  /// In en, this message translates to:
  /// **'Channel 1'**
  String get insightsLightningSimpleChannel1;

  /// No description provided for @insightsLightningSimpleChannel2.
  ///
  /// In en, this message translates to:
  /// **'Channel 2'**
  String get insightsLightningSimpleChannel2;

  /// No description provided for @insightsLightningTechnicalChannel1.
  ///
  /// In en, this message translates to:
  /// **'HTLC · hop 1'**
  String get insightsLightningTechnicalChannel1;

  /// No description provided for @insightsLightningTechnicalChannel2.
  ///
  /// In en, this message translates to:
  /// **'HTLC · hop 2'**
  String get insightsLightningTechnicalChannel2;

  /// No description provided for @insightsLightningSimpleDiagramNote.
  ///
  /// In en, this message translates to:
  /// **'No direct Alice-to-shop channel needed'**
  String get insightsLightningSimpleDiagramNote;

  /// No description provided for @insightsLightningTechnicalDiagramNote.
  ///
  /// In en, this message translates to:
  /// **'Off-chain updates · on-chain enforcement'**
  String get insightsLightningTechnicalDiagramNote;

  /// No description provided for @insightsLightningDiagramAria.
  ///
  /// In en, this message translates to:
  /// **'Alice pays a shop through a relay using two connected Lightning channels'**
  String get insightsLightningDiagramAria;

  /// Error when a temporary-password sign-in did not return a password change token
  ///
  /// In en, this message translates to:
  /// **'The server asked for a new password but did not start the change. Please sign in again.'**
  String get authPasswordChangeStartFailed;

  /// Error when the password change token expired (after 10 minutes)
  ///
  /// In en, this message translates to:
  /// **'The time to choose a new password has run out. Sign in with your temporary password again.'**
  String get authPasswordChangeExpired;

  /// Generic error when saving the new password failed
  ///
  /// In en, this message translates to:
  /// **'Your new password could not be saved. Please try again.'**
  String get authPasswordChangeFailed;

  /// Title of the page shown after signing in with a temporary password
  ///
  /// In en, this message translates to:
  /// **'Choose a new password'**
  String get passwordChangeRequiredTitle;

  /// Explains why a new password is required after an administrator issued a temporary one
  ///
  /// In en, this message translates to:
  /// **'You signed in with a temporary password from your administrator. Choose your own password to continue.'**
  String get passwordChangeRequiredDescription;

  /// Password policy hint under the new password field
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters with an uppercase letter, a lowercase letter, a digit and a symbol. It must differ from the temporary password.'**
  String get passwordPolicyHint;

  /// Button that saves the new password and continues signing in
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get passwordChangeRequiredSubmit;

  /// Settings item that deletes the signed-in account
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// Title of the account deletion dialog
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountTitle;

  /// Warning in the account deletion dialog
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account and all of its data: portfolio, wallets, transactions, exchange connections and settings. This cannot be undone.'**
  String get deleteAccountDescription;

  /// Label of the two-factor code field in the account deletion dialog
  ///
  /// In en, this message translates to:
  /// **'Authenticator or recovery code'**
  String get deleteAccountTwoFactorCode;

  /// Label of the two-factor code field when the two-factor status is unknown
  ///
  /// In en, this message translates to:
  /// **'Authenticator code (if two-factor is on)'**
  String get deleteAccountTwoFactorCodeOptional;

  /// Destructive button that deletes the account
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get deleteAccountConfirm;

  /// Error when the password or two-factor code for account deletion is wrong
  ///
  /// In en, this message translates to:
  /// **'The password or two-factor code is incorrect.'**
  String get deleteAccountInvalidCredentials;

  /// Generic error when deleting the account failed
  ///
  /// In en, this message translates to:
  /// **'Your account could not be deleted. Please try again.'**
  String get deleteAccountFailed;

  /// Confirmation after the account was deleted
  ///
  /// In en, this message translates to:
  /// **'Your account and all of its data were deleted.'**
  String get deleteAccountSuccess;

  /// Settings section visible only to administrators
  ///
  /// In en, this message translates to:
  /// **'Administration'**
  String get administration;

  /// Administration item and page title listing the instance's users
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get adminUsers;

  /// Instance switch for headlines and the fear and greed index
  ///
  /// In en, this message translates to:
  /// **'News and fear & greed index'**
  String get adminMarketFeeds;

  /// Explains the market feeds instance switch
  ///
  /// In en, this message translates to:
  /// **'Shows bitcoin headlines and the market sentiment index from third-party services. Turn off so the server only contacts your Esplora API and the price sources.'**
  String get adminMarketFeedsDescription;

  /// Error when the server refuses an admin request with 403
  ///
  /// In en, this message translates to:
  /// **'Only administrators can do this.'**
  String get adminForbidden;

  /// Error when the user list could not be loaded
  ///
  /// In en, this message translates to:
  /// **'The users could not be loaded.'**
  String get adminLoadUsersFailed;

  /// Generic error when an administration action failed
  ///
  /// In en, this message translates to:
  /// **'The change could not be saved. Please try again.'**
  String get adminActionFailed;

  /// Error when the instance settings could not be loaded
  ///
  /// In en, this message translates to:
  /// **'The instance settings could not be loaded.'**
  String get adminLoadSettingsFailed;

  /// Error when the instance settings could not be saved
  ///
  /// In en, this message translates to:
  /// **'The instance settings could not be saved.'**
  String get adminSaveSettingsFailed;

  /// Title of the dialog that shows a temporary password once
  ///
  /// In en, this message translates to:
  /// **'Temporary password'**
  String get adminTemporaryPasswordTitle;

  /// Note under a temporary password
  ///
  /// In en, this message translates to:
  /// **'This password is shown only once. Share it securely: the user must choose a new password at their first sign-in.'**
  String get adminTemporaryPasswordNote;

  /// Tooltip of the button that copies a temporary password
  ///
  /// In en, this message translates to:
  /// **'Copy password'**
  String get adminCopyPassword;

  /// Action and dialog title for adding a user
  ///
  /// In en, this message translates to:
  /// **'Add user'**
  String get adminAddUser;

  /// Explains how adding a user works
  ///
  /// In en, this message translates to:
  /// **'The account gets a temporary password that you hand over. The user chooses their own password at the first sign-in.'**
  String get adminAddUserDescription;

  /// Switch that makes a new user an administrator
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get adminAdministrator;

  /// Explains the administrator switch
  ///
  /// In en, this message translates to:
  /// **'Can manage users and instance settings.'**
  String get adminAdministratorDescription;

  /// Button that creates the new user
  ///
  /// In en, this message translates to:
  /// **'Create user'**
  String get adminCreateUser;

  /// Action that issues a new temporary password
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get adminResetPassword;

  /// Confirmation before resetting a user's password
  ///
  /// In en, this message translates to:
  /// **'Issue a new temporary password for {email}? Their current password stops working and they must choose a new one at the next sign-in.'**
  String adminResetPasswordConfirm(String email);

  /// Action that deletes another user
  ///
  /// In en, this message translates to:
  /// **'Delete user'**
  String get adminDeleteUser;

  /// Destructive confirmation before deleting a user
  ///
  /// In en, this message translates to:
  /// **'Delete {email} permanently? All of their data (portfolio, wallets, transactions, exchange connections and settings) is deleted. This cannot be undone.'**
  String adminDeleteUserConfirm(String email);

  /// Confirmation after a user became an administrator
  ///
  /// In en, this message translates to:
  /// **'The user is now an administrator.'**
  String get adminRoleGranted;

  /// Confirmation after the administrator role was removed
  ///
  /// In en, this message translates to:
  /// **'The user is no longer an administrator.'**
  String get adminRoleRemoved;

  /// Confirmation after a user was deleted
  ///
  /// In en, this message translates to:
  /// **'The user and all of their data were deleted.'**
  String get adminUserDeleted;

  /// Badge marking the signed-in administrator in the user list
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get adminYou;

  /// Badge for administrator accounts
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get adminBadgeAdmin;

  /// Badge for accounts that still use a temporary password
  ///
  /// In en, this message translates to:
  /// **'Must change password'**
  String get adminBadgeMustChangePassword;

  /// Badge for accounts with two-factor sign-in
  ///
  /// In en, this message translates to:
  /// **'2FA'**
  String get adminBadgeTwoFactor;

  /// Tooltip of the per-user actions menu
  ///
  /// In en, this message translates to:
  /// **'User actions'**
  String get adminUserActions;

  /// Action that grants the administrator role
  ///
  /// In en, this message translates to:
  /// **'Make administrator'**
  String get adminMakeAdmin;

  /// Action that removes the administrator role
  ///
  /// In en, this message translates to:
  /// **'Remove administrator'**
  String get adminRemoveAdmin;

  /// No description provided for @desktopStartingTitle.
  ///
  /// In en, this message translates to:
  /// **'Starting Hodler'**
  String get desktopStartingTitle;

  /// No description provided for @desktopStartingBody.
  ///
  /// In en, this message translates to:
  /// **'Setting up the local server and database. The first launch can take a moment.'**
  String get desktopStartingBody;

  /// No description provided for @desktopStagePreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing…'**
  String get desktopStagePreparing;

  /// No description provided for @desktopStageInitializingDatabase.
  ///
  /// In en, this message translates to:
  /// **'Initializing the local database…'**
  String get desktopStageInitializingDatabase;

  /// No description provided for @desktopStageStartingDatabase.
  ///
  /// In en, this message translates to:
  /// **'Starting the local database…'**
  String get desktopStageStartingDatabase;

  /// No description provided for @desktopStageStartingApi.
  ///
  /// In en, this message translates to:
  /// **'Starting the Hodler server…'**
  String get desktopStageStartingApi;

  /// No description provided for @desktopStageWaitingForServer.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the server to be ready…'**
  String get desktopStageWaitingForServer;

  /// No description provided for @desktopStageStopping.
  ///
  /// In en, this message translates to:
  /// **'Stopping the local server…'**
  String get desktopStageStopping;

  /// No description provided for @desktopStartupFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Hodler could not start'**
  String get desktopStartupFailedTitle;

  /// No description provided for @desktopStartupFailedBody.
  ///
  /// In en, this message translates to:
  /// **'The local server did not start.'**
  String get desktopStartupFailedBody;

  /// No description provided for @desktopLogsLabel.
  ///
  /// In en, this message translates to:
  /// **'Logs are saved in:'**
  String get desktopLogsLabel;

  /// No description provided for @desktopRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get desktopRetry;

  /// No description provided for @desktopQuit.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get desktopQuit;

  /// No description provided for @desktopUpdateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get desktopUpdateAvailable;

  /// Banner text naming the new desktop version
  ///
  /// In en, this message translates to:
  /// **'Hodler {version} is available.'**
  String desktopUpdateAvailableWithVersion(String version);

  /// No description provided for @desktopUpdateUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get desktopUpdateUpgrade;

  /// No description provided for @desktopUpdateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading update…'**
  String get desktopUpdateDownloading;

  /// No description provided for @desktopUpdateInstalling.
  ///
  /// In en, this message translates to:
  /// **'Installing update…'**
  String get desktopUpdateInstalling;

  /// No description provided for @desktopUpdateRestarting.
  ///
  /// In en, this message translates to:
  /// **'Hodler will restart to finish the update.'**
  String get desktopUpdateRestarting;

  /// No description provided for @desktopUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'The update could not be installed. Try again or download it from GitHub Releases.'**
  String get desktopUpdateFailed;

  /// No description provided for @desktopUpdateRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get desktopUpdateRetry;

  /// No description provided for @desktopCheckForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get desktopCheckForUpdates;

  /// No description provided for @desktopUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Hodler is up to date'**
  String get desktopUpToDate;

  /// No description provided for @desktopCheckingForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates…'**
  String get desktopCheckingForUpdates;

  /// No description provided for @desktopUpdatesDescription.
  ///
  /// In en, this message translates to:
  /// **'Hodler checks GitHub Releases for desktop updates.'**
  String get desktopUpdatesDescription;

  /// No description provided for @updates.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get updates;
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
