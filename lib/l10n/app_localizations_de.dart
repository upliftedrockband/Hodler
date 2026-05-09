// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Hodler';

  @override
  String get login => 'Anmelden';

  @override
  String get email => 'E-Mail';

  @override
  String get password => 'Passwort';

  @override
  String get emailHint => 'beispiel@mail.com';

  @override
  String get passwordHint => '********';

  @override
  String get createNewAccount => 'Neues Konto erstellen';

  @override
  String get validationErrorInvalid => 'Ups, das reicht leider nicht..';

  @override
  String get passwordValidation =>
      'Passwort muss mindestens 6 Zeichen lang sein';

  @override
  String get emailValidation => 'Bitte geben Sie eine gültige E-Mail ein';

  @override
  String get loading => 'Lädt...';

  @override
  String get settings => 'Einstellungen';

  @override
  String get personalInformation => 'Persönliche Informationen';

  @override
  String get profileDetails => 'Profildetails';

  @override
  String get security => 'Sicherheit';

  @override
  String get changePassword => 'Passwort ändern';

  @override
  String get twoFactorAuth => 'Zwei-Faktor-Authentifizierung';

  @override
  String get biometricLogin => 'Biometrische Anmeldung';

  @override
  String get appPreferences => 'App-Einstellungen';

  @override
  String get appearance => 'Erscheinungsbild';

  @override
  String get language => 'Sprache';

  @override
  String get displayCurrency => 'Anzeigewährung';

  @override
  String get supportAndLegal => 'Support & Rechtliches';

  @override
  String get helpCenter => 'Hilfezentrum';

  @override
  String get privacyPolicy => 'Datenschutzrichtlinie';

  @override
  String get appVersion => 'App-Version';

  @override
  String get logout => 'Abmelden';

  @override
  String get searchLanguages => 'Sprachen suchen';

  @override
  String get noLanguagesFound => 'Keine Sprachen gefunden';

  @override
  String get noCurrenciesFound => 'Keine Währungen gefunden';

  @override
  String get languageUpdated => 'Sprache erfolgreich aktualisiert';

  @override
  String get currencyUpdated => 'Währung erfolgreich aktualisiert';

  @override
  String get failedToChangeDisplayCurrency =>
      'Fehler beim Ändern der Anzeigewährung';

  @override
  String get themeUpdated => 'Theme erfolgreich aktualisiert';

  @override
  String get profileUpdated => 'Profil erfolgreich aktualisiert';

  @override
  String get passwordChanged => 'Passwort erfolgreich geändert';

  @override
  String error(String message) {
    return 'Fehler: $message';
  }

  @override
  String get settingsServiceNotAvailable =>
      'Einstellungsdienst nicht verfügbar';

  @override
  String get portfolioValue => 'Portfoliowert';

  @override
  String get portfolioOverview => 'Portfolio-Übersicht';

  @override
  String get lastUpdated => 'Zuletzt aktualisiert';

  @override
  String get today => 'Heute';

  @override
  String get transactions => 'Transaktionen';

  @override
  String get noTransactions => 'Keine Transaktionen';

  @override
  String get addTransaction => 'Transaktion hinzufügen';

  @override
  String get updateTransaction => 'Transaktion aktualisieren';

  @override
  String get deleteTransaction => 'Transaktion löschen';

  @override
  String get confirmDeletion => 'Löschen bestätigen';

  @override
  String get deleteTransactionConfirm =>
      'Möchten Sie diese Transaktion wirklich löschen?';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get delete => 'Löschen';

  @override
  String get save => 'Speichern';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get next => 'Weiter';

  @override
  String get back => 'Zurück';

  @override
  String get connect => 'Verbinden';

  @override
  String get disconnect => 'Trennen';

  @override
  String get transactionDetails => 'Transaktionsdetails';

  @override
  String get fiatPrice => 'Fiat-Preis';

  @override
  String get confirmDeleteTransaction =>
      'Möchten Sie diese Transaktion wirklich löschen?';

  @override
  String get connectBitcoinWallet => 'Bitcoin-Wallet verbinden';

  @override
  String get syncFromBitcoinWallet => 'Mit Bitcoin-Wallet synchronisieren';

  @override
  String get importFromExchange => 'Von Börse importieren';

  @override
  String get selectExchangeHint =>
      'Wählen Sie eine Börse aus der Liste aus, um fortzufahren.';

  @override
  String get noWalletsConnected => 'Noch keine Wallets verbunden.';

  @override
  String get connectFirstWallet =>
      'Verbinden Sie Ihr erstes Wallet, um zu beginnen!';

  @override
  String get noExchangesConnected => 'Noch keine Börsen verbunden.';

  @override
  String get disconnectWallet => 'Wallet trennen';

  @override
  String get disconnectExchange => 'Börse trennen';

  @override
  String get copied => 'Kopiert!';

  @override
  String get addressCopied => 'Adresse kopiert!';

  @override
  String labelCopied(String label) {
    return '$label kopiert!';
  }

  @override
  String get pleaseEnterAddressAndName =>
      'Bitte geben Sie sowohl Adresse als auch Name ein';

  @override
  String get tapToChooseAvatar =>
      'Tippen Sie, um ein Wallet-Avatar auszuwählen';

  @override
  String get saveAvatar => 'Avatar speichern';

  @override
  String get bitcoinPriceCatalog => 'Bitcoin-Preiskatalog';

  @override
  String get waitingForPriceUpdates => 'Warten auf Preisaktualisierungen...';

  @override
  String get sort => 'Sortieren';

  @override
  String get remove => 'Entfernen';

  @override
  String get removeAllTransactions =>
      'Alle Transaktionen aus dieser Quelle entfernen';

  @override
  String get helpCenterComingSoon => 'Hilfezentrum - Demnächst verfügbar';

  @override
  String get privacyPolicyComingSoon =>
      'Datenschutzrichtlinie - Demnächst verfügbar';

  @override
  String get twoFactorAuthComingSoon =>
      'Zwei-Faktor-Authentifizierung - Demnächst verfügbar';

  @override
  String get dark => 'Dunkel';

  @override
  String get light => 'Hell';

  @override
  String get system => 'System';

  @override
  String get noTransactionsTitle => 'Keine Transaktionen';

  @override
  String get noTransactionsDescription =>
      'Sie haben noch keine Transaktionen hinzugefügt. Fügen Sie sie manuell über die Plus-Schaltfläche unten hinzu oder importieren Sie sie automatisch aus einer Krypto-Wallet oder einer Börse!';

  @override
  String get connectedWallets => 'Verbundene Wallets';

  @override
  String get connectedExchanges => 'Verbundene Börsen';

  @override
  String get connectExchangeToSync =>
      'Verbinden Sie eine Börse, um Ihre Transaktionen automatisch zu synchronisieren!';

  @override
  String get exchangeConnectedSuccess => 'Börse erfolgreich verbunden!';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get account => 'Konto';

  @override
  String get name => 'Name';

  @override
  String get balance => 'Guthaben';

  @override
  String get pleaseEnterBothAddressAndName =>
      'Bitte geben Sie sowohl Adresse als auch Name ein';

  @override
  String get areYouSureDisconnectWallet =>
      'Möchten Sie dieses Wallet wirklich trennen?';

  @override
  String connectedSince(String date) {
    return 'Verbunden seit $date';
  }

  @override
  String get filter => 'Filtern';

  @override
  String get sortBy => 'Sortieren nach';

  @override
  String get date => 'Datum';

  @override
  String get amount => 'Betrag';

  @override
  String get type => 'Typ';

  @override
  String get ascending => 'Aufsteigend';

  @override
  String get descending => 'Absteigend';

  @override
  String get apply => 'Anwenden';

  @override
  String get reset => 'Zurücksetzen';

  @override
  String get filterTransactions => 'Transaktionen filtern';

  @override
  String get transactionType => 'Transaktionstyp';

  @override
  String get buy => 'Kaufen';

  @override
  String get sell => 'Verkaufen';

  @override
  String get sent => 'Gesendet';

  @override
  String get received => 'Empfangen';

  @override
  String get all => 'Alle';

  @override
  String get dateRange => 'Datumsbereich';

  @override
  String get from => 'Von';

  @override
  String get to => 'Bis';

  @override
  String get source => 'Quelle';

  @override
  String get wallet => 'Wallet';

  @override
  String get exchange => 'Börse';

  @override
  String get manual => 'Manuell';

  @override
  String get editTransaction => 'Transaktion bearbeiten';

  @override
  String get bitcoinAmount => 'Bitcoin-Betrag';

  @override
  String get fiatAmount => 'Fiat-Betrag';

  @override
  String get fiatCurrency => 'Fiat-Währung';

  @override
  String get sourceType => 'Quellentyp';

  @override
  String get walletName => 'Wallet-Name';

  @override
  String get walletAddress => 'Wallet-Adresse';

  @override
  String get exchangeName => 'Börsenname';

  @override
  String get transactionAdded => 'Transaktion erfolgreich hinzugefügt';

  @override
  String get transactionUpdated => 'Transaktion erfolgreich aktualisiert';

  @override
  String get transactionDeleted => 'Transaktion erfolgreich gelöscht';

  @override
  String get pleaseSelectTransactionType =>
      'Bitte wählen Sie einen Transaktionstyp';

  @override
  String get pleaseEnterBitcoinAmount => 'Bitte Bitcoin-Betrag eingeben';

  @override
  String get pleaseEnterFiatAmount => 'Bitte Fiat-Betrag eingeben';

  @override
  String get pleaseSelectSourceType => 'Bitte Quellentyp auswählen';

  @override
  String get total => 'Gesamt';

  @override
  String get details => 'Details';

  @override
  String get timestamp => 'Zeitstempel';

  @override
  String get confirmDelete => 'Löschen bestätigen';

  @override
  String get areYouSureDeleteTransaction =>
      'Möchten Sie diese Transaktion wirklich löschen?';

  @override
  String get metrics => 'Metriken';

  @override
  String get overview => 'Übersicht';

  @override
  String get totalValue => 'Gesamtwert';

  @override
  String get returnLabel => 'Rendite';

  @override
  String get roi => 'ROI';

  @override
  String get connectExchange => 'Börse verbinden';

  @override
  String get connectWallet => 'Wallet verbinden';

  @override
  String get enterWalletAddress => 'Wallet-Adresse eingeben';

  @override
  String get enterWalletName => 'Wallet-Namen eingeben';

  @override
  String get finish => 'Fertig';

  @override
  String step(int current, int total) {
    return 'Schritt $current von $total';
  }

  @override
  String get selectExchange => 'Börse auswählen';

  @override
  String get enterApiKey => 'API-Schlüssel eingeben';

  @override
  String get enterApiKeyHint =>
      'Sie finden Ihre API-Schlüssel in den Einstellungen Ihres Börsenkontos.';

  @override
  String get apiKeyRequired => 'API-Schlüssel ist erforderlich';

  @override
  String get enterApiSecret => 'API-Secret eingeben';

  @override
  String get apiSecretRequired => 'API-Secret ist erforderlich';

  @override
  String get apiKey => 'API-Schlüssel';

  @override
  String get apiSecret => 'API-Secret';

  @override
  String get verifying => 'Überprüfung...';

  @override
  String get verified => 'Verifiziert';

  @override
  String get connectionFailed => 'Verbindung fehlgeschlagen';

  @override
  String get retry => 'Wiederholen';

  @override
  String get noData => 'Keine Daten verfügbar';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get search => 'Suchen';

  @override
  String get searchCurrencies => 'Währungen suchen...';

  @override
  String get searchCurrenciesHint =>
      'Beginnen Sie mit der Eingabe für die Währung';

  @override
  String get optional => 'Optional';

  @override
  String get fiatAmountRange => 'Fiat-Betragsbereich';

  @override
  String get bitcoinAmountRange => 'Bitcoin-Betragsbereich';

  @override
  String filterWithCount(int count) {
    return 'Filter ($count)';
  }

  @override
  String get netFiatSpent => 'Netto-Fiat-Ausgaben';

  @override
  String get noTransactionsMatchFilters =>
      'Keine Transaktionen entsprechen Ihren Filtern';

  @override
  String get tryAdjustingFilters =>
      'Versuchen Sie, Ihre Filterkriterien anzupassen';

  @override
  String get transactionSource => 'Transaktionsquelle';

  @override
  String get dateTime => 'Datum & Uhrzeit';

  @override
  String get whenDidYouBuySell => 'Wann haben Sie gekauft/verkauft?';

  @override
  String get howMuchBitcoin => 'Wie viel Bitcoin?';

  @override
  String get howMuchFiat => 'Wie viel Fiat?';

  @override
  String get walletNameOptional => 'Wallet-Name (Optional)';

  @override
  String get connectedWalletOptional => 'Verbundenes Wallet (Optional)';

  @override
  String get sortTransactions => 'Transaktionen sortieren';

  @override
  String get pleaseEnterValidNumber => 'Bitte geben Sie eine gültige Zahl ein';

  @override
  String get connected => 'Verbunden';

  @override
  String get notSyncedYet => 'Noch nicht synchronisiert';

  @override
  String get confirmDisconnectWallet =>
      'Möchten Sie dieses Wallet wirklich trennen?';

  @override
  String get confirmDisconnectExchange =>
      'Möchten Sie diese Börse wirklich trennen?';

  @override
  String get removeAllTransactionsFromSource =>
      'Alle Transaktionen aus dieser Quelle entfernen';

  @override
  String get lastSynced => 'Zuletzt synchronisiert';

  @override
  String get chooseExchange => 'Exchange wählen';

  @override
  String get enterApiKeys => 'API-Schlüssel eingeben';

  @override
  String get choose => 'Wählen';

  @override
  String get configure => 'Konfigurieren';

  @override
  String get enterAddressAndName => 'Adresse und Namen eingeben';

  @override
  String get walletDetails => 'Wallet Details';

  @override
  String get recentTransactions => 'Letzte Transaktionen';

  @override
  String get address => 'Adresse';

  @override
  String get copyAddress => 'Adresse kopieren';

  @override
  String get timePeriod => 'Zeitraum';

  @override
  String get selectDateRange => 'Datumsbereich wählen';

  @override
  String get resetFilters => 'Filter zurücksetzen';

  @override
  String get chain => 'Chain';

  @override
  String get status => 'Status';

  @override
  String get transactionHash => 'Transaktionshash';

  @override
  String get pricePerCoin => 'Preis pro Coin';

  @override
  String get fee => 'Gebühr';

  @override
  String get noFee => 'Keine Gebühr';

  @override
  String get marketPrice => 'Marktpreis';

  @override
  String get currency => 'Währung';

  @override
  String get transactionId => 'Transaktions-ID';

  @override
  String get selectServer => 'Server auswählen';

  @override
  String get selectServerSubtitle =>
      'Gib die Adresse deines Hodler-Servers ein, um dich zu verbinden.';

  @override
  String get serverAddress => 'Serveradresse';

  @override
  String get serverAddressHint => 'https://your-server.com';

  @override
  String get changeServer => 'Server wechseln';

  @override
  String get serverUrlValidationRequired => 'Serveradresse ist erforderlich.';

  @override
  String get serverUrlValidationInvalid =>
      'Gib eine gültige URL ein, die mit http:// oder https:// beginnt.';

  @override
  String get dataManagement => 'Data Management';

  @override
  String get taxExemptionPeriod => 'Steuerbefreiungszeitraum';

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
}
