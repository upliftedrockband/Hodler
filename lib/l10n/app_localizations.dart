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
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());
  final String localeName;
  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }
  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fa')
  ];
  String get appTitle;
  String get login;
  String get email;
  String get password;
  String get emailHint;
  String get passwordHint;
  String get createNewAccount;
  String get validationErrorInvalid;
  String get passwordValidation;
  String get emailValidation;
  String get loading;
  String get settings;
  String get personalInformation;
  String get profileDetails;
  String get security;
  String get changePassword;
  String get twoFactorAuth;
  String get biometricLogin;
  String get appPreferences;
  String get appearance;
  String get language;
  String get displayCurrency;
  String get supportAndLegal;
  String get helpCenter;
  String get privacyPolicy;
  String get appVersion;
  String get logout;
  String get searchLanguages;
  String get noLanguagesFound;
  String get noCurrenciesFound;
  String get languageUpdated;
  String get currencyUpdated;
  String get failedToChangeDisplayCurrency;
  String get themeUpdated;
  String get profileUpdated;
  String get passwordChanged;
  String error(String message);
  String get settingsServiceNotAvailable;
  String get portfolioValue;
  String get portfolioOverview;
  String get lastUpdated;
  String get today;
  String get transactions;
  String get noTransactions;
  String get addTransaction;
  String get updateTransaction;
  String get deleteTransaction;
  String get confirmDeletion;
  String get deleteTransactionConfirm;
  String get cancel;
  String get delete;
  String get save;
  String get edit;
  String get next;
  String get back;
  String get connect;
  String get disconnect;
  String get transactionDetails;
  String get fiatPrice;
  String get confirmDeleteTransaction;
  String get connectBitcoinWallet;
  String get syncFromBitcoinWallet;
  String get importFromExchange;
  String get selectExchangeHint;
  String get noWalletsConnected;
  String get connectFirstWallet;
  String get noExchangesConnected;
  String get disconnectWallet;
  String get disconnectExchange;
  String get copied;
  String get addressCopied;
  String labelCopied(String label);
  String get pleaseEnterAddressAndName;
  String get tapToChooseAvatar;
  String get saveAvatar;
  String get bitcoinPriceCatalog;
  String get waitingForPriceUpdates;
  String get sort;
  String get remove;
  String get removeAllTransactions;
  String get helpCenterComingSoon;
  String get privacyPolicyComingSoon;
  String get twoFactorAuthComingSoon;
  String get dark;
  String get light;
  String get system;
  String get noTransactionsTitle;
  String get noTransactionsDescription;
  String get connectedWallets;
  String get connectedExchanges;
  String get connectExchangeToSync;
  String get exchangeConnectedSuccess;
  String get dashboard;
  String get account;
  String get name;
  String get balance;
  String get pleaseEnterBothAddressAndName;
  String get areYouSureDisconnectWallet;
  String connectedSince(String date);
  String get filter;
  String get sortBy;
  String get date;
  String get amount;
  String get type;
  String get ascending;
  String get descending;
  String get apply;
  String get reset;
  String get filterTransactions;
  String get transactionType;
  String get buy;
  String get sell;
  String get sent;
  String get received;
  String get all;
  String get dateRange;
  String get from;
  String get to;
  String get source;
  String get wallet;
  String get exchange;
  String get manual;
  String get editTransaction;
  String get bitcoinAmount;
  String get fiatAmount;
  String get fiatCurrency;
  String get sourceType;
  String get walletName;
  String get walletAddress;
  String get exchangeName;
  String get transactionAdded;
  String get transactionUpdated;
  String get transactionDeleted;
  String get pleaseSelectTransactionType;
  String get pleaseEnterBitcoinAmount;
  String get pleaseEnterFiatAmount;
  String get pleaseSelectSourceType;
  String get total;
  String get details;
  String get timestamp;
  String get confirmDelete;
  String get areYouSureDeleteTransaction;
  String get metrics;
  String get overview;
  String get totalValue;
  String get returnLabel;
  String get roi;
  String get connectExchange;
  String get connectWallet;
  String get enterWalletAddress;
  String get enterWalletName;
  String get finish;
  String step(int current, int total);
  String get selectExchange;
  String get enterApiKey;
  String get enterApiKeyHint;
  String get apiKeyRequired;
  String get enterApiSecret;
  String get apiSecretRequired;
  String get apiKey;
  String get apiSecret;
  String get verifying;
  String get verified;
  String get connectionFailed;
  String get retry;
  String get noData;
  String get refresh;
  String get search;
  String get searchCurrencies;
  String get searchCurrenciesHint;
  String get optional;
  String get fiatAmountRange;
  String get bitcoinAmountRange;
  String filterWithCount(int count);
  String get netFiatSpent;
  String get noTransactionsMatchFilters;
  String get tryAdjustingFilters;
  String get transactionSource;
  String get dateTime;
  String get whenDidYouBuySell;
  String get howMuchBitcoin;
  String get howMuchFiat;
  String get walletNameOptional;
  String get connectedWalletOptional;
  String get sortTransactions;
  String get pleaseEnterValidNumber;
  String get connected;
  String get notSyncedYet;
  String get confirmDisconnectWallet;
  String get confirmDisconnectExchange;
  String get removeAllTransactionsFromSource;
  String get lastSynced;
  String get chooseExchange;
  String get enterApiKeys;
  String get choose;
  String get configure;
  String get enterAddressAndName;
  String get walletDetails;
  String get recentTransactions;
  String get address;
  String get copyAddress;
  String get timePeriod;
  String get selectDateRange;
  String get resetFilters;
  String get chain;
  String get status;
  String get transactionHash;
  String get pricePerCoin;
  String get fee;
  String get noFee;
  String get marketPrice;
  String get currency;
  String get transactionId;
  String get selectServer;
  String get selectServerSubtitle;
  String get serverAddress;
  String get serverAddressHint;
  String get changeServer;
  String get serverUrlValidationRequired;
  String get serverUrlValidationInvalid;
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
      'that was used.');
}