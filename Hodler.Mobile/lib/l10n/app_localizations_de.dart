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
  String get registrationClosedHint =>
      'Die Registrierung ist auf dieser Instanz geschlossen. Bitte den Betreiber um ein Konto.';

  @override
  String get validationErrorInvalid => 'Ups, das reicht leider nicht..';

  @override
  String get passwordValidation =>
      'Passwort muss mindestens 6 Zeichen lang sein';

  @override
  String get passwordPolicyRequirements =>
      'Mindestens 8 Zeichen, darunter ein Großbuchstabe, ein Kleinbuchstabe, eine Ziffer und ein Sonderzeichen.';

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
  String get biometricLoginDescription =>
      'Entsperre die App mit deinem Fingerabdruck oder Gesicht.';

  @override
  String get biometricLoginUnavailable =>
      'Biometrische Anmeldung ist auf diesem Gerät nicht verfügbar.';

  @override
  String get biometricLoginEnableReason =>
      'Bestätige deine Identität, um die biometrische Anmeldung zu aktivieren';

  @override
  String get biometricLoginEnabled => 'Biometrische Anmeldung aktiviert';

  @override
  String get biometricLoginDisabled => 'Biometrische Anmeldung deaktiviert';

  @override
  String get biometricLoginFailed =>
      'Biometrische Authentifizierung fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get biometricUnlockTitle => 'Hodler entsperren';

  @override
  String get biometricUnlockReason =>
      'Bestätige deine Identität, um auf dein Portfolio zuzugreifen';

  @override
  String get biometricUnlockButton => 'Mit Biometrie entsperren';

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
  String get openLandingPage => 'Landingpage öffnen';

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
  String get editNote => 'Notiz bearbeiten';

  @override
  String get editWallet => 'Wallet bearbeiten';

  @override
  String get notes => 'Notizen';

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
  String get connectedExchange => 'Verbundene Börse';

  @override
  String get active => 'Aktiv';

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
  String get savingTransaction => 'Wird gespeichert…';

  @override
  String get optionalNotesHint => 'Optionale Notizen…';

  @override
  String get transactionSaveSlow =>
      'Der Server braucht länger als üblich. Bitte kurz warten.';

  @override
  String get transactionSaveTimedOut =>
      'Der Server hat nicht rechtzeitig bestätigt. Die Transaktion wurde möglicherweise nicht gespeichert – prüfe die Transaktionsliste, bevor du sie erneut hinzufügst.';

  @override
  String get transactionSaveFailed =>
      'Die Transaktion konnte nicht gespeichert werden. Deine Eingaben sind noch da – versuche es erneut.';

  @override
  String get transactionUpdated => 'Transaktion erfolgreich aktualisiert';

  @override
  String get transactionDeleted => 'Transaktion erfolgreich gelöscht';

  @override
  String get exportTransactions => 'Export';

  @override
  String get transactionsExportSuccess =>
      'Transaktionen erfolgreich exportiert';

  @override
  String get transactionsExportError =>
      'Transaktionen konnten nicht exportiert werden';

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
  String get enterPassphrase => 'Passphrase oder Memo eingeben';

  @override
  String get passphraseRequired => 'Passphrase ist erforderlich';

  @override
  String get passphrase => 'Passphrase';

  @override
  String get verifying => 'Überprüfung...';

  @override
  String get verified => 'Verifiziert';

  @override
  String get connectionFailed => 'Verbindung fehlgeschlagen';

  @override
  String get weekly => 'wöchentlich';

  @override
  String get yearly => 'jährlich';

  @override
  String get monthly => 'monatlich';

  @override
  String get january => 'Januar';

  @override
  String get february => 'Februar';

  @override
  String get march => 'März';

  @override
  String get april => 'April';

  @override
  String get may => 'Mai';

  @override
  String get june => 'Juni';

  @override
  String get july => 'Juli';

  @override
  String get august => 'August';

  @override
  String get september => 'September';

  @override
  String get october => 'Oktober';

  @override
  String get november => 'November';

  @override
  String get december => 'Dezember';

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
  String get exchangeNotSupported => 'Von Hodler nicht unterstützt';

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
  String get chooseExchange => 'Börse wählen';

  @override
  String get enterApiKeys => 'API-Schlüssel eingeben';

  @override
  String get choose => 'Wählen';

  @override
  String get configure => 'Konfigurieren';

  @override
  String get enterAddressAndName => 'Adresse und Namen eingeben';

  @override
  String get treatTransactionsAsInvestments =>
      'Transaktionen als Investitionen behandeln';

  @override
  String get treatTransactionsAsInvestmentsInfo =>
      'Eingehende Transaktionen zählen als Käufe und ausgehende als Verkäufe. So fließt die Aktivität dieser Wallet in Portfoliowert und Rendite ein.';

  @override
  String get walletDetails => 'Wallet-Details';

  @override
  String get recentTransactions => 'Letzte Transaktionen';

  @override
  String get address => 'Adresse';

  @override
  String get copy => 'Kopieren';

  @override
  String get explore => 'Erkunden';

  @override
  String get copyAddress => 'Adresse kopieren';

  @override
  String get timePeriod => 'Zeitraum';

  @override
  String get selectDateRange => 'Datumsbereich wählen';

  @override
  String get resetFilters => 'Filter zurücksetzen';

  @override
  String get chain => 'Blockchain';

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
  String get dataManagement => 'Datenverwaltung';

  @override
  String get taxExemptionPeriod => 'Steuerbefreiungszeitraum';

  @override
  String get taxExemptionAlwaysTaxable => 'Immer steuerpflichtig';

  @override
  String get taxExemptionPeriodDescription =>
      'Lege fest, wie lange du Bitcoin halten musst, bevor ein Verkauf steuerfrei ist. Wähle „Immer steuerpflichtig“, wenn Gewinne in deinem Land nie steuerfrei sind, 0 für keine Mindesthaltedauer oder eine Anzahl an Jahren.';

  @override
  String taxExemptionPeriodYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Jahre',
      one: '1 Jahr',
      zero: 'Kein Minimum',
    );
    return '$_temp0';
  }

  @override
  String get taxExemptionPeriodUpdated =>
      'Steuerbefreiungszeitraum aktualisiert';

  @override
  String get failedToChangeTaxExemptionPeriod =>
      'Der Steuerbefreiungszeitraum konnte nicht geändert werden. Bitte versuche es erneut.';

  @override
  String get backupPortfolio => 'Portfolio sichern';

  @override
  String get backupPortfolioInfo =>
      'Speichern Sie eine Kopie Ihrer Portfoliodaten als JSON-Datei';

  @override
  String get restorePortfolio => 'Portfolio wiederherstellen';

  @override
  String get restorePortfolioInfo =>
      'Stellen Sie Ihr Portfolio aus einer zuvor gespeicherten Sicherungsdatei wieder her';

  @override
  String get restoreFromBackup => 'Aus Sicherung wiederherstellen';

  @override
  String get portfolioBackupSuccess =>
      'Portfolio-Sicherung erfolgreich gespeichert';

  @override
  String get portfolioRestoreSuccess =>
      'Portfolio erfolgreich wiederhergestellt';

  @override
  String get portfolioBackupError => 'Portfolio-Sicherung fehlgeschlagen';

  @override
  String get backupWithoutEncryptionTitle =>
      'Ohne Verschlüsselung exportieren?';

  @override
  String get backupWithoutEncryptionBody =>
      'Die Datei enthält deine gesamte Transaktionshistorie im Klartext. Jeder, der sie öffnet, kann sie lesen. Fortfahren?';

  @override
  String get backupWithoutEncryptionConfirm => 'Unverschlüsselt exportieren';

  @override
  String get portfolioRestoreError =>
      'Portfolio-Wiederherstellung fehlgeschlagen';

  @override
  String get encryptionKey => 'Verschlüsselungsschlüssel';

  @override
  String get encryptionKeyHint =>
      'Optional – verwenden Sie dies, wenn Ihre Sicherung verschlüsselt ist';

  @override
  String get selectBackupFile => 'Sicherungsdatei auswählen';

  @override
  String get backupFileName => 'portfolio-backup.json';

  @override
  String get failedToLoadProfile => 'Profil konnte nicht geladen werden';

  @override
  String get failedToUpdateProfile => 'Profil konnte nicht aktualisiert werden';

  @override
  String get failedToChangePassword => 'Passwort konnte nicht geändert werden';

  @override
  String get failedToUploadAvatar => 'Avatar konnte nicht hochgeladen werden';

  @override
  String get currentPassword => 'Aktuelles Passwort';

  @override
  String get newPassword => 'Neues Passwort';

  @override
  String get confirmNewPassword => 'Neues Passwort bestätigen';

  @override
  String get displayName => 'Anzeigename';

  @override
  String get changeAvatar => 'Avatar ändern';

  @override
  String get connectWalletOrExchange =>
      'Verbinden Sie eine Wallet oder Börse, um mit dem Tracking Ihres Portfolios zu beginnen';

  @override
  String get helpAboutTitle => 'Über Hodler';

  @override
  String get helpAboutBody =>
      'Hodler ist ein datenschutzorientierter Bitcoin-Portfolio-Tracker, der Ihnen hilft, Ihre Investitionen über Wallets und Börsen hinweg zu überwachen. Verfolgen Sie Ihre BTC-Bestände, berechnen Sie Gewinne und Verluste und behalten Sie Ihr Portfolio im Blick.';

  @override
  String get helpCenterIntro =>
      'Antworten auf die häufigsten Fragen zu Hodler, Wallets, Börsen und Ihrem Portfolio. Wenn Sie nicht fündig werden, eröffnen Sie bitte ein Issue auf GitHub.';

  @override
  String get helpWalletsTitle => 'Wallets verbinden';

  @override
  String get helpWalletsBody =>
      'So verbinden Sie eine Bitcoin-Wallet:\n1. Tippen Sie im Dashboard auf die Schaltfläche +\n2. Wählen Sie Wallet\n3. Wählen Sie eine Hardware- oder Software-Wallet und folgen Sie den Anweisungen, oder fügen Sie Ihre Bitcoin-Adresse manuell ein\n4. Geben Sie Ihrer Wallet einen Namen und wählen Sie einen Avatar\nIhr Wallet-Guthaben und Ihre Transaktionen werden automatisch synchronisiert.';

  @override
  String get helpExchangesTitle => 'Börsen verbinden';

  @override
  String get helpExchangesBody =>
      'So verbinden Sie eine Krypto-Börse:\n1. Tippen Sie im Dashboard auf die Schaltfläche +\n2. Wählen Sie Börse\n3. Wählen Sie Ihre Börse aus der Liste\n4. Geben Sie Ihren API-Schlüssel und Ihr Secret ein\nIhre Börsen-Transaktionen werden automatisch synchronisiert.';

  @override
  String get helpDashboardTitle => 'Dashboard verstehen';

  @override
  String get helpDashboardBody =>
      'Das Dashboard gibt Ihnen einen vollständigen Überblick über Ihr Bitcoin-Portfolio:\nPortfoliowert – Gesamtwert Ihrer BTC-Bestände\nP/L – Gewinn oder Verlust für den ausgewählten Zeitraum\nDiagramm – visualisiert den Portfoliowert im Zeitverlauf\nMetriken – wichtige Kennzahlen wie Gesamt-BTC, Durchschnittspreis, netto investiert\nJahresperformance – jährliches Gewinn-/Verlustdiagramm';

  @override
  String get helpTransactionsTitle => 'Transaktionen';

  @override
  String get helpTransactionsBody =>
      'Sehen Sie alle Ihre Bitcoin-Transaktionen auf der Seite Transaktionen. Sie können nach Typ, Zeitraum, Betrag und Quelle filtern. Nach Datum oder Betrag sortieren. Manuelle Transaktionen hinzufügen. Zum Löschen oder Bearbeiten wischen.';

  @override
  String get helpPrivacyTitle => 'Datenschutz und Sicherheit';

  @override
  String get helpPrivacyBody =>
      'Hodler nimmt Ihren Datenschutz ernst:\nIhre API-Schlüssel werden sicher und verschlüsselt gespeichert\nAlle Daten werden über HTTPS übertragen\nWir verfolgen oder teilen Ihre Portfoliodaten nicht\nSie behalten die volle Kontrolle über Ihre Mittel – Hodler ist schreibgeschützt';

  @override
  String get helpSupportTitle => 'Brauchen Sie weitere Hilfe?';

  @override
  String get helpSupportBody =>
      'Für zusätzlichen Support kontaktieren Sie uns auf GitHub.';

  @override
  String get privacyLastUpdated => 'Zuletzt aktualisiert: November 2026';

  @override
  String get privacyIntro =>
      'Hodler verpflichtet sich zum Schutz Ihrer Privatsphäre. Diese Datenschutzerklärung erklärt, wie wir Ihre Informationen erfassen, verwenden und schützen.';

  @override
  String get privacyCollectTitle => 'Welche Informationen wir erfassen';

  @override
  String get privacyCollectBody =>
      'Wir erfassen nur die minimal notwendigen Informationen:\nKontoinformationen: E-Mail und Passwort zur Authentifizierung\nPortfoliodaten: Bitcoin-Adressen, Transaktionsverlauf, API-Schlüssel von Börsen\nEinstellungen: Anzeigewährung, Theme-Präferenz, Sprachauswahl\nWir erfassen KEINE persönlichen Identifikationsdaten, Standortdaten, Gerätekennungen oder Nutzungsanalysen.';

  @override
  String get privacyUseTitle => 'Wie wir Ihre Informationen verwenden';

  @override
  String get privacyUseBody =>
      'Ihre Informationen werden ausschließlich verwendet, um Portfolio-Tracking und Visualisierung bereitzustellen, Transaktionsdaten von verbundenen Börsen zu synchronisieren und Ihre App-Erfahrung zu personalisieren. Wir verkaufen, handeln oder teilen Ihre persönlichen Informationen niemals mit Dritten.';

  @override
  String get privacySecurityTitle => 'Datenspeicherung und Sicherheit';

  @override
  String get privacySecurityBody =>
      'Wir setzen branchenübliche Sicherheitsmaßnahmen ein, darunter Ende-zu-Ende-Verschlüsselung für sensible Daten während der Übertragung, verschlüsselte Speicherung für API-Schlüssel und Secrets, sichere Authentifizierung mit JWT-Tokens und regelmäßige Sicherheitsprüfungen.';

  @override
  String get privacyThirdPartyTitle => 'Drittanbieter-Dienste';

  @override
  String get privacyThirdPartyBody =>
      'Hodler integriert Drittanbieter-Krypto-Börsen ausschließlich auf Ihren Wunsch. Jede Integration erfordert eine ausdrückliche Autorisierung über API-Schlüssel. Wir haben nur Lesezugriff auf Ihre Transaktionsdaten.';

  @override
  String get privacyExternalTitle => 'Externe Links und Unterstützung';

  @override
  String get privacyExternalBody =>
      'Hodler enthält Links zu externen Websites, insbesondere zum GitHub-Repository des Projekts und zur Plattform Buy Me a Coffee. Beim Öffnen eines solchen Links verlassen Sie Hodler; es gilt die Datenschutzerklärung des jeweiligen Anbieters. Hodler überträgt dabei keine personenbezogenen Daten an diese Anbieter; Ihr Browser bzw. Gerät stellt die Verbindung direkt her. Auf Inhalte und Datenverarbeitung dieser Drittanbieter haben wir keinen Einfluss.';

  @override
  String get privacyRightsTitle => 'Ihre Rechte';

  @override
  String get privacyRightsBody =>
      'Unter der DSGVO und anwendbaren Datenschutzgesetzen haben Sie das Recht, auf Ihre persönlichen Daten zuzugreifen, sie zu korrigieren oder zu löschen, Ihre Daten zu exportieren und der Datenverarbeitung zu widersprechen. Zur Ausübung dieser Rechte kontaktieren Sie uns über unser GitHub-Repository.';

  @override
  String get privacyChangesTitle => 'Änderungen dieser Richtlinie';

  @override
  String get privacyChangesBody =>
      'Wir können diese Datenschutzerklärung von Zeit zu Zeit aktualisieren. Wir benachrichtigen Sie über Änderungen, indem wir die neue Richtlinie in der App veröffentlichen. Die fortgesetzte Nutzung von Hodler nach Änderungen gilt als Zustimmung.';

  @override
  String get privacyContactTitle => 'Kontakt';

  @override
  String get privacyContactBody =>
      'Bei Fragen zu dieser Datenschutzerklärung eröffnen Sie bitte ein Issue in unserem GitHub-Repository.';

  @override
  String get currentPasswordHint => 'Aktuelles Passwort eingeben';

  @override
  String get newPasswordHint => 'Neues Passwort eingeben';

  @override
  String get confirmNewPasswordHint => 'Neues Passwort bestätigen';

  @override
  String get pleaseEnterCurrentPassword =>
      'Bitte geben Sie Ihr aktuelles Passwort ein';

  @override
  String get pleaseEnterNewPassword => 'Bitte geben Sie ein neues Passwort ein';

  @override
  String get passwordAtLeast8Characters =>
      'Das Passwort muss mindestens 8 Zeichen lang sein';

  @override
  String get pleaseConfirmNewPassword =>
      'Bitte bestätigen Sie Ihr neues Passwort';

  @override
  String get passwordsDoNotMatch => 'Passwörter stimmen nicht überein';

  @override
  String get enterDisplayName => 'Geben Sie Ihren Anzeigenamen ein';

  @override
  String get pleaseEnterDisplayName => 'Bitte geben Sie einen Anzeigenamen ein';

  @override
  String get avatarUploadComingSoon => 'Avatar-Upload kommt bald';

  @override
  String get yearlyPerformance => 'Jährliche Performance';

  @override
  String get netGainsLossesPerYear => 'Nettogewinne/-verluste pro Jahr';

  @override
  String get portfolioTitle => 'Portfolio';

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String get live => 'Echtzeit';

  @override
  String get totalBitcoin => 'Gesamt-Bitcoin';

  @override
  String get totalPL => 'Gesamt G/V';

  @override
  String get btcPrice => 'BTC-Preis';

  @override
  String get avgCost => 'Durchschn. Kosten';

  @override
  String get netInvested => 'Netto investiert';

  @override
  String get taxFreeAmount => 'Steuerfreier Betrag';

  @override
  String get totalBitcoinTooltip =>
      'Die durch Käufe erworbene BTC-Menge abzüglich verkaufter BTC. Wallet-Transaktionen zählen nur, wenn die Wallet als Investition markiert ist.';

  @override
  String get totalPlTooltip =>
      'Aktueller Portfoliowert abzüglich des netto investierten Betrags. Der Prozentsatz ist die Rendite bezogen auf das netto Investierte.';

  @override
  String get btcPriceTooltip =>
      'Der aktuelle Marktpreis für 1 BTC in deiner Anzeigewährung.';

  @override
  String get avgCostTooltip =>
      'Deine gewichteten Durchschnittskosten: Netto investiert geteilt durch den BTC, den du noch hältst. Das ist dein Break-even-Preis.';

  @override
  String get netInvestedTooltip =>
      'Für Käufe ausgegebenes Fiat abzüglich des durch Verkäufe erhaltenen Fiats.';

  @override
  String get taxFreeAmountTooltip =>
      'Der Fiat-Betrag, den du heute steuerfrei auszahlen könntest, indem du BTC verkaufst, die du länger als deine Steuerfreigrenze gehalten hast.';

  @override
  String get netBtcTooltip =>
      'Netto erworbene BTC durch Käufe und Verkäufe. Wallet-Transfers zählen nur, wenn die Wallet als Investition markiert ist.';

  @override
  String get netFiatTooltip =>
      'Netto investiertes Fiat: Käufe abzüglich Verkäufe.';

  @override
  String get portfolioValueTooltip =>
      'Der Marktwert deiner BTC zum aktuellen Preis.';

  @override
  String get gain => 'Gewinn';

  @override
  String get loss => 'Verlust';

  @override
  String get viewLedger => 'Ledger anzeigen';

  @override
  String get browseLedgerDescription =>
      'Durchsuche das vollständige Ledger mit Käufen, Verkäufen und Transfers aus allen Quellen.';

  @override
  String yearPerformanceTitle(int year) {
    return 'Performance Jahr $year';
  }

  @override
  String get netGain => 'Nettogewinn';

  @override
  String get netLoss => 'Nettoverlust';

  @override
  String get fiscalYear => 'Geschäftsjahr';

  @override
  String get portfolioValueMonthly => 'Portfoliowert · monatlich';

  @override
  String get chartMonthlySubtitle => '12-Monats-Schlusskurs-Äquivalent in ';

  @override
  String transactionsInYear(Object year) {
    return 'Transaktionen in $year';
  }

  @override
  String get transactionsInYearSubtitle =>
      'Alle Käufe, Verkäufe und Überweisungen, die in diesem Geschäftsjahr gebucht wurden.';

  @override
  String get fiatPriceLabel => 'Fiat-Preis:';

  @override
  String get synced => 'Synchronisiert';

  @override
  String get syncing => 'Wird synchronisiert';

  @override
  String get syncFailed => 'Synchronisierung fehlgeschlagen';

  @override
  String get invalidWalletAddress => 'Ungültige Wallet-Adresse';

  @override
  String get retrySync => 'Synchronisierung wiederholen';

  @override
  String get syncFailedGeneric =>
      'Die Wallet konnte nicht synchronisiert werden. Prüfe die Verbindung zum Esplora-/Mempool-Server und versuche es erneut.';

  @override
  String get syncFailedProvider =>
      'Hodler konnte diese Wallet nicht synchronisieren. Prüfe, ob die Adresse gültig und der Esplora-/Mempool-Server erreichbar ist, und versuche es erneut.';

  @override
  String get syncFailedInvalidAddress =>
      'Das ist keine gültige Bitcoin-Adresse. Entferne diese Wallet und verbinde sie mit der richtigen Adresse.';

  @override
  String get syncFailedHistoryMismatch =>
      'Die importierten Transaktionen passen nicht zum Wallet-Guthaben. Versuche erneut zu synchronisieren.';

  @override
  String get retryRequestFailed =>
      'Die Synchronisierung konnte nicht erneut gestartet werden. Versuche es gleich noch einmal.';

  @override
  String get watchOnly => 'Nur beobachten';

  @override
  String get publicAddress => 'Öffentliche Adresse';

  @override
  String get publicAddresses => 'Öffentliche Adressen';

  @override
  String addressesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Adressen',
      one: '1 Adresse',
    );
    return '$_temp0';
  }

  @override
  String get showAllAddresses => 'Alle Adressen anzeigen';

  @override
  String get primaryAddress => 'Primär';

  @override
  String get noAddresses => 'Keine Adresse hinterlegt';

  @override
  String get showQrCode => 'QR-Code anzeigen';

  @override
  String get network_label => 'Netzwerk';

  @override
  String get derivation => 'Ableitung';

  @override
  String get recentActivity => 'Neueste Aktivitäten';

  @override
  String get ledger => 'Hauptbuch';

  @override
  String get transactionLedgerDescription =>
      'Eine konsolidierte Aufzeichnung aller Käufe, Verkäufe und On-Chain-Bewegungen über Ihre verbundenen Quellen.';

  @override
  String get netBtc => 'Netto BTC';

  @override
  String get netFiat => 'Netto Fiat';

  @override
  String get searchTransactionsHint => 'ID, Quelle, Hash suchen...';

  @override
  String get transactionColumn => 'Transaktion';

  @override
  String get valueColumn => 'Wert';

  @override
  String showingTransactionsCount(int count, int total) {
    return '$count von $total Transaktionen';
  }

  @override
  String get statusOK => 'OK';

  @override
  String get totalProceeds => 'Gesamterlös';

  @override
  String get totalCost => 'Gesamtkosten';

  @override
  String get netMoved => 'Netto bewegt';

  @override
  String get unitPrice => 'Stückpreis';

  @override
  String get onChain => 'On-Chain';

  @override
  String get txHash => 'Tx-Hash';

  @override
  String get copiedToClipboard => 'In die Zwischenablage kopiert';

  @override
  String get viewOnExplorer => 'Im Explorer anzeigen';

  @override
  String get verifiedAgainstSourceLedger => 'Gegen Quellbuch verifiziert';

  @override
  String get closeAction => 'Schließen';

  @override
  String get newest => 'Neueste';

  @override
  String get oldest => 'Älteste';

  @override
  String get highAmount => 'Höchste';

  @override
  String get lowAmount => 'Niedrigste';

  @override
  String get amountSection => 'Betrag';

  @override
  String get openIssueOnGithub => 'Issue auf GitHub eröffnen';

  @override
  String get communityAndSupport => 'Community und Unterstützung';

  @override
  String get githubStarTitle =>
      'Hodler auf GitHub mit einem Stern unterstützen';

  @override
  String get githubStarSubtitle =>
      'Hodler ist kostenlos und Open Source. Ein Stern hilft anderen, das Projekt zu entdecken, und motiviert die Weiterentwicklung.';

  @override
  String get githubStarButton => 'Auf GitHub einen Stern geben';

  @override
  String get donateTitle => 'Hodler unterstützen';

  @override
  String get donateSubtitle =>
      'Wenn Hodler Ihnen beim Verfolgen Ihres Portfolios hilft, können Sie sich auf die Art bedanken, die Ihnen passt.';

  @override
  String get donationLegalNote =>
      'Freiwillige Unterstützung. Es handelt sich nicht um eine steuerlich absetzbare Spende, und es entsteht kein Anspruch auf Waren oder Dienstleistungen. Hodler bleibt auch ohne Unterstützung kostenlos und voll funktionsfähig. Die Kaffee-, Ko-fi-, Patreon- und Liberapay-Schaltflächen öffnen buymeacoffee.com (Buy Me a Coffee, USA), ko-fi.com (Ko-fi), patreon.com (Patreon) oder liberapay.com (Liberapay) im Browser; dort gelten die Datenschutzerklärung und die Nutzungsbedingungen des jeweiligen Anbieters. Die Bitcoin-Schaltfläche zeigt die On-Chain-Adresse dieser Instanz in einem Dialog an; Hodler verarbeitet keine Zahlung.';

  @override
  String get externalLinkOpenFailed =>
      'Der Link konnte nicht geöffnet werden. Bitte versuchen Sie es erneut.';

  @override
  String get genericErrorMessage =>
      'Etwas ist schiefgelaufen. Bitte versuchen Sie es erneut.';

  @override
  String get serverUrlHint =>
      'Selbst gehostete Server können in Ihrem lokalen Netzwerk http:// verwenden. Öffentliche Adressen sollten https:// nutzen.';

  @override
  String get close => 'Schließen';

  @override
  String get showPassword => 'Passwort anzeigen';

  @override
  String get hidePassword => 'Passwort verbergen';

  @override
  String get syncTransactions => 'Transaktionen synchronisieren';

  @override
  String get selectDate => 'Datum auswählen';

  @override
  String get pasteAddress => 'Adresse einfügen';

  @override
  String get avatarColorOption => 'Avatar-Farbe';

  @override
  String get avatarIconOption => 'Avatar-Symbol';

  @override
  String get useWalletLogo => 'Wallet-Logo verwenden';

  @override
  String get discardChangesTitle => 'Änderungen verwerfen?';

  @override
  String get discard => 'Verwerfen';

  @override
  String get selectWalletHint =>
      'Wählen Sie, wie Sie Ihre Bitcoin-Wallet verbinden möchten.';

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
  String get walletMethodBitbox => 'Descriptor aus der BitBox-App';

  @override
  String get walletMethodColdcard => 'Descriptor direkt vom Gerät';

  @override
  String get walletMethodCoordinator => 'xpub über einen Coordinator';

  @override
  String get walletMethodKeystone => 'xpub per QR-Code oder microSD';

  @override
  String get walletMethodLiana => 'Miniscript-Descriptor als Datei';

  @override
  String get walletMethodManual => 'Empfangsadresse einfügen';

  @override
  String get walletTypeManual => 'Manuelle Eingabe';

  @override
  String get enterAddressManually => 'Wallet-Adresse manuell eingeben';

  @override
  String get walletManualHint =>
      'Kopieren Sie die Empfangsadresse aus der Wallet-App und fügen Sie sie unten ein.';

  @override
  String get bitboxDefaultWalletName => 'BitBox Wallet';

  @override
  String get walletDescriptorLabel => 'Descriptor (wpkh) oder xpub';

  @override
  String get walletDescriptorHint =>
      'Fügen Sie den Descriptor oder xpub dieser Wallet ein';

  @override
  String get walletDescriptorHelper =>
      'Verwenden Sie den Native-SegWit-Descriptor (beginnt mit wpkh) oder den erweiterten öffentlichen Schlüssel. Nur Lesen: Hodler liest Guthaben, kann aber keine Mittel ausgeben.';

  @override
  String get walletInstructionsTitle => 'Wo Sie ihn finden';

  @override
  String get bitboxInstructions =>
      'Wählen Sie in der BitBox-App Ihr Bitcoin-Konto, öffnen Sie Account info → View account details und kopieren Sie den Descriptor (wpkh) oder den Extended public key. Dieser Watch-only-Schlüssel ermöglicht Hodler, Guthaben und Adressen ohne das Gerät zu lesen; er kann keine Mittel ausgeben.';

  @override
  String get coldcardInstructions =>
      'Öffnen Sie auf dem Gerät Advanced/Tools → Export Wallet → Descriptor, wählen Sie Ihr Konto und Segwit P2WPKH und exportieren Sie auf SD-Karte, virtuelles Laufwerk oder per QR-Code. Fügen Sie die vollständige wpkh()-Zeichenfolge inklusive Prüfsumme ein.';

  @override
  String get ledgerInstructions =>
      'Ledger gibt nur den xpub des Kontos aus. Verbinden Sie das Gerät mit einem Coordinator wie Sparrow, Specter oder Entropy Lab, exportieren Sie den xpub unter m/84\'/0\'/0\' und bestätigen Sie ihn auf dem Gerät. Fügen Sie den Descriptor des Coordinators oder den xpub selbst ein.';

  @override
  String get trezorInstructions =>
      'Verbinden Sie den Trezor mit einem Coordinator wie Sparrow oder Specter, um den xpub unter m/84\'/0\'/0\' zu exportieren, oder führen Sie trezorctl btc get-descriptor -t wpkh -n 0 aus. Fügen Sie den Descriptor oder xpub ein und bestätigen Sie den Export am Gerät.';

  @override
  String get keystoneInstructions =>
      'Öffnen Sie auf dem Keystone Receive BTC → […] → Export xPub, um den xpub als QR-Code anzuzeigen, oder exportieren Sie ihn auf microSD. Fügen Sie den xpub oder den wpkh()-Descriptor ein, den ein Coordinator wie Sparrow, Specter oder Nunchuk daraus baut.';

  @override
  String get lianaInstructions =>
      'Öffnen Sie in Liana Settings → Wallet → Export descriptor und speichern Sie die Descriptor-Datei. Fügen Sie ihren Inhalt ein. Liana-Wallets mit Wiederherstellungspfad exportieren Miniscript; importieren Sie den wpkh()-Descriptor einer Single-Key-Wallet.';

  @override
  String get changeWallet => 'Wallet wechseln';

  @override
  String get netOfBuysAndTransfers => 'Netto aus Käufen & Transfers';

  @override
  String get aes256Encrypted => 'AES-256-verschlüsselt';

  @override
  String get backToLogin => 'Zurück zur Anmeldung';

  @override
  String get twoFactorRequiredTitle => 'Zwei-Faktor-Authentifizierung';

  @override
  String get twoFactorRequiredDescription =>
      'Geben Sie den 6-stelligen Code aus Ihrer Authenticator-App ein, um die Anmeldung abzuschließen.';

  @override
  String get twoFactorEnterCode => 'Authentifizierungscode';

  @override
  String get twoFactorRecoveryCode => 'Wiederherstellungscode';

  @override
  String get twoFactorVerify => 'Bestätigen';

  @override
  String get twoFactorUseRecoveryCode => 'Wiederherstellungscode verwenden';

  @override
  String get twoFactorUseTotpCode => 'Code aus der Authenticator-App verwenden';

  @override
  String get twoFactorInvalidCode =>
      'Dieser Code ist ungültig. Bitte versuchen Sie es erneut.';

  @override
  String get twoFactorChallengeExpired =>
      'Die Verifizierungssitzung ist abgelaufen. Bitte melden Sie sich erneut an.';

  @override
  String get twoFactorTooManyAttempts =>
      'Zu viele Versuche. Bitte warten Sie einen Moment und versuchen Sie es erneut.';

  @override
  String get twoFactorDisabled =>
      'Zwei-Faktor-Authentifizierung ist deaktiviert';

  @override
  String get twoFactorNotEnabledDescription =>
      'Schützen Sie Ihr Konto mit einer Authenticator-App. Sie erhalten außerdem einmalig verwendbare Wiederherstellungscodes.';

  @override
  String get twoFactorSetUp => 'Authenticator-App einrichten';

  @override
  String get twoFactorSetupTitle => 'Authenticator-App einrichten';

  @override
  String get twoFactorSetupDescription =>
      'Scannen Sie den QR-Code mit Ihrer Authenticator-App und geben Sie dann den angezeigten 6-stelligen Code ein.';

  @override
  String get twoFactorScanQr =>
      'Scannen Sie diesen QR-Code mit Ihrer Authenticator-App.';

  @override
  String get twoFactorManualKey =>
      'Kein Scan möglich? Geben Sie diesen Schlüssel manuell ein:';

  @override
  String get twoFactorCopyKey => 'Schlüssel kopieren';

  @override
  String get twoFactorConfirmCode => '6-stelliger Code';

  @override
  String get twoFactorEnable => 'Zwei-Faktor-Authentifizierung aktivieren';

  @override
  String get twoFactorRecoveryCodesTitle => 'Wiederherstellungscodes speichern';

  @override
  String get twoFactorRegenerateRecoveryCodes =>
      'Wiederherstellungscodes neu generieren';

  @override
  String get twoFactorRecoveryCodesWarning =>
      'Jeder dieser Codes kann einmal zur Anmeldung verwendet werden, falls Sie keinen Zugriff mehr auf Ihre Authenticator-App haben.';

  @override
  String get twoFactorCopyAll => 'Alle Codes kopieren';

  @override
  String get twoFactorRecoveryCodesShownOnce =>
      'Diese Codes werden nur einmal angezeigt. Bewahren Sie sie an einem sicheren Ort auf.';

  @override
  String get twoFactorDone => 'Fertig';

  @override
  String get twoFactorEnabled => 'Zwei-Faktor-Authentifizierung ist aktiviert';

  @override
  String get twoFactorEnabledDescription =>
      'Bei der Anmeldung werden Sie nach einem Code aus Ihrer Authenticator-App gefragt.';

  @override
  String get twoFactorRecoveryCodesRemaining =>
      'Verbleibende Wiederherstellungscodes';

  @override
  String get twoFactorDisableTitle =>
      'Zwei-Faktor-Authentifizierung deaktivieren';

  @override
  String get twoFactorDisableConfirm => 'Deaktivieren';

  @override
  String get twoFactorDisableDialogDescription =>
      'Danach melden Sie sich nur noch mit Ihrem Passwort an. Bestätigen Sie Ihr Passwort und den aktuellen 6-stelligen Code aus Ihrer Authenticator-App.';

  @override
  String get twoFactorPasswordToDisable => 'Passwort';

  @override
  String get twoFactorCodeToDisable => 'Authentifizierungscode';

  @override
  String get twoFactorRegenerateDialogDescription =>
      'Geben Sie einen aktuellen Authenticator- oder Wiederherstellungscode ein, um Ihre Wiederherstellungscodes zu ersetzen.';

  @override
  String get twoFactorCurrentCode => 'Aktueller Code';

  @override
  String get twoFactorSetupFailed =>
      'Die Zwei-Faktor-Einrichtung konnte nicht gestartet werden. Bitte versuchen Sie es erneut.';

  @override
  String get twoFactorEnableFailed =>
      'Die Zwei-Faktor-Authentifizierung konnte nicht aktiviert werden. Bitte versuchen Sie es erneut.';

  @override
  String get twoFactorDisableFailed =>
      'Die Zwei-Faktor-Authentifizierung konnte nicht deaktiviert werden. Bitte versuchen Sie es erneut.';

  @override
  String get twoFactorRecoveryCodesFailed =>
      'Die Wiederherstellungscodes konnten nicht aktualisiert werden. Bitte versuchen Sie es erneut.';

  @override
  String get twoFactorInvalidPassword => 'Dieses Passwort ist nicht korrekt.';

  @override
  String get authInvalidCredentials =>
      'Ungültige E-Mail oder ungültiges Passwort.';

  @override
  String get authLoginFailed =>
      'Anmeldung fehlgeschlagen. Bitte prüfen Sie Ihre Zugangsdaten und versuchen Sie es erneut.';

  @override
  String get authRegistrationFailed =>
      'Registrierung fehlgeschlagen. Bitte versuchen Sie es erneut.';

  @override
  String get authTwoFactorStartFailed =>
      'Die Zwei-Faktor-Authentifizierung konnte nicht gestartet werden. Bitte versuchen Sie es erneut.';

  @override
  String get authUnexpectedError =>
      'Ein unerwarteter Fehler ist aufgetreten. Bitte versuchen Sie es erneut.';

  @override
  String get authRequestTimeout =>
      'Zeitüberschreitung der Anfrage. Bitte prüfen Sie Ihre Internetverbindung und versuchen Sie es erneut.';

  @override
  String get authServerUnreachable =>
      'Der Server ist nicht erreichbar. Prüfen Sie Ihre Internetverbindung oder die Serveradresse und versuchen Sie es erneut.';

  @override
  String get authServerUnavailable =>
      'Der Server ist vorübergehend nicht verfügbar. Bitte versuchen Sie es später erneut.';

  @override
  String get authResourceNotFound =>
      'Ressource nicht gefunden. Bitte versuchen Sie es später erneut.';

  @override
  String get authRequestCancelled =>
      'Die Anfrage wurde abgebrochen. Bitte versuchen Sie es erneut.';

  @override
  String get authTooManyAttempts =>
      'Zu viele Versuche. Bitte warten Sie einen Moment und versuchen Sie es erneut.';

  @override
  String get authUserCreated => 'Benutzer erfolgreich registriert!';

  @override
  String get hideValues => 'Werte ausblenden';

  @override
  String get showValues => 'Werte einblenden';

  @override
  String get valuesHidden => 'Werte ausgeblendet';

  @override
  String get landingNavProduct => 'Produkt';

  @override
  String get landingNavPrivacy => 'Privatsphäre';

  @override
  String get landingNavIntegrations => 'Integrationen';

  @override
  String get landingNavFaq => 'FAQ';

  @override
  String get landingOpenApp => 'Hodler öffnen';

  @override
  String get landingOpenAppShort => 'App öffnen';

  @override
  String get landingViewGithub => 'Auf GitHub ansehen';

  @override
  String get landingHeroTitleLead => 'Dein Bitcoin.';

  @override
  String get landingHeroTitleAccent => 'Im Überblick.';

  @override
  String get landingHeroBody =>
      'Behalte deine Wallets und Börsen in einem privaten Portfolio. Sieh, was du besitzt, was es gekostet hat und was du steuerfrei verkaufen könntest — ohne deine Zahlen einem Anbieter zu überlassen.';

  @override
  String get landingTrustSelfHosted => 'Selbst hostbar';

  @override
  String get landingTrustWatchOnly => 'Nur lesend';

  @override
  String get landingTrustOpenSource => 'Open Source';

  @override
  String get landingIllustrative =>
      'Beispieldaten — die echten Zahlen liefert dein Server.';

  @override
  String get landingWallets => 'Wallets';

  @override
  String get landingIntegrationsTitle =>
      'Deine Wallets und Börsen. Deine Verbindungen.';

  @override
  String get landingIntegrationsBody =>
      'Verbinde Wallets nur lesend, füge jede Bitcoin-Adresse hinzu oder verknüpfe ein Börsenkonto mit schreibgeschützten API-Schlüsseln. Hodler fragt nie nach Seed-Phrase, privatem Schlüssel oder Signatur.';

  @override
  String get landingIntegrationsPrev => 'Vorherige Integrationen';

  @override
  String get landingIntegrationsNext => 'Nächste Integrationen';

  @override
  String get landingAnyAddress => 'Jede Bitcoin-Adresse';

  @override
  String get landingHowConnectionsWork => 'So funktionieren Verbindungen';

  @override
  String get landingFeaturesTitle => 'Mehr Klarheit. Bei jedem Schritt.';

  @override
  String get landingFeature1Title => 'Jeder Sat. Ein klares Bild.';

  @override
  String get landingFeature1Body =>
      'Guthaben, Durchschnittskosten, Gewinn und Verlust, Nettoinvestition und Jahresperformance – alles in einer Karte, die dem Live-Kurs folgt.';

  @override
  String get landingFeature1Point1 =>
      'Portfoliowert und G/V, mit dem Prozentsatz neben dem Betrag';

  @override
  String get landingFeature1Point2 =>
      'Durchschnittskosten und Nettoinvestition für das gesamte Portfolio';

  @override
  String get landingFeature1Point3 =>
      'Jahresgewinn und -verlust, Jahr für Jahr';

  @override
  String get landingFeature2Title => 'Das ganze Ledger. Aus jeder Quelle.';

  @override
  String get landingFeature2Body =>
      'Manuelle Einträge, Börsengeschäfte und On-Chain-Aktivität in einem filterbaren Ledger. Öffne eine Zeile für Details, eine Notiz oder den Block-Explorer.';

  @override
  String get landingFeature2Point1 => 'Nach Jahr, Typ oder Börse filtern';

  @override
  String get landingFeature2Point2 =>
      'On-Chain-Zeilen bleiben schreibgeschützt, solange die Wallet verbunden ist';

  @override
  String get landingFeature2Point3 =>
      'Wallet-Notizen bearbeiten, ohne aus einer Chain-Zeile einen manuellen Trade zu machen';

  @override
  String get landingFeature3Title =>
      'Wisse, was du steuerfrei verkaufen könntest.';

  @override
  String get landingFeature3Body =>
      'Lege die Haltefrist deines Landes fest. Hodler wendet sie auf dein Ledger an und zeigt den Fiat-Betrag, den du heute steuerfrei auszahlen könntest.';

  @override
  String get landingFeature3Point1 =>
      'Ein Jahr, fünf Jahre, keine Mindestfrist oder immer steuerpflichtig';

  @override
  String get landingFeature3Point2 =>
      'Der steuerfreie Betrag folgt dem Live-BTC-Preis';

  @override
  String get landingFeature3Point3 =>
      'Ein Tipp verbirgt jede Portfolio-Zahl in der ganzen App';

  @override
  String get landingEverywhereTitleLead => 'Ein Portfolio.';

  @override
  String get landingEverywhereTitleAccent => 'Jeder Bildschirm.';

  @override
  String get landingEverywhereBody =>
      'Am Schreibtisch oder unterwegs. Jeder Bildschirm liest denselben Server, also weichen Ledger, Chart und Steuerbetrag nie voneinander ab.';

  @override
  String get landingEverywhereWeb => 'Web-App (PWA)';

  @override
  String get landingEverywhereAndroid => 'Android (APK)';

  @override
  String get landingEverywhereAlt =>
      'Dasselbe Portfolio auf Desktop, Tablet und Smartphone.';

  @override
  String get landingTaxFreeAmount => 'Steuerfreier Betrag';

  @override
  String get landingHoldingPeriod => 'Haltefrist';

  @override
  String get landingHoldingNone => 'Keine Mindestfrist';

  @override
  String get landingHoldingOneYear => '1 Jahr';

  @override
  String get landingHoldingFiveYears => '5 Jahre';

  @override
  String get landingOfPortfolio => 'des Portfolios';

  @override
  String get landingPrivacyToggle => 'Privatsphäre umschalten';

  @override
  String get landingPrivacyDemo =>
      'Probiere es — der Privatsphäre-Modus ist in der App einen Tipp entfernt.';

  @override
  String get landingPrivacyTitle =>
      'Dein Server. Deine Schlüssel. Deine Zahlen.';

  @override
  String get landingPrivacyBody =>
      'Hodler hat kein Konto bei uns, keine Werbung und keine Paywall. Die App fragt nach der Adresse einer Hodler-API und spricht dann nur mit diesem Server. Betreibe deine eigene Instanz oder nutze eine, der du vertraust.';

  @override
  String get landingPrivacyPoint1Title => 'Nur lesend by Design';

  @override
  String get landingPrivacyPoint1Body =>
      'Nur öffentliche Descriptors, xpubs und Adressen. Kein Signieren, keine Seed-Phrasen.';

  @override
  String get landingPrivacyPoint2Title => 'Selbst gehostet, wenn du willst';

  @override
  String get landingPrivacyPoint2Body =>
      'Der Web-Build erscheint als Docker-Image. Die Android-App akzeptiert jede Server-URL.';

  @override
  String get landingPrivacyPoint3Title => 'Privat by default';

  @override
  String get landingPrivacyPoint3Body =>
      'Der Privatsphäre-Modus verbirgt deine Portfolio-Zahlen, Diagramme und Gewinn-/Verlust-Chips in der ganzen App.';

  @override
  String get landingReadSource => 'Quellcode lesen';

  @override
  String get landingLanguagesTitle =>
      'Zwölf Währungen. Fünf Sprachen. Ein Bitcoin.';

  @override
  String get landingLanguagesBody =>
      'Lies jede Zahl in der Fiat-Währung, in der du denkst. Die Oberfläche gibt es auf Englisch, Deutsch, Spanisch, Persisch und Arabisch — mit vollständigem Rechts-nach-links-Layout.';

  @override
  String get landingCurrencies => 'Währungen';

  @override
  String get landingLanguages => 'Sprachen';

  @override
  String get landingLanguageNote =>
      'Die ganze App folgt der Sprache, die du hier wählst.';

  @override
  String get landingFaqTitle => 'Ein paar Dinge, die gut zu wissen sind.';

  @override
  String get landingFaqConnectionsQ => 'Wie funktionieren Verbindungen?';

  @override
  String get landingFaqConnectionsA =>
      'Wähle eine Wallet oder Börse und füge ein, was sie dir gibt: den Descriptor oder erweiterten öffentlichen Schlüssel einer Wallet, eine einzelne Bitcoin-Adresse oder schreibgeschützte API-Schlüssel für eine unterstützte Börse. Hodler reicht sie an deinen Server weiter, der Kontostände und Verlauf aus der Chain oder von der Börse liest.\n\nNichts, womit sich ein Coin ausgeben lässt, läuft über Hodler: keine Seed-Phrase, kein privater Schlüssel, keine Signatur. Entferne eine Verbindung jederzeit, und widerrufe den Börsenschlüssel dort, um sie an der Quelle zu kappen.';

  @override
  String get landingFaq1Q => 'Muss ich meinen eigenen Server betreiben?';

  @override
  String get landingFaq1A =>
      'Hodler braucht eine Hodler-API. Du richtest die App auf eine Instanz, die du betreibst oder der du vertraust; es gibt kein Konto bei uns, und nichts geht woandershin.';

  @override
  String get landingFaq2Q => 'Sieht Hodler jemals meine Schlüssel?';

  @override
  String get landingFaq2A =>
      'Nein. Wallet-Verbindungen sind nur lesend: ein Descriptor, ein erweiterter öffentlicher Schlüssel oder eine einzelne Adresse. Hodler fragt nie nach Seed-Phrase, privatem Schlüssel oder Signatur.';

  @override
  String get landingFaq3Q => 'Was kostet es?';

  @override
  String get landingFaq3A =>
      'Nichts. Hodler ist kostenlos und Open Source. Wenn du selbst hostest, zahlst du nur für die Maschine.';

  @override
  String get landingFaq4Q => 'Sind die Steuerzahlen eine Steuerberatung?';

  @override
  String get landingFaq4A =>
      'Nein. Hodler verfolgt Haltefristen und zeigt den Fiat-Betrag, den du nach der von dir gewählten Frist steuerfrei verkaufen könntest. Prüfe deine lokalen Regeln mit einer qualifizierten Beratung.';

  @override
  String get landingFaq5Q => 'Welche Coins werden unterstützt?';

  @override
  String get landingFaq5A =>
      'Bitcoin. Nur Bitcoin. Keine Altcoins, keine Token, kein „Krypto“-Dashboard.';

  @override
  String get landingGithubTitle => 'Open Source. Von Anfang bis Ende.';

  @override
  String get landingGithubBody =>
      'Lies jede Zeile, bevor du ihr eine Zahl anvertraust. Hodler wird offen entwickelt; Issues und Pull Requests sind willkommen.';

  @override
  String get landingStarGithub => 'Auf GitHub mit Stern';

  @override
  String get landingReportIssue => 'Issue melden';

  @override
  String get landingSupportTitle => 'Unterstütze das Projekt';

  @override
  String get landingSupportBody =>
      'Hodler ist kostenlos und Open Source, ohne Werbung, Konto oder Paywall. Wenn es dir Zeit spart, hält eine einmalige Spende die Arbeit am Laufen. In der App ist nichts dahinter verschlossen.';

  @override
  String get supportCoffeeButton => 'Kaffee spendieren';

  @override
  String get landingSupportKofi => 'Ko-fi';

  @override
  String get supportBitcoinButton => 'Spenden';

  @override
  String get supportBitcoinTooltip => 'Bitcoin spenden';

  @override
  String get donateBitcoinIntro =>
      'Scannen Sie den QR-Code oder öffnen Sie Ihre Bitcoin-Wallet. Optional können Sie unten einen Betrag vorbefüllen.';

  @override
  String get donateBitcoinSendWith => 'Mit Bitcoin senden';

  @override
  String get donateBitcoinOnly => 'NUR BITCOIN · ON-CHAIN';

  @override
  String get donateBitcoinOpenInWallet => 'In Wallet öffnen';

  @override
  String get donateBitcoinCopyAddress => 'Adresse kopieren';

  @override
  String get donateBitcoinPrefillAmount => 'Betrag vorbefüllen (optional)';

  @override
  String get donateBitcoinBtcAmount => 'BTC-Betrag';

  @override
  String get donateBitcoinQrLabel => 'QR-Code der Bitcoin-Spendenadresse';

  @override
  String donateBitcoinPresetBtc(String btc) {
    return '≈ $btc BTC';
  }

  @override
  String get supportKofiButton => 'Unterstütze mich auf Ko-fi';

  @override
  String get supportPatreonButton => 'Unterstütze mich auf Patreon';

  @override
  String get supportLiberapayButton => 'Unterstütze mich auf Liberapay';

  @override
  String get supportWaysButton => 'Wege zur Unterstützung';

  @override
  String get landingFinalTitle => 'Bitcoin klarer sehen.';

  @override
  String get landingFinalBody =>
      'Öffne Hodler, richte es auf deinen Server und hol dir deine Zahlen zurück.';

  @override
  String get landingFinalCta => 'Hodler öffnen';

  @override
  String get landingGetCta => 'Hodler holen';

  @override
  String get landingGetTitle => 'Betreib es, wie du willst.';

  @override
  String get landingGetBody =>
      'Installiere die Android-App auf deinem Smartphone, starte einen Server mit einem Klick oder installiere Hodler aus dem App Store deines Homeservers. Jeder Weg nutzt denselben Open-Source-Code.';

  @override
  String get landingGetMobileTitle => 'Hol dir die mobile App';

  @override
  String get landingGetMobileBody =>
      'Die Android-App für Smartphones und Tablets. Lade die APK von GitHub oder lass Obtainium sie installieren und aus denselben Releases aktuell halten.';

  @override
  String get landingGetDeployTitle => 'Mit einem Klick bereitstellen';

  @override
  String get landingGetDeployBody =>
      'Eine Hosting-Plattform startet deinen eigenen Hodler-Server, Datenbank und Schlüssel sind bereits eingerichtet. Die Instanz gehört dir; die Plattform betreibt nur die Maschine.';

  @override
  String get landingGetStoresTitle => 'Verfügbar auf';

  @override
  String get landingGetStoresBody =>
      'Du betreibst schon einen Homeserver? Installiere Hodler aus seinem Community-App-Store und behalte deine Zahlen auf deiner eigenen Hardware.';

  @override
  String get landingDesktopTitle => 'Die Desktop-App holen';

  @override
  String get landingDesktopBody =>
      'Installationsdateien für Windows, macOS und Linux. Die All-in-One-Ausgabe enthält ihren eigenen lokalen Server und ihre Datenbank; der Client verbindet sich mit einem Server, den du bereits betreibst.';

  @override
  String landingDesktopLatestVersion(String version) {
    return 'Neueste Version $version';
  }

  @override
  String get landingDesktopLatestRelease => 'Neueste Version auf GitHub';

  @override
  String get landingDesktopWindows => 'Windows';

  @override
  String get landingDesktopMacos => 'macOS';

  @override
  String get landingDesktopLinux => 'Linux';

  @override
  String get landingDesktopAllInOneTitle => 'All-in-One';

  @override
  String get landingDesktopRecommended => 'Empfohlen';

  @override
  String get landingDesktopAllInOneBody =>
      'Hodler Desktop mit eigenem lokalen Server und PostgreSQL-Datenbank. Dein Portfolio bleibt auf diesem Computer.';

  @override
  String get landingDesktopClientTitle => 'Desktop-Client';

  @override
  String get landingDesktopClientBody =>
      'Nur die Desktop-App. Verbinde sie mit einem Hodler-Server, den du bereits betreibst.';

  @override
  String get landingDesktopArchX64 => 'x64';

  @override
  String get landingDesktopArchArm64 => 'ARM64';

  @override
  String landingDesktopDownload(String format) {
    return '$format herunterladen';
  }

  @override
  String get landingDesktopChecksums => 'SHA256-Prüfsummen';

  @override
  String get landingDesktopAllReleases => 'Alle Versionen';

  @override
  String get landingBadgeGetItOn => 'Erhältlich bei';

  @override
  String get landingBadgeDeployOn => 'Bereitstellen auf';

  @override
  String get landingBadgeAvailableOn => 'Verfügbar auf';

  @override
  String get landingBadgeComingSoon => 'Demnächst';

  @override
  String get landingBadgeVoteFor => 'Abstimmen für';

  @override
  String get landingSiteFinalBody =>
      'Installiere die App, starte deinen eigenen Server und hol dir deine Zahlen zurück.';

  @override
  String get landingFooterSource => 'Quellcode';

  @override
  String get landingFooterBitcoinOnly => 'Nur Bitcoin.';

  @override
  String get landingFooterImpressum => 'Impressum';

  @override
  String get landingFooterTerms => 'Haftungsausschluss';

  @override
  String get impressumTitle => 'Impressum';

  @override
  String get impressumIntro => 'Betreiberangaben für diese Hodler-Instanz.';

  @override
  String get impressumOperatorLabel => 'Betreiber';

  @override
  String get impressumAddressLabel => 'Anschrift';

  @override
  String get impressumContactLabel => 'Kontakt';

  @override
  String get insights => 'Einblicke';

  @override
  String get insightsHeadline => 'Verstehen, was Bitcoin bewegt';

  @override
  String get insightsIntro =>
      'Klartext zum Wert auf deinem Dashboard: wo der Kurs steht, wie der Markt gestimmt ist, was ein Sat ist, warum das Angebot alle vier Jahre schrumpft – und was das für deine Bestände bedeutet.';

  @override
  String get insightsPromoTitle => 'Lernen & Einblicke';

  @override
  String get insightsPromoBody =>
      'Verstehe Bitcoin mit klaren Leitfäden, Marktkontext und Antworten auf deine Fragen.';

  @override
  String get insightsPromoAction => 'Einblicke öffnen';

  @override
  String get seeAll => 'Alle ansehen';

  @override
  String get insightsPriceNow => 'Bitcoin-Kurs jetzt';

  @override
  String get insightsChange7d => '7 Tage';

  @override
  String get insightsChange30d => '30 Tage';

  @override
  String get insightsChange1y => '1 Jahr';

  @override
  String get insightsPriceChartLabel => 'Bitcoin-Kursdiagramm';

  @override
  String get insightsPriceHistoryUnavailable => 'Kurshistorie nicht verfügbar';

  @override
  String get insightsSentimentTitle => 'Angst & Gier';

  @override
  String get insightsSentimentIntro =>
      'Wo die Bitcoin-Anleger heute zwischen Angst und Gier stehen.';

  @override
  String get insightsSentimentNote => 'Quelle: alternative.me';

  @override
  String get insightsSentimentUnavailable =>
      'Gerade keine Messung. Zur nächsten Tagesmessung ist sie wieder da.';

  @override
  String get insightsSentimentMeasured => 'Aktualisiert';

  @override
  String get insightsSentimentContrarian =>
      'Sie beschreibt die Menge, nicht den Kurs. Kein Signal zum Handeln.';

  @override
  String get insightsSentimentExtremeFear => 'Extreme Angst';

  @override
  String get insightsSentimentFear => 'Angst';

  @override
  String get insightsSentimentNeutral => 'Neutral';

  @override
  String get insightsSentimentGreed => 'Gier';

  @override
  String get insightsSentimentExtremeGreed => 'Extreme Gier';

  @override
  String get insightsSentimentExtremeFearMeaning =>
      'Anleger haben Angst und verkaufen. Die Angst ist am größten, wenn die Kurse fallen.';

  @override
  String get insightsSentimentFearMeaning =>
      'Anleger sind vorsichtig und kaufen weniger. Das Vertrauen in den Markt ist dünn.';

  @override
  String get insightsSentimentNeutralMeaning =>
      'Anleger sind unentschieden, die Stimmung zieht in keine Richtung.';

  @override
  String get insightsSentimentGreedMeaning =>
      'Anleger sind zuversichtlich und kaufen. Die Gier ist am größten, wenn die Kurse steigen.';

  @override
  String get insightsSentimentExtremeGreedMeaning =>
      'Anleger sind euphorisch und steigen nach einem langen Anstieg massenhaft ein.';

  @override
  String get insightsNewsTitle => 'Bitcoin-Nachrichten';

  @override
  String get insightsNewsIntro =>
      'Schlagzeilen aus den Bitcoin-Feeds, denen diese Instanz folgt – hier zusammengeführt und aktualisiert.';

  @override
  String get insightsNewsEmpty =>
      'Derzeit keine Schlagzeilen. Diese Karte füllt sich, sobald ein Feed erreichbar ist.';

  @override
  String get insightsYourHoldings => 'Deine Bestände';

  @override
  String get insightsAverageCost => 'Durchschnittskosten';

  @override
  String get insightsHoldingsAtPriceTitle => 'Deine Bestände zu jedem Kurs';

  @override
  String get insightsHoldingsAtPriceIntro =>
      'Ziehe den Regler, um zu sehen, was deine Bitcoin bei einem anderen Kurs wert wären.';

  @override
  String insightsAtPrice(String price) {
    return 'BTC bei $price';
  }

  @override
  String insightsNetInvestedNote(String amount) {
    return 'Eingesetzt: $amount.';
  }

  @override
  String get insightsHypotheticalNote =>
      'Eine Annahme, keine Prognose und keine Anlageberatung. Bitcoin kann ebenso fallen wie steigen.';

  @override
  String get insightsSatsTitle => 'BTC ↔ Sats-Umrechner';

  @override
  String get insightsSatsIntro =>
      '1 BTC = 100.000.000 Sats. Sats sind die Cents von Bitcoin.';

  @override
  String get insightsSatsBitcoinLabel => 'Bitcoin';

  @override
  String get insightsSatsLabel => 'Satoshis';

  @override
  String get insightsSatsFiatLabel => 'Wert';

  @override
  String insightsSatsFiatLabelCurrency(String currency) {
    return '$currency-Wert';
  }

  @override
  String get insightsHalvingTitle => 'Der Halving-Zyklus';

  @override
  String get insightsHalvingIntro =>
      'Alle 210.000 Blöcke – etwa vier Jahre – halbiert sich die Bitcoin-Menge, die Miner erhalten. Das neue Angebot schrumpft nach einem Plan, den niemand ändern kann.';

  @override
  String get insightsHalvingReward => 'Belohnung';

  @override
  String get insightsHalvingPriceThen => 'Kurs damals';

  @override
  String get insightsHalvingPriceAfter => '12 Monate später';

  @override
  String get insightsNextHalving => 'Nächstes Halving';

  @override
  String get insightsNextHalvingValue => '≈ 2028 · Block 1.050.000';

  @override
  String get insightsConceptsTitle => 'Kurz erklärt';

  @override
  String get insightsConceptPriceTitle => 'Warum der Kurs schwankt';

  @override
  String get insightsConceptPriceBody =>
      'Bitcoin hat keine Gewinne und keine Geschäftsführung. Der Kurs entsteht aus Angebot (maximal 21 Millionen Coins), Nachfrage (ETFs, Börsen, Miner, Halter), Liquidität (Zinsen und Dollar) und Aufmerksamkeit (Nachrichten, Regulierung, Stimmung). Die meisten scharfen Bewegungen kommen von Nachfrage und Hebel, nicht vom Angebotsplan.';

  @override
  String get insightsConceptSatoshiTitle => 'Was ist ein Satoshi?';

  @override
  String get insightsConceptSatoshiBody =>
      'Die kleinste Einheit von Bitcoin: 0,00000001 BTC. Benannt nach Satoshi Nakamoto. Kurse gelten pro ganzem Coin, aber du kannst Bruchteile besitzen, senden und ansparen – die meisten Menschen besitzen nie einen ganzen Bitcoin.';

  @override
  String get insightsConceptHalvingTitle => 'Was ist das Halving?';

  @override
  String get insightsConceptHalvingBody =>
      'Alle 210.000 Blöcke wird die Belohnung für einen Block halbiert, sodass neues Bitcoin in jedem Zyklus langsamer in Umlauf kommt. Das ist Code, keine Politik: Keine Regierung und kein Unternehmen kann den Plan ändern.';

  @override
  String get insightsConceptSupplyTitle => 'Warum 21 Millionen?';

  @override
  String get insightsConceptSupplyBody =>
      'Die Obergrenze steht im Protokoll und wird von jedem Knoten durchgesetzt. Diese Knappheit kann keine Zentralbank nachahmen – aber knapp heißt nicht stabil, und kaum ein anderer Markt wird von so wenigen Verkäufern bepreist.';

  @override
  String get insightsConceptSentimentTitle =>
      'Was ist der Angst-und-Gier-Wert?';

  @override
  String get insightsConceptSentimentBody =>
      'Ein Wert von 0 bis 100 für die Stimmung der Bitcoin-Anleger. Niedrig heißt Angst und Verkaufen, hoch heißt Zuversicht und Kaufen. Er sagt, wie die Menge fühlt, nicht wohin der Kurs geht.';

  @override
  String get insightsConceptDashboardTitle => 'Wie du dein Dashboard liest';

  @override
  String get insightsConceptDashboardBody =>
      'Der Portfoliowert ist der Gegenwert deiner Bitcoin zum aktuellen Kurs. Netto investiert ist, was du bezahlt hast, inklusive Gebühren. Die Jahresentwicklung vergleicht Werte zwischen Jahren, deshalb bewegen Käufe und Verkäufe sie mit. Der steuerfreie Betrag ist der Teil, den du nach deiner Haltedauer steuerfrei verkaufen könntest.';

  @override
  String get insightsDisclaimer =>
      'Nur Bildungsinhalt. Hodler ist kein Anlageberater und sagt keine Kurse voraus.';

  @override
  String get insightsAllWalletsHint =>
      'Alles, was mit diesem Portfolio verbunden ist. Wische eine Wallet, um sie zu bearbeiten oder zu trennen.';

  @override
  String get insightsAllExchangesHint =>
      'Alles, was mit diesem Portfolio verbunden ist. Wische eine Börse, um sie zu trennen.';

  @override
  String insightsBreakEven(String price) {
    return 'Gewinnschwelle bei $price';
  }

  @override
  String get insightsSatsQuick => 'Ein paar Beträge testen';

  @override
  String get privacyDocTitle => 'Datenschutzerklärung';

  @override
  String get privacyDocLastUpdated => 'Zuletzt aktualisiert: Dezember 2026';

  @override
  String get privacyDocIntro =>
      'Hodler ist ein selbst hostbarer Open-Source-Bitcoin-Portfolio-Tracker. Diese Erklärung beschreibt, welche personenbezogenen Daten die Hodler-Web-App und die API verarbeiten, zu welchem Zweck und welche Rechte Ihnen nach der Datenschutz-Grundverordnung (DSGVO) zustehen.';

  @override
  String get privacyDocContents => 'Inhalt';

  @override
  String get privacyDocScopeTitle => 'Wer verantwortlich ist';

  @override
  String get privacyDocScopeBody =>
      'Personenbezogene Daten verarbeitet der Betreiber der Hodler-Instanz, die Sie nutzen. Er entscheidet über Zwecke und Mittel der Verarbeitung und ist Verantwortlicher im Sinne von Art. 4 Nr. 7 DSGVO.\n\nDie öffentliche Landingpage und das Open-Source-Repository werden vom Projektbetreuer bereitgestellt. Betreiben Sie eine eigene Hodler-Instanz, sind Sie für die darin gespeicherten Daten selbst verantwortlich.';

  @override
  String get privacyDocWebsiteTitle => 'Beim Besuch dieser Website';

  @override
  String get privacyDocWebsiteBody =>
      'Der Webserver, der Hodler ausliefert, verarbeitet automatisch die Daten, die Ihr Browser übermittelt: IP-Adresse, Datum und Uhrzeit der Anfrage, angeforderte Datei oder Schnittstelle, Referrer sowie Browser und Betriebssystem. Die API protokolliert zusätzlich Anfragedaten, um Missbrauch zu erkennen.\n\nWir nutzen diese Daten, um die Seite auszuliefern, den Dienst abzusichern und Fehler zu diagnostizieren. Rechtsgrundlage ist Art. 6 Abs. 1 lit. f DSGVO (berechtigtes Interesse an einem sicheren, zuverlässigen Betrieb). Profile werden daraus nicht gebildet.\n\nServer-Logs werden nach 7 Tagen gelöscht, sofern sie nicht zur Aufklärung eines Angriffs länger benötigt werden.';

  @override
  String get privacyDocStorageTitle => 'Cookies und lokale Speicherung';

  @override
  String get privacyDocStorageBody =>
      'Hodler setzt keine Werbe-, Analyse- oder Tracking-Cookies ein und nutzt keine Analyse-Dienste Dritter.\n\nDie Web-App speichert im Browser ausschließlich technisch notwendige Angaben: die Adresse der gewählten API, Ihr Sitzungs-Token sowie Ihre Sprach- und Design-Einstellung. Diese Einträge sind für die Funktion der App erforderlich (Art. 6 Abs. 1 lit. b DSGVO und § 25 Abs. 2 TDDDG) und werden beim Abmelden oder Löschen der Websitedaten entfernt.\n\nDa keine nicht notwendigen Cookies verwendet werden, erscheint kein Cookie-Banner.';

  @override
  String get privacyDocAccountTitle => 'Konto und Anmeldung';

  @override
  String get privacyDocAccountBody =>
      'Für eine Hodler-Instanz legen Sie ein Konto an. Verarbeitet werden Ihre E-Mail-Adresse, ein Hash Ihres Passworts und – wenn Sie es aktivieren – ein TOTP-Geheimnis für die Zwei-Faktor-Authentifizierung. Sitzungen werden mit einem JSON Web Token autorisiert.\n\nRechtsgrundlage ist Art. 6 Abs. 1 lit. b DSGVO (Erbringung des von Ihnen gewünschten Dienstes). Kontodaten bleiben gespeichert, bis Sie Ihr Konto löschen; sicherheitsrelevante Logs unterliegen den oben genannten Fristen.\n\nPasswörter werden nur als Hash gespeichert und sind für den Betreiber nicht lesbar.';

  @override
  String get privacyDocPortfolioTitle => 'Portfolio- und Verbindungsdaten';

  @override
  String get privacyDocPortfolioBody =>
      'Hodler speichert, was Sie eintragen oder verbinden, um Ihr Portfolio zu berechnen: manuelle Transaktionen (Beträge, Daten, Notizen), API-Schlüssel von Börsen, Wallet-Adressen, erweiterte öffentliche Schlüssel oder Watch-only-Descriptors sowie importierte On-Chain-Transaktionen.\n\nAPI-Schlüssel von Börsen werden nur mit Leserechten angefordert. Wallet-Verbindungen nutzen ausschließlich öffentliche Adressen, xpubs und Descriptors; Hodler fragt niemals nach einer Seed-Phrase oder einem Signiergerät.\n\nRechtsgrundlage ist Art. 6 Abs. 1 lit. b DSGVO. Importierte Transaktionsdaten werden mit der verbundenen Wallet oder Börse und mit Ihrem Konto gelöscht.';

  @override
  String get privacyDocRecipientsTitle => 'Empfänger und Auftragsverarbeiter';

  @override
  String get privacyDocRecipientsBody =>
      'Der Betrieb einer Hodler-Instanz kann folgende Empfänger einbeziehen:\n\n- Hosting-Anbieter: hostet diese Instanz und verarbeitet Daten im Auftrag des Betreibers nach Art. 28 DSGVO.\n- CoinGecko: ruft Bitcoin-Marktpreise ab. Die Anfragen enthalten keine Konto- oder Portfoliodaten, der Anbieter sieht jedoch die IP-Adresse des Servers oder Ihres Geräts.\n- Esplora-API (standardmäßig mempool.space): schlägt On-Chain-Transaktionen nach. Die von Ihnen verbundenen Adressen werden an den konfigurierten Dienst übermittelt; dadurch wird sichtbar, dass diese Instanz sie beobachtet.\n- Verbundene Börsen: nur wenn Sie eine verbinden. Der API-Schlüssel wird genutzt, um Guthaben und Trades zu lesen.\n\nEs werden keine Daten verkauft. Es gibt keine Werbung, keine Analyse und kein Tracking.';

  @override
  String get privacyDocTransfersTitle =>
      'Übermittlungen außerhalb der EU/des EWR';

  @override
  String get privacyDocTransfersBody =>
      'Einige Empfänger können außerhalb der EU/des EWR sitzen (CoinGecko, GitHub, Buy Me a Coffee, Ko-fi und der konfigurierte Esplora-Anbieter). Eine Übermittlung findet statt, wenn die Instanz diese Dienste aufruft oder Sie einen externen Link öffnen.\n\nSoweit erforderlich, beruht die Übermittlung auf einem Angemessenheitsbeschluss wie dem EU-US Data Privacy Framework oder auf Standardvertragsklauseln (Art. 46 DSGVO). Fehlt beides, stützt sie sich auf Art. 49 Abs. 1 lit. b DSGVO, weil sie zur Erbringung des von Ihnen gewünschten Dienstes erforderlich ist.\n\nSelbst-Hosting hält mehr davon in Ihrer eigenen Infrastruktur: Betreiben Sie die API und eine eigene Esplora-Instanz, verlassen die Adressen Ihren Server nicht mehr.';

  @override
  String get privacyDocRetentionTitle => 'Speicherdauer';

  @override
  String get privacyDocRetentionBody =>
      'Die Speicherdauer legt der Betreiber der Instanz fest. Sofern nichts anderes konfiguriert ist:\n\n- Konto-, Portfolio- und Verbindungsdaten: bis Sie sie oder Ihr Konto löschen.\n- Sitzungs-Token: bis sie ablaufen oder Sie sich abmelden.\n- Server-Logs: 7 Tage.\n- Backups: bis zu 30 Tage.\n- Zwischengespeicherte Preise und Marktdaten: Minuten bis Stunden; sie enthalten keine personenbezogenen Daten.\n\nGelöschte Daten können bis zum Ablauf der Backups dort noch vorhanden sein.';

  @override
  String get privacyDocSecurityTitle => 'Sicherheit';

  @override
  String get privacyDocSecurityBody =>
      'Hodler überträgt Daten über HTTPS, speichert API-Schlüssel von Börsen verschlüsselt, hält Passwörter nur als Hash vor und schützt Sitzungen mit signierten Tokens und optionaler Zwei-Faktor-Authentifizierung. Der Zugriff auf den Server ist auf den Betreiber beschränkt.\n\nKein System ist vollständig sicher. Beim Selbst-Hosting hängt die Sicherheit der Daten auch davon ab, wie Sie die Instanz betreiben und aktualisieren.';

  @override
  String get privacyDocRightsTitle => 'Ihre Rechte';

  @override
  String get privacyDocRightsBody =>
      'Nach der DSGVO haben Sie das Recht auf Auskunft (Art. 15), Berichtigung (Art. 16), Löschung (Art. 17), Einschränkung der Verarbeitung (Art. 18) und Datenübertragbarkeit (Art. 20). Sie können der Verarbeitung auf Grundlage berechtigter Interessen widersprechen (Art. 21) und eine Einwilligung jederzeit mit Wirkung für die Zukunft widerrufen (Art. 7 Abs. 3).\n\nWenden Sie sich zur Ausübung dieser Rechte an den oben genannten Betreiber. Halten Sie die Verarbeitung für rechtswidrig, können Sie sich bei einer Aufsichtsbehörde beschweren (Art. 77), insbesondere im Mitgliedstaat Ihres gewöhnlichen Aufenthalts, Ihres Arbeitsplatzes oder des Orts des mutmaßlichen Verstoßes.';

  @override
  String get privacyDocObjectTitle => 'Widerspruchsrecht';

  @override
  String get privacyDocObjectBody =>
      'Soweit die Verarbeitung auf Art. 6 Abs. 1 lit. f DSGVO beruht, haben Sie das Recht, aus Gründen, die sich aus Ihrer besonderen Situation ergeben, jederzeit Widerspruch einzulegen. Der Betreiber muss die Verarbeitung dann einstellen, es sei denn, er kann zwingende schutzwürdige Gründe nachweisen, die Ihre Interessen überwiegen, oder die Verarbeitung dient der Geltendmachung, Ausübung oder Verteidigung von Rechtsansprüchen. Ein Widerspruch gegen die für den Betrieb zwingend erforderliche Verarbeitung kann bedeuten, dass der Dienst nicht mehr erbracht werden kann.';

  @override
  String get privacyDocAutomatedTitle => 'Keine automatisierten Entscheidungen';

  @override
  String get privacyDocAutomatedBody =>
      'Hodler trifft keine automatisierten Entscheidungen einschließlich Profiling, die Ihnen gegenüber rechtliche Wirkung entfalten oder Sie in ähnlicher Weise erheblich beeinträchtigen (Art. 22 DSGVO). Marktstimmung und Portfolio-Kennzahlen sind informative Berechnungen; sie entscheiden nichts über Sie.';

  @override
  String get privacyDocProvisionTitle => 'Bereitstellung der Daten und Kinder';

  @override
  String get privacyDocProvisionBody =>
      'Sie stellen Daten freiwillig bereit. Konto- und Verbindungsdaten sind für die Portfolio-Verfolgung erforderlich; ohne sie funktioniert die App nicht. Eine gesetzliche oder vertragliche Pflicht zur Bereitstellung besteht nicht.\n\nHodler richtet sich nicht an Kinder. Der Betreiber verarbeitet wissentlich keine Daten von Kindern unter dem in der DSGVO festgelegten Alter (16 Jahre in Deutschland, niedriger, soweit Mitgliedstaaten dies vorsehen).';

  @override
  String get privacyDocChangesTitle => 'Änderungen dieser Erklärung';

  @override
  String get privacyDocChangesBody =>
      'Diese Erklärung wird aktualisiert, wenn sich die Verarbeitung ändert oder das Recht es verlangt. Das Datum oben zeigt die aktuelle Fassung. Wesentliche Änderungen werden auf dieser Seite bekannt gegeben; bei bestehendem Konto sollte der Betreiber zusätzlich in der App informieren.';

  @override
  String get privacyDocContactTitle => 'Kontakt';

  @override
  String get privacyDocContactBody =>
      'Fragen zu dieser Erklärung und Anträge zu Ihren Daten richten Sie an den oben genannten Betreiber. Technische Fragen zum Open-Source-Projekt können im GitHub-Repository gestellt werden.';

  @override
  String get privacyDocBackToTop => 'Nach oben';

  @override
  String get termsDocTitle => 'Nutzungsbedingungen und Haftungsausschluss';

  @override
  String get termsDocLastUpdated => 'Stand: Dezember 2026';

  @override
  String get termsDocIntro =>
      'Diese Nutzungsbedingungen regeln die Nutzung dieser Hodler-Instanz. Sie beschreiben, was der Dienst ist, was er nicht zusichert und welche Regeln bei der Nutzung gelten.';

  @override
  String get termsDocContents => 'Inhalt';

  @override
  String get termsDocScopeTitle => 'Geltungsbereich und Anbieter';

  @override
  String get termsDocScopeBody =>
      'Dieser Dienst wird von Assem Hussein (nachfolgend „wir“) als reines Open-Source-Projekt betrieben. Die Nutzung der unter der Adresse dieser Instanz bereitgestellten Webanwendung (nachfolgend „der Dienst“) erfolgt ausschließlich auf Grundlage dieser Nutzungsbedingungen.\n\nDer Dienst ist ein Bitcoin-Portfolio-Tracker, der es Nutzern ermöglicht, ihre Krypto-Bestände zu erfassen und deren Wertentwicklung zu verfolgen.';

  @override
  String get termsDocFreeTitle => 'Kostenlose Bereitstellung und Spenden';

  @override
  String get termsDocFreeBody =>
      'Die Nutzung des Dienstes ist kostenlos. Es besteht keine Pflicht zur Zahlung. Freiwillige Spenden dienen ausschließlich der Deckung der Betriebskosten (Server, Wartung) und begründen keinen Anspruch auf bestimmte Funktionen, Support oder eine bestimmte Verfügbarkeit des Dienstes.';

  @override
  String get termsDocAdviceTitle =>
      'Keine Anlage-, Finanz- oder Steuerberatung';

  @override
  String get termsDocAdviceBody =>
      'Der Dienst stellt ausdrücklich keine Anlageberatung, Finanzberatung, Steuerberatung oder sonstige professionelle Beratung dar. Alle im Dienst angezeigten Informationen, Kursdaten und Berechnungen dienen ausschließlich der allgemeinen Information und Unterhaltung. Sie sind nicht als Grundlage für finanzielle Entscheidungen geeignet.\n\nWir übernehmen keine Haftung für finanzielle Verluste, entgangene Gewinne oder sonstige Nachteile, die aus der Nutzung der angezeigten Daten oder der daraus abgeleiteten Entscheidungen entstehen. Für die Richtigkeit, Vollständigkeit und Aktualität der angezeigten Kursdaten wird keine Gewähr übernommen. Konsultiere für finanzielle und steuerliche Fragen bitte einen qualifizierten Fachberater.';

  @override
  String get termsDocAsIsTitle => 'Bereitstellung „wie besehen“ („As is“)';

  @override
  String get termsDocAsIsBody =>
      'Der Dienst wird „wie besehen“ und „wie verfügbar“ bereitgestellt. Wir übernehmen keine ausdrückliche oder stillschweigende Gewährleistung für die Verfügbarkeit, Fehlerfreiheit, Sicherheit oder Eignung des Dienstes für einen bestimmten Zweck.\n\nWir behalten uns das Recht vor, den Dienst jederzeit und ohne vorherige Ankündigung zu ändern, einzuschränken, auszusetzen oder dauerhaft einzustellen. Ein Anspruch auf eine bestimmte Verfügbarkeitsdauer besteht nicht.';

  @override
  String get termsDocLiabilityTitle => 'Haftungsbeschränkung';

  @override
  String get termsDocLiabilityBody =>
      'Wir haften unbeschränkt für Vorsatz und grobe Fahrlässigkeit sowie bei der Verletzung von Leben, Körper oder Gesundheit.\n\nFür Schäden, die auf leichte Fahrlässigkeit zurückzuführen sind, haften wir nur bei Verletzung einer wesentlichen Vertragspflicht (einer Pflicht, deren Erfüllung die ordnungsgemäße Durchführung des Vertrags überhaupt erst ermöglicht und auf deren Einhaltung der Nutzer regelmäßig vertrauen darf). In diesem Fall ist die Haftung auf den vorhersehbaren, vertragstypischen Schaden begrenzt.\n\nDa der Dienst unentgeltlich bereitgestellt wird, ist die Haftung für leichte Fahrlässigkeit – soweit gesetzlich zulässig – auf die Höhe der von dir in den letzten zwölf Monaten an uns geleisteten Spenden begrenzt. Bei Nutzern, die keine Spenden geleistet haben, entfällt diese Haftung, soweit gesetzlich zulässig.\n\nWir haften insbesondere nicht für:\n\n- Datenverlust, der durch technische Störungen, höhere Gewalt oder unsachgemäße Nutzung entsteht;\n- Ausfälle oder Fehlfunktionen von Drittanbieter-Diensten (z. B. API-Schnittstellen für Kursdaten);\n- Schäden, die daraus entstehen, dass du dich auf die Richtigkeit der angezeigten Daten verlässt.\n\nDiese Haftungsbeschränkung gilt auch zugunsten unserer Erfüllungsgehilfen.';

  @override
  String get termsDocUseTitle => 'Nutzungspflichten und zulässige Nutzung';

  @override
  String get termsDocUseBody =>
      'Du verpflichtest dich, den Dienst nicht missbräuchlich zu nutzen. Insbesondere ist es untersagt:\n\n- Automated Scanning, Penetrationstests oder Angriffe auf die Infrastruktur durchzuführen;\n- Sicherheitsmechanismen zu umgehen oder zu deaktivieren;\n- Den Dienst in einer Weise zu nutzen, die die Verfügbarkeit für andere Nutzer beeinträchtigt (z. B. übermäßige Last durch Skripte);\n- Inhalte hochzuladen oder zu übertragen, die illegal, schädlich oder Rechte Dritter verletzen.\n\nBei Verstößen behalten wir uns das Recht vor, den Zugang zum Dienst ohne vorherige Ankündigung zu sperren.';

  @override
  String get termsDocLicenseTitle =>
      'Open-Source-Lizenz und Haftungsausschluss der Lizenz';

  @override
  String get termsDocLicenseBody =>
      'Der Quellcode dieses Dienstes steht unter der GNU Affero General Public License v3.0 (AGPL-3.0). Die AGPL-3.0 enthält einen eigenen Haftungsausschluss (Abschnitte 15 und 16 der Lizenz), der unabhängig und ergänzend zu diesen Nutzungsbedingungen gilt. Rechtlich verbindlich ist der englische Originaltext der AGPL-3.0.\n\nSoweit der Quellcode von Dritten weiterverwendet wird, gelten die Bedingungen der AGPL-3.0. Diese Nutzungsbedingungen regeln ausschließlich die Nutzung der von uns betriebenen Webanwendung (des Dienstes) und nicht die Rechte an der Software selbst.';

  @override
  String get termsDocPrivacyTitle => 'Datenschutz';

  @override
  String get termsDocPrivacyBody =>
      'Die Verarbeitung personenbezogener Daten (z. B. E-Mail-Adresse bei Registrierung, IP-Adresse) erfolgt gemäß unserer Datenschutzerklärung, die als separates Dokument auf der Website abrufbar ist. Dort findest du auch Informationen zu deinen Rechten nach der DSGVO.';

  @override
  String get termsDocChangesTitle => 'Änderungen dieser Nutzungsbedingungen';

  @override
  String get termsDocChangesBody =>
      'Wir behalten uns vor, diese Nutzungsbedingungen mit Wirkung für die Zukunft zu ändern, sofern dies aus rechtlichen oder technischen Gründen erforderlich ist. Über wesentliche Änderungen werden registrierte Nutzer per E-Mail oder durch einen Hinweis auf der Website informiert. Die weitere Nutzung des Dienstes nach Inkrafttreten der Änderungen gilt als Zustimmung.';

  @override
  String get termsDocLawTitle => 'Anwendbares Recht und Salvatorische Klausel';

  @override
  String get termsDocLawBody =>
      'Es gilt deutsches Recht unter Ausschluss des UN-Kaufrechts.\n\nSollten einzelne Bestimmungen dieser Nutzungsbedingungen unwirksam sein oder werden, bleibt die Wirksamkeit der übrigen Bestimmungen davon unberührt. An die Stelle der unwirksamen Bestimmung tritt die gesetzliche Regelung.';

  @override
  String get termsDocContactTitle => 'Kontakt';

  @override
  String get termsDocContactBody =>
      'Fragen zu diesen Nutzungsbedingungen und rechtliche Anfragen richtest du an den oben genannten Betreiber. Technische Fragen zum Open-Source-Projekt kannst du im GitHub-Repository stellen.';

  @override
  String get termsDocOpenLicense => 'AGPL-3.0 lesen';

  @override
  String get termsDocOpenPrivacy => 'Zur Datenschutzerklärung';

  @override
  String get termsDocBackToTop => 'Nach oben';

  @override
  String get landingFooterPrivacy => 'Datenschutz';

  @override
  String get landingPrivacyPolicyLink => 'Datenschutzerklärung lesen';

  @override
  String get insightsWhitepaperEyebrow => 'Bitcoin-Grundlagen';

  @override
  String get insightsWhitepaperTitle => 'Das Bitcoin-Whitepaper';

  @override
  String get insightsWhitepaperSubtitle =>
      'Satoshi Nakamoto · 2008 · Bitcoin: A Peer-to-Peer Electronic Cash System';

  @override
  String get insightsLevelNonTechnical => 'Ohne Fachjargon';

  @override
  String get insightsLevelTechnical => 'Technisch';

  @override
  String get insightsSectionExpand => 'Abschnitt anzeigen';

  @override
  String get insightsSectionCollapse => 'Abschnitt ausblenden';

  @override
  String get insightsWhitepaperSimpleEyebrow =>
      'Die große Idee · Einfach erklärt';

  @override
  String get insightsWhitepaperTechnicalEyebrow =>
      'Abstract · Technische Zusammenfassung';

  @override
  String get insightsWhitepaperSimpleSummary =>
      'Stell dir ein gemeinsames Notizbuch für Geld vor, von dem viele Menschen eine Kopie besitzen. Du kannst digitales Geld direkt an jemand anderen senden, ohne dass eine Bank das Notizbuch für dich führt. Bitcoins große Idee ist ein Weg für diese Menschen, sich darauf zu einigen, welche Zahlungen stattgefunden haben, damit dasselbe Geld nicht zweimal ausgegeben werden kann.';

  @override
  String get insightsWhitepaperTechnicalSummary =>
      'Das Whitepaper schlägt ein elektronisches Peer-to-Peer-Bargeldsystem vor, das doppelte Ausgaben ohne vertrauenswürdigen Finanzintermediär verhindert. Digitale Signaturen autorisieren Übertragungen; ein verteilter Zeitstempelserver ordnet Transaktionen in einer hash-verknüpften Proof-of-Work-Kette. Knoten konvergieren auf die gültige Kette mit der größten kumulierten Rechenarbeit, unter der Annahme, dass die ehrliche Mehrheit die Hash-Leistung stellt.';

  @override
  String get insightsWhitepaperSimpleStep1 => 'Du signierst eine Zahlung';

  @override
  String get insightsWhitepaperSimpleStep2 => 'Das Netzwerk prüft sie';

  @override
  String get insightsWhitepaperSimpleStep3 => 'Miner bündeln Zahlungen';

  @override
  String get insightsWhitepaperSimpleStep4 =>
      'Ein Block wird Teil der Geschichte';

  @override
  String get insightsWhitepaperTechnicalStep1 =>
      'Transaktionseingänge signieren';

  @override
  String get insightsWhitepaperTechnicalStep2 => 'Verbreiten & validieren';

  @override
  String get insightsWhitepaperTechnicalStep3 => 'Proof of Work erzeugen';

  @override
  String get insightsWhitepaperTechnicalStep4 => 'Die gültige Kette erweitern';

  @override
  String get insightsWhitepaperSimpleKeyReference => '§2 · Transaktionen';

  @override
  String get insightsWhitepaperSimpleKeyTitle =>
      'Dein Schlüssel bestätigt eine Zahlung';

  @override
  String get insightsWhitepaperSimpleKeyText =>
      'Deine Wallet nutzt einen geheimen Schlüssel, um eine Zahlung zu bestätigen — wie eine besondere Unterschrift, die nur du leisten kannst. Jeder kann die Signatur prüfen, ohne dein Geheimnis zu kennen. Sie beweist die Erlaubnis auszugeben, nicht deine reale Identität.';

  @override
  String get insightsWhitepaperSimpleNotebookReference =>
      '§3–5 · Zeit & Einigung';

  @override
  String get insightsWhitepaperSimpleNotebookTitle =>
      'Alle prüfen dasselbe Notizbuch';

  @override
  String get insightsWhitepaperSimpleNotebookText =>
      'Zahlungen werden zu Seiten namens Blöcken gebündelt. Jede Seite verweist auf die vorherige. Wer Bitcoin betreibt, prüft die Regeln selbst. Erscheinen zwei Versionen, folgen sie der gültigen Geschichte mit der größten gesamten Rechenarbeit — nicht einfach der mit den meisten Seiten.';

  @override
  String get insightsWhitepaperSimpleWorkReference =>
      '§4 & §6 · Arbeit & Belohnung';

  @override
  String get insightsWhitepaperSimpleWorkTitle =>
      'Eine Seite hinzuzufügen kostet echte Arbeit';

  @override
  String get insightsWhitepaperSimpleWorkText =>
      'Miner stellen viele Vermutungen an, um ein schwieriges Zahlenrätsel zu lösen. Wer gewinnt, darf einen Block hinzufügen und neue Bitcoin plus Gebühren einnehmen. Alte Seiten umzuschreiben bedeutet, diese Arbeit erneut zu leisten und alle anderen einzuholen — das macht Betrug schwer.';

  @override
  String get insightsWhitepaperSimpleChangeReference =>
      '§7–9 · Speicher & Zahlungen';

  @override
  String get insightsWhitepaperSimpleChangeTitle =>
      'Zahlungen können Wechselgeld enthalten';

  @override
  String get insightsWhitepaperSimpleChangeText =>
      'Wie beim Bezahlen mit einem größeren Schein, bei dem du Wechselgeld zurückbekommst, kann eine Bitcoin-Zahlung frühere Beträge ausgeben, jemanden bezahlen und den Rest an dich zurücksenden. Das Paper erklärt außerdem, wie sich Speicher sparen lässt und wie eine leichte Wallet eine Zahlung mit weniger Daten prüfen kann — mit schwächeren Garantien als bei vollständiger Prüfung.';

  @override
  String get insightsWhitepaperSimplePrivacyReference => '§10 · Privatsphäre';

  @override
  String get insightsWhitepaperSimplePrivacyTitle =>
      'Öffentliche Zahlungen, kein privates Tagebuch';

  @override
  String get insightsWhitepaperSimplePrivacyText =>
      'Die Zahlungshistorie ist öffentlich, nutzt aber Schlüssel statt Namen. Das macht Bitcoin nicht anonym: Zahlungen lassen sich miteinander und manchmal mit einer Person verbinden. Das Paper empfiehlt neue Schlüssel, um das Verknüpfen von Zahlungen zu erschweren.';

  @override
  String get insightsWhitepaperSimpleSecurityReference => '§11–12 · Sicherheit';

  @override
  String get insightsWhitepaperSimpleSecurityTitle =>
      'Mehr Blöcke bedeuten mehr Sicherheit';

  @override
  String get insightsWhitepaperSimpleSecurityText =>
      'Eine Zahlung wird schwerer rückgängig zu machen, je mehr Blöcke danach hinzukommen. Das ist kein Versprechen, dass Betrug unmöglich ist. Das Sicherheitsargument des Papers setzt voraus, dass ehrliche Miner mehr Rechenleistung kontrollieren als ein Angreifer. Es geht um sichere Zahlungen — nicht um Kursprognosen.';

  @override
  String get insightsWhitepaperTechnicalKeyReference => '§2 · Transaktionen';

  @override
  String get insightsWhitepaperTechnicalKeyTitle =>
      'Digitale Signaturen & Eigentum';

  @override
  String get insightsWhitepaperTechnicalKeyText =>
      'Das Paper modelliert eine Münze als Kette digitaler Signaturen. Jeder Eigentümer signiert den Hash der vorherigen Transaktion und den öffentlichen Schlüssel des nächsten Eigentümers. Signaturen belegen die Autorisierung, können aber nicht allein belegen, dass ein Eingang noch nicht ausgegeben wurde; die Reihenfolge der Transaktionen braucht Netzwerkkonsens.';

  @override
  String get insightsWhitepaperTechnicalNotebookReference =>
      '§3–5 · Zeit & Einigung';

  @override
  String get insightsWhitepaperTechnicalNotebookTitle =>
      'Zeitstempel & Kettenauswahl';

  @override
  String get insightsWhitepaperTechnicalNotebookText =>
      'Hash-verknüpfte Blöcke legen die Transaktionshistorie fest. Knoten validieren Transaktionen und Proof of Work und erweitern dann die gültige Kette mit der größten kumulierten Arbeit. Der Begriff „längste Kette“ im Paper meint angesammelte Rechenarbeit, keine bedingungslose Bevorzugung der Blockanzahl. Konkurrierende Zweige können vorübergehend bestehen, bis zusätzliche Arbeit sie auflöst.';

  @override
  String get insightsWhitepaperTechnicalWorkReference =>
      '§4 & §6 · Arbeit & Belohnung';

  @override
  String get insightsWhitepaperTechnicalWorkTitle =>
      'Proof of Work & wirtschaftliche Anreize';

  @override
  String get insightsWhitepaperTechnicalWorkText =>
      'Miner suchen eine Nonce, deren Block-Hash das Schwierigkeitsziel erfüllt. Einen historischen Block zu ändern erfordert, seinen Proof of Work und den der folgenden Blöcke neu zu berechnen und die ehrliche Kette zu überholen. Neu ausgegebene Coins und Transaktionsgebühren schaffen Anreize; das Paper erwartet einen Übergang zu gebührenfinanzierten Belohnungen.';

  @override
  String get insightsWhitepaperTechnicalChangeReference =>
      '§7–9 · Speicher & Zahlungen';

  @override
  String get insightsWhitepaperTechnicalChangeTitle =>
      'Merkle-Beweise & Transaktionsstruktur';

  @override
  String get insightsWhitepaperTechnicalChangeText =>
      'Merkle-Bäume ermöglichen Einschlussbeweise für Transaktionen und das Abschneiden alter Transaktionsdaten. Simplified Payment Verification nutzt Block-Header und Merkle-Zweige statt vollständiger Validierung und bietet schwächere Zusicherungen gegenüber einem Angreifer. Mehrere Eingänge und Ausgänge erlauben Wertbündelung und Wechselgeld; Eingänge verbrauchen zuvor ungenutzte Transaktionsausgänge.';

  @override
  String get insightsWhitepaperTechnicalPrivacyReference =>
      '§10 · Privatsphäre';

  @override
  String get insightsWhitepaperTechnicalPrivacyTitle =>
      'Pseudonymität & Verknüpfbarkeit';

  @override
  String get insightsWhitepaperTechnicalPrivacyText =>
      'Privatsphäre beruht darauf, öffentliche Schlüssel von realen Identitäten zu trennen, statt den Transaktionsgraphen zu verbergen. Neue Schlüsselpaare verringern direkte Verknüpfungen, aber Transaktionen mit mehreren Eingängen und andere beobachtbare Beziehungen können gemeinsames Eigentum offenlegen. Das vorgeschlagene Modell garantiert keine Anonymität.';

  @override
  String get insightsWhitepaperTechnicalSecurityReference =>
      '§11–12 · Sicherheit';

  @override
  String get insightsWhitepaperTechnicalSecurityTitle =>
      'Probabilistische Finalität & Annahmen';

  @override
  String get insightsWhitepaperTechnicalSecurityText =>
      'Die Angreiferanalyse modelliert ein Rennen zwischen ehrlichen und gegnerischen Proof-of-Work-Ketten. Liegt der Hash-Leistungsanteil des Angreifers unter dem ehrlichen Anteil, sinkt die Wahrscheinlichkeit aufzuholen mit der Bestätigungstiefe unter den Annahmen des Papers. Bestätigungen bieten probabilistische, keine absolute Finalität; die Analyse belegt weder Marktwert noch Anlagerenditen.';

  @override
  String get insightsWhitepaperSimpleTakeaway =>
      'Bitcoin ersetzt einen einzelnen vertrauenswürdigen Buchhalter durch eine öffentliche Geschichte, unabhängig geprüfte Regeln und Mining-Arbeit, die das Umschreiben dieser Geschichte erschwert.';

  @override
  String get insightsWhitepaperTechnicalTakeaway =>
      'Der Beitrag ist die Kombination aus signaturbasierter Autorisierung, Proof-of-Work-Zeitstempeln, unabhängiger Validierung und Anreizen, um ohne zentralen Intermediär probabilistischen Konsens zu erreichen.';

  @override
  String get insightsWhitepaperKeyTakeaway => 'Das Wichtigste:';

  @override
  String get insightsWhitepaperReadOriginal => 'Das Original lesen';

  @override
  String get insightsWhitepaperDiagramSimple1 =>
      'Nur dein geheimer Schlüssel kann deine Zahlung bestätigen.';

  @override
  String get insightsWhitepaperDiagramSimple2 =>
      'Jede neue Seite ist mit der vorherigen verknüpft.';

  @override
  String get insightsWhitepaperDiagramSimple3 =>
      'Miner probieren viele Vermutungen, um den nächsten Block zu verdienen.';

  @override
  String get insightsWhitepaperDiagramSimple4 =>
      'Bezahle jemanden und schicke den Rest zurück in deine Wallet.';

  @override
  String get insightsWhitepaperDiagramSimple5 =>
      'Namen sind verborgen, aber Zahlungen lassen sich trotzdem verknüpfen.';

  @override
  String get insightsWhitepaperDiagramSimple6 =>
      'Mehr Blöcke nach einer Zahlung schaffen mehr Sicherheit.';

  @override
  String get insightsWhitepaperDiagramTechnical1 =>
      'Ein privater Schlüssel signiert; der öffentliche Schlüssel verifiziert.';

  @override
  String get insightsWhitepaperDiagramTechnical2 =>
      'Jeder Block bindet den Hash des vorherigen Blocks ein.';

  @override
  String get insightsWhitepaperDiagramTechnical3 =>
      'Viele Nonce-Versuche; nur ein gültiger Hash trifft das Ziel.';

  @override
  String get insightsWhitepaperDiagramTechnical4 =>
      'Eingänge finanzieren einen Zahlungsausgang und einen Wechselgeldausgang.';

  @override
  String get insightsWhitepaperDiagramTechnical5 =>
      'Öffentliche Schlüssel sind sichtbar; Identitätsverknüpfungen können dennoch entstehen.';

  @override
  String get insightsWhitepaperDiagramTechnical6 =>
      'Späterer Proof of Work erschwert das Umschreiben der Geschichte.';

  @override
  String get insightsLightningEyebrow => 'Jenseits der Basiskette';

  @override
  String get insightsLightningTitle => 'Das Lightning-Netzwerk';

  @override
  String get insightsLightningSubtitle =>
      'Dieselben Bitcoin. Eine andere Art zu zahlen.';

  @override
  String get insightsLightningSimpleSummary =>
      'Lightning lässt dich echte Bitcoin über Zahlungskanäle senden, statt jede Zahlung auf Bitcoins Hauptkette zu speichern. Denk an eine gemeinsame Rechnung: Du legst Bitcoin beiseite, aktualisierst beim Bezahlen, wem was gehört, und rechnest den Endsaldo on-chain ab, wenn der Kanal schließt. Es ist keine neue Coin.';

  @override
  String get insightsLightningTechnicalSummary =>
      'Lightning ist ein Bitcoin-Layer-2-Protokoll aus bidirektionalen Zahlungskanälen. Ein On-Chain-Funding-Output sichert Off-Chain-Commitment-Updates ab. Multi-Hop-Zahlungen nutzen meist Hash Time-Locked Contracts (HTLCs) und Onion-Routing, um die Weiterleitung an das Zahlungsgeheimnis des Empfängers zu binden, ohne jede Übertragung auf der Basiskette zu veröffentlichen.';

  @override
  String get insightsLightningSimpleStage1Title =>
      'Eine gemeinsame Rechnung öffnen';

  @override
  String get insightsLightningSimpleStage1Text =>
      'Ein Kanal sperrt Bitcoin in einer On-Chain-Transaktion. Mit einer selbstverwahrten Lightning-Wallet kontrollierst du deine Schlüssel; manche Wallets verwalten Kanäle für dich.';

  @override
  String get insightsLightningSimpleStage2Title =>
      'Sats durch das Netzwerk senden';

  @override
  String get insightsLightningSimpleStage2Text =>
      'Zahlungen aktualisieren die Kanalsalden. Du brauchst keinen direkten Kanal zu jeder Person: Eine Zahlung kann über verbundene Kanäle laufen, mit kleinen Routing-Gebühren.';

  @override
  String get insightsLightningSimpleStage3Title => 'Auf Bitcoin abrechnen';

  @override
  String get insightsLightningSimpleStage3Text =>
      'Das Schließen des Kanals bringt die Endsalen on-chain zurück. Zwischen Öffnen und Schließen können viele Zahlungen stattfinden, ohne jedes Mal eine eigene On-Chain-Transaktion.';

  @override
  String get insightsLightningTechnicalStage1Title => 'Einen Kanal finanzieren';

  @override
  String get insightsLightningTechnicalStage1Text =>
      'Eine Funding-Transaktion erzeugt typischerweise einen 2-von-2-Multisig-Output. Commitment-Transaktionen bilden die Salden der Peers ab; Widerrufsmechanismen schrecken vor der Veröffentlichung veralteter Zustände ab.';

  @override
  String get insightsLightningTechnicalStage2Title =>
      'Off-Chain aktualisieren & routen';

  @override
  String get insightsLightningTechnicalStage2Text =>
      'Peers tauschen signierte Zustandsaktualisierungen aus. Multi-Hop-HTLCs verknüpfen bedingte Übertragungen über Kanäle; das Preimage des Empfängers ermöglicht die Abrechnung entlang der Route. Routing-Gebühren und gerichtete Liquidität begrenzen die Pfade.';

  @override
  String get insightsLightningTechnicalStage3Title =>
      'Schließen & on-chain durchsetzen';

  @override
  String get insightsLightningTechnicalStage3Text =>
      'Ein kooperatives Schließen rechnet die vereinbarten Salden ab. Ein einseitiges Schließen veröffentlicht eine Commitment-Transaktion und kann Timelocks und weitere Transaktionen erfordern, mit On-Chain-Gebühren und verzögerter Ausgabemöglichkeit.';

  @override
  String get insightsLightningSimpleRouting =>
      'Alice kann einen Shop über einen verbundenen Relay bezahlen. Der Relay leitet die Zahlung weiter — er erhält das Geld des Shops nicht als eigenes.';

  @override
  String get insightsLightningTechnicalRouting =>
      'Eine Multi-Hop-Zahlung verschiebt lokale Salden auf jedem Kanal. HTLC-Bedingungen koordinieren die Abrechnung; Onion-Routing begrenzt die Sicht jedes Weiterleitungsknotens, garantiert aber keine Anonymität.';

  @override
  String get insightsLightningTradeoffTitle => 'Die Kompromisse';

  @override
  String get insightsLightningSimpleTradeoff =>
      'Schnell heißt nicht garantiert: Eine Route braucht genug ausgebbares Guthaben in der richtigen Richtung. Zahlungen können fehlschlagen, Gebühren schwanken. Selbstverwahrte Kanäle müssen überwacht werden (oder einen Watchtower nutzen); ein erzwungenes Schließen kann den Zugriff auf Gelder verzögern. Eine verwahrte Wallet erfordert Vertrauen in ihren Anbieter.';

  @override
  String get insightsLightningTechnicalTradeoff =>
      'Der Erfolg hängt von gerichteter Kanalliquidität, erreichbaren Peers und Routenbedingungen ab. Empfangen erfordert eingehende Liquidität. Nicht verwahrte Nutzer müssen auf widerrufene Commitments achten oder die Überwachung an einen Watchtower delegieren. Verwahrte Salden sind Ansprüche an einen Anbieter, keine selbst kontrollierten Kanalfonds.';

  @override
  String get insightsLightningResources => 'Lightning-Ressourcen';

  @override
  String get insightsLightningSpeedTitle => 'Geschwindigkeit';

  @override
  String get insightsLightningSpeedText =>
      'Lightning-Zahlungen sind oft in Sekunden abgeschlossen; die On-Chain-Bestätigung hängt von der Aufnahme in einen Block ab.';

  @override
  String get insightsLightningFeesTitle => 'Gebühren';

  @override
  String get insightsLightningFeesText =>
      'Routing-Gebühren sind oft klein, aber nicht immer null. Das Öffnen und Schließen von Kanälen verursacht On-Chain-Gebühren.';

  @override
  String get insightsLightningBestSuitedTitle => 'Am besten geeignet für';

  @override
  String get insightsLightningBestSuitedText =>
      'Häufige, kleinere Zahlungen. Große Übertragungen können durch verfügbare Routenliquidität begrenzt sein.';

  @override
  String get insightsLightningAlice => 'Alice';

  @override
  String get insightsLightningRelay => 'Relay';

  @override
  String get insightsLightningShop => 'Shop';

  @override
  String get insightsLightningSimpleAliceDetail => 'Deine Wallet';

  @override
  String get insightsLightningSimpleRelayDetail => 'Verbundene Wallet';

  @override
  String get insightsLightningSimpleShopDetail => 'Erhält deine Sats';

  @override
  String get insightsLightningTechnicalAliceDetail => 'Sender';

  @override
  String get insightsLightningTechnicalRelayDetail => 'Weiterleitungsknoten';

  @override
  String get insightsLightningTechnicalShopDetail => 'Empfänger';

  @override
  String get insightsLightningSimpleChannel1 => 'Kanal 1';

  @override
  String get insightsLightningSimpleChannel2 => 'Kanal 2';

  @override
  String get insightsLightningTechnicalChannel1 => 'HTLC · Hop 1';

  @override
  String get insightsLightningTechnicalChannel2 => 'HTLC · Hop 2';

  @override
  String get insightsLightningSimpleDiagramNote =>
      'Kein direkter Kanal von Alice zum Shop nötig';

  @override
  String get insightsLightningTechnicalDiagramNote =>
      'Off-Chain-Updates · On-Chain-Durchsetzung';

  @override
  String get insightsLightningDiagramAria =>
      'Alice bezahlt einen Shop über einen Relay mit zwei verbundenen Lightning-Kanälen';

  @override
  String get authPasswordChangeStartFailed =>
      'Der Server verlangt ein neues Passwort, hat die Änderung aber nicht gestartet. Bitte melde dich erneut an.';

  @override
  String get authPasswordChangeExpired =>
      'Die Zeit zum Festlegen eines neuen Passworts ist abgelaufen. Melde dich erneut mit deinem temporären Passwort an.';

  @override
  String get authPasswordChangeFailed =>
      'Dein neues Passwort konnte nicht gespeichert werden. Bitte versuche es erneut.';

  @override
  String get passwordChangeRequiredTitle => 'Neues Passwort festlegen';

  @override
  String get passwordChangeRequiredDescription =>
      'Du hast dich mit einem temporären Passwort deines Administrators angemeldet. Lege ein eigenes Passwort fest, um fortzufahren.';

  @override
  String get passwordPolicyHint =>
      'Mindestens 8 Zeichen mit einem Groß- und einem Kleinbuchstaben, einer Ziffer und einem Sonderzeichen. Es muss sich vom temporären Passwort unterscheiden.';

  @override
  String get passwordChangeRequiredSubmit => 'Speichern und fortfahren';

  @override
  String get deleteAccount => 'Konto löschen';

  @override
  String get deleteAccountTitle => 'Konto wirklich löschen?';

  @override
  String get deleteAccountDescription =>
      'Dadurch werden dein Konto und alle zugehörigen Daten dauerhaft gelöscht: Portfolio, Wallets, Transaktionen, Börsenverbindungen und Einstellungen. Das kann nicht rückgängig gemacht werden.';

  @override
  String get deleteAccountTwoFactorCode =>
      'Authenticator- oder Wiederherstellungscode';

  @override
  String get deleteAccountTwoFactorCodeOptional =>
      'Authenticator-Code (falls Zwei-Faktor aktiv ist)';

  @override
  String get deleteAccountConfirm => 'Endgültig löschen';

  @override
  String get deleteAccountInvalidCredentials =>
      'Das Passwort oder der Zwei-Faktor-Code ist falsch.';

  @override
  String get deleteAccountFailed =>
      'Dein Konto konnte nicht gelöscht werden. Bitte versuche es erneut.';

  @override
  String get deleteAccountSuccess =>
      'Dein Konto und alle zugehörigen Daten wurden gelöscht.';

  @override
  String get administration => 'Administration';

  @override
  String get adminUsers => 'Benutzer';

  @override
  String get adminMarketFeeds => 'News und Fear-&-Greed-Index';

  @override
  String get adminMarketFeedsDescription =>
      'Zeigt Bitcoin-Schlagzeilen und den Marktstimmungsindex von Drittanbietern. Schalte es aus, damit der Server nur deine Esplora-API und die Preisquellen kontaktiert.';

  @override
  String get adminForbidden => 'Nur Administratoren können das tun.';

  @override
  String get adminLoadUsersFailed =>
      'Die Benutzer konnten nicht geladen werden.';

  @override
  String get adminActionFailed =>
      'Die Änderung konnte nicht gespeichert werden. Bitte versuche es erneut.';

  @override
  String get adminLoadSettingsFailed =>
      'Die Instanzeinstellungen konnten nicht geladen werden.';

  @override
  String get adminSaveSettingsFailed =>
      'Die Instanzeinstellungen konnten nicht gespeichert werden.';

  @override
  String get adminTemporaryPasswordTitle => 'Temporäres Passwort';

  @override
  String get adminTemporaryPasswordNote =>
      'Dieses Passwort wird nur einmal angezeigt. Gib es sicher weiter: Der Benutzer muss bei der ersten Anmeldung ein neues Passwort festlegen.';

  @override
  String get adminCopyPassword => 'Passwort kopieren';

  @override
  String get adminAddUser => 'Benutzer hinzufügen';

  @override
  String get adminAddUserDescription =>
      'Das Konto erhält ein temporäres Passwort, das du weitergibst. Der Benutzer legt bei der ersten Anmeldung ein eigenes Passwort fest.';

  @override
  String get adminAdministrator => 'Administrator';

  @override
  String get adminAdministratorDescription =>
      'Kann Benutzer und Instanzeinstellungen verwalten.';

  @override
  String get adminCreateUser => 'Benutzer anlegen';

  @override
  String get adminResetPassword => 'Passwort zurücksetzen';

  @override
  String adminResetPasswordConfirm(String email) {
    return 'Ein neues temporäres Passwort für $email ausstellen? Das aktuelle Passwort funktioniert dann nicht mehr, und bei der nächsten Anmeldung muss ein neues festgelegt werden.';
  }

  @override
  String get adminDeleteUser => 'Benutzer löschen';

  @override
  String adminDeleteUserConfirm(String email) {
    return '$email endgültig löschen? Alle zugehörigen Daten (Portfolio, Wallets, Transaktionen, Börsenverbindungen und Einstellungen) werden gelöscht. Das kann nicht rückgängig gemacht werden.';
  }

  @override
  String get adminRoleGranted => 'Der Benutzer ist jetzt Administrator.';

  @override
  String get adminRoleRemoved => 'Der Benutzer ist kein Administrator mehr.';

  @override
  String get adminUserDeleted =>
      'Der Benutzer und alle zugehörigen Daten wurden gelöscht.';

  @override
  String get adminYou => 'Du';

  @override
  String get adminBadgeAdmin => 'Admin';

  @override
  String get adminBadgeMustChangePassword => 'Muss Passwort ändern';

  @override
  String get adminBadgeTwoFactor => '2FA';

  @override
  String get adminUserActions => 'Benutzeraktionen';

  @override
  String get adminMakeAdmin => 'Zum Administrator machen';

  @override
  String get adminRemoveAdmin => 'Administratorrechte entziehen';

  @override
  String get desktopStartingTitle => 'Hodler wird gestartet';

  @override
  String get desktopStartingBody =>
      'Lokaler Server und Datenbank werden eingerichtet. Der erste Start kann einen Moment dauern.';

  @override
  String get desktopStagePreparing => 'Vorbereitung…';

  @override
  String get desktopStageInitializingDatabase =>
      'Lokale Datenbank wird initialisiert…';

  @override
  String get desktopStageStartingDatabase => 'Lokale Datenbank wird gestartet…';

  @override
  String get desktopStageStartingApi => 'Hodler-Server wird gestartet…';

  @override
  String get desktopStageWaitingForServer =>
      'Warten auf die Bereitschaft des Servers…';

  @override
  String get desktopStageStopping => 'Lokaler Server wird beendet…';

  @override
  String get desktopStartupFailedTitle =>
      'Hodler konnte nicht gestartet werden';

  @override
  String get desktopStartupFailedBody =>
      'Der lokale Server wurde nicht gestartet.';

  @override
  String get desktopLogsLabel => 'Protokolle werden gespeichert in:';

  @override
  String get desktopRetry => 'Erneut versuchen';

  @override
  String get desktopQuit => 'Beenden';

  @override
  String get desktopUpdateAvailable => 'Update verfügbar';

  @override
  String desktopUpdateAvailableWithVersion(String version) {
    return 'Hodler $version ist verfügbar.';
  }

  @override
  String get desktopUpdateUpgrade => 'Aktualisieren';

  @override
  String get desktopUpdateDownloading => 'Update wird heruntergeladen…';

  @override
  String get desktopUpdateInstalling => 'Update wird installiert…';

  @override
  String get desktopUpdateRestarting =>
      'Hodler startet neu, um das Update abzuschließen.';

  @override
  String get desktopUpdateFailed =>
      'Das Update konnte nicht installiert werden. Versuche es erneut oder lade es von GitHub Releases herunter.';

  @override
  String get desktopUpdateRetry => 'Erneut versuchen';

  @override
  String get desktopCheckForUpdates => 'Nach Updates suchen';

  @override
  String get desktopUpToDate => 'Hodler ist aktuell';

  @override
  String get desktopCheckingForUpdates => 'Suche nach Updates…';

  @override
  String get desktopUpdatesDescription =>
      'Hodler prüft GitHub Releases auf Desktop-Updates.';

  @override
  String get updates => 'Updates';
}
