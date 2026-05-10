// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Hodler';

  @override
  String get login => 'Iniciar sesión';

  @override
  String get email => 'Correo electrónico';

  @override
  String get password => 'Contraseña';

  @override
  String get emailHint => 'ejemplo@mail.com';

  @override
  String get passwordHint => '********';

  @override
  String get createNewAccount => 'Crear nueva cuenta';

  @override
  String get validationErrorInvalid =>
      'Ups, me temo que esto no es suficiente..';

  @override
  String get passwordValidation =>
      'La contraseña debe tener al menos 6 caracteres';

  @override
  String get emailValidation =>
      'Por favor, introduce un correo electrónico válido';

  @override
  String get loading => 'Cargando...';

  @override
  String get settings => 'Configuración';

  @override
  String get personalInformation => 'Información personal';

  @override
  String get profileDetails => 'Detalles del perfil';

  @override
  String get security => 'Seguridad';

  @override
  String get changePassword => 'Cambiar contraseña';

  @override
  String get twoFactorAuth => 'Autenticación de dos factores';

  @override
  String get biometricLogin => 'Inicio de sesión biométrico';

  @override
  String get appPreferences => 'Preferencias de la aplicación';

  @override
  String get appearance => 'Apariencia';

  @override
  String get language => 'Idioma';

  @override
  String get displayCurrency => 'Moneda de visualización';

  @override
  String get supportAndLegal => 'Soporte y Legal';

  @override
  String get helpCenter => 'Centro de ayuda';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get appVersion => 'Versión de la aplicación';

  @override
  String get logout => 'Cerrar sesión';

  @override
  String get searchLanguages => 'Buscar idiomas';

  @override
  String get noLanguagesFound => 'No se encontraron idiomas';

  @override
  String get noCurrenciesFound => 'No se encontraron monedas';

  @override
  String get languageUpdated => 'Idioma actualizado correctamente';

  @override
  String get currencyUpdated => 'Moneda actualizada correctamente';

  @override
  String get failedToChangeDisplayCurrency =>
      'No se pudo cambiar la moneda de visualización';

  @override
  String get themeUpdated => 'Tema actualizado correctamente';

  @override
  String get profileUpdated => 'Perfil actualizado correctamente';

  @override
  String get passwordChanged => 'Contraseña cambiada correctamente';

  @override
  String error(String message) {
    return 'Error: $message';
  }

  @override
  String get settingsServiceNotAvailable =>
      'Servicio de configuración no disponible';

  @override
  String get portfolioValue => 'Valor del Portafolio';

  @override
  String get portfolioOverview => 'Resumen de la cartera';

  @override
  String get lastUpdated => 'Última actualización';

  @override
  String get today => 'Hoy';

  @override
  String get transactions => 'Transacciones';

  @override
  String get noTransactions => 'Sin transacciones';

  @override
  String get addTransaction => 'Agregar Transacción';

  @override
  String get updateTransaction => 'Actualizar transacción';

  @override
  String get deleteTransaction => 'Eliminar transacción';

  @override
  String get confirmDeletion => 'Confirmar eliminación';

  @override
  String get deleteTransactionConfirm =>
      '¿Está seguro de que desea eliminar esta transacción?';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get save => 'Guardar';

  @override
  String get edit => 'Editar';

  @override
  String get next => 'Siguiente';

  @override
  String get back => 'Atrás';

  @override
  String get connect => 'Conectar';

  @override
  String get disconnect => 'Desconectar';

  @override
  String get transactionDetails => 'Detalles de Transacción';

  @override
  String get fiatPrice => 'Precio Fiat';

  @override
  String get confirmDeleteTransaction =>
      '¿Estás seguro de que quieres eliminar esta transacción?';

  @override
  String get connectBitcoinWallet => 'Conectar Billetera Bitcoin';

  @override
  String get syncFromBitcoinWallet => 'Sincronizar desde billetera Bitcoin';

  @override
  String get importFromExchange => 'Importar desde exchange';

  @override
  String get selectExchangeHint =>
      'Selecciona un exchange para importar tus transacciones';

  @override
  String get noWalletsConnected => 'Aún no hay billeteras conectadas.';

  @override
  String get connectFirstWallet =>
      '¡Conecta tu primera billetera para comenzar!';

  @override
  String get noExchangesConnected => 'Aún no hay exchanges conectados.';

  @override
  String get disconnectWallet => 'Desconectar Billetera';

  @override
  String get disconnectExchange => 'Desconectar Exchange';

  @override
  String get copied => '¡Copiado!';

  @override
  String get addressCopied => '¡Dirección copiada!';

  @override
  String labelCopied(String label) {
    return '¡$label copiado!';
  }

  @override
  String get pleaseEnterAddressAndName =>
      'Por favor, introduce tanto la dirección como el nombre';

  @override
  String get tapToChooseAvatar => 'Toca para elegir un avatar de billetera';

  @override
  String get saveAvatar => 'Guardar Avatar';

  @override
  String get bitcoinPriceCatalog => 'Catálogo de precios de Bitcoin';

  @override
  String get waitingForPriceUpdates =>
      'Esperando actualizaciones de precios...';

  @override
  String get sort => 'Ordenar';

  @override
  String get remove => 'Eliminar';

  @override
  String get removeAllTransactions =>
      'Eliminar todas las transacciones de esta fuente';

  @override
  String get helpCenterComingSoon => 'Centro de ayuda - Próximamente';

  @override
  String get privacyPolicyComingSoon => 'Política de privacidad - Próximamente';

  @override
  String get twoFactorAuthComingSoon =>
      'Autenticación de dos factores - Próximamente';

  @override
  String get dark => 'Oscuro';

  @override
  String get light => 'Claro';

  @override
  String get system => 'Sistema';

  @override
  String get noTransactionsTitle => 'Sin transacciones';

  @override
  String get noTransactionsDescription =>
      'Aún no has agregado ninguna transacción. ¡Comienza agregándolas manualmente con el botón más de abajo o impórtalas automáticamente desde una billetera de criptomonedas o un exchange!';

  @override
  String get connectedWallets => 'Billeteras conectadas';

  @override
  String get connectedExchanges => 'Exchanges conectados';

  @override
  String get connectExchangeToSync =>
      '¡Conecta un exchange para sincronizar automáticamente tus transacciones!';

  @override
  String get exchangeConnectedSuccess => '¡Exchange conectado exitosamente!';

  @override
  String get dashboard => 'Panel';

  @override
  String get account => 'Cuenta';

  @override
  String get name => 'Nombre';

  @override
  String get balance => 'Saldo';

  @override
  String get pleaseEnterBothAddressAndName =>
      'Por favor ingresa tanto la dirección como el nombre';

  @override
  String get areYouSureDisconnectWallet =>
      '¿Estás seguro de que quieres desconectar esta billetera?';

  @override
  String connectedSince(String date) {
    return 'Conectado desde $date';
  }

  @override
  String get filter => 'Filtrar';

  @override
  String get sortBy => 'Ordenar por';

  @override
  String get date => 'Fecha';

  @override
  String get amount => 'Cantidad';

  @override
  String get type => 'Tipo';

  @override
  String get ascending => 'Ascendente';

  @override
  String get descending => 'Descendente';

  @override
  String get apply => 'Aplicar';

  @override
  String get reset => 'Restablecer';

  @override
  String get filterTransactions => 'Filtrar Transacciones';

  @override
  String get transactionType => 'Tipo de Transacción';

  @override
  String get buy => 'Comprar';

  @override
  String get sell => 'Vender';

  @override
  String get sent => 'Enviado';

  @override
  String get received => 'Recibido';

  @override
  String get all => 'Todas';

  @override
  String get dateRange => 'Rango de Fechas';

  @override
  String get from => 'Desde';

  @override
  String get to => 'Hasta';

  @override
  String get source => 'Fuente';

  @override
  String get wallet => 'Billetera';

  @override
  String get exchange => 'Exchange';

  @override
  String get manual => 'Manual';

  @override
  String get editTransaction => 'Editar Transacción';

  @override
  String get bitcoinAmount => 'Cantidad de Bitcoin';

  @override
  String get fiatAmount => 'Cantidad Fiat';

  @override
  String get fiatCurrency => 'Moneda Fiat';

  @override
  String get sourceType => 'Tipo de Fuente';

  @override
  String get walletName => 'Nombre de Billetera';

  @override
  String get walletAddress => 'Dirección de Billetera';

  @override
  String get exchangeName => 'Nombre del Exchange';

  @override
  String get transactionAdded => 'Transacción agregada exitosamente';

  @override
  String get transactionUpdated => 'Transacción actualizada exitosamente';

  @override
  String get transactionDeleted => 'Transacción eliminada exitosamente';

  @override
  String get pleaseSelectTransactionType =>
      'Por favor selecciona un tipo de transacción';

  @override
  String get pleaseEnterBitcoinAmount =>
      'Por favor ingresa la cantidad de Bitcoin';

  @override
  String get pleaseEnterFiatAmount => 'Por favor ingresa la cantidad fiat';

  @override
  String get pleaseSelectSourceType => 'Por favor selecciona el tipo de fuente';

  @override
  String get total => 'Total';

  @override
  String get details => 'Detalles';

  @override
  String get timestamp => 'Marca de tiempo';

  @override
  String get confirmDelete => 'Confirmar Eliminación';

  @override
  String get areYouSureDeleteTransaction =>
      '¿Estás seguro de que quieres eliminar esta transacción?';

  @override
  String get metrics => 'Métricas';

  @override
  String get overview => 'Resumen';

  @override
  String get totalValue => 'Valor Total';

  @override
  String get returnLabel => 'Retorno';

  @override
  String get roi => 'ROI';

  @override
  String get connectExchange => 'Conectar Exchange';

  @override
  String get connectWallet => 'Conectar Billetera';

  @override
  String get enterWalletAddress => 'Ingresar dirección de billetera';

  @override
  String get enterWalletName => 'Ingresar nombre de billetera';

  @override
  String get finish => 'Finalizar';

  @override
  String step(int current, int total) {
    return 'Paso $current de $total';
  }

  @override
  String get selectExchange => 'Seleccionar Exchange';

  @override
  String get enterApiKey => 'Ingresar clave API';

  @override
  String get enterApiKeyHint =>
      'Puedes encontrar tus claves API en la configuración de tu cuenta de intercambio.';

  @override
  String get apiKeyRequired => 'Clave API requerida';

  @override
  String get enterApiSecret => 'Ingresar secreto API';

  @override
  String get apiSecretRequired => 'Secreto API requerido';

  @override
  String get apiKey => 'Clave API';

  @override
  String get apiSecret => 'Secreto API';

  @override
  String get verifying => 'Verificando...';

  @override
  String get verified => 'Verificado';

  @override
  String get connectionFailed => 'Conexión fallida';

  @override
  String get retry => 'Reintentar';

  @override
  String get noData => 'No hay datos disponibles';

  @override
  String get refresh => 'Actualizar';

  @override
  String get search => 'Buscar';

  @override
  String get searchCurrencies => '...Buscar monedas';

  @override
  String get searchCurrenciesHint => 'Comienza a escribir para la moneda';

  @override
  String get optional => 'Opcional';

  @override
  String get fiatAmountRange => 'Rango de Monto Fiat';

  @override
  String get bitcoinAmountRange => 'Rango de Monto Bitcoin';

  @override
  String filterWithCount(int count) {
    return 'Filtrar ($count)';
  }

  @override
  String get netFiatSpent => 'Fiat Neto Gastado';

  @override
  String get noTransactionsMatchFilters =>
      'Ninguna transacción coincide con sus filtros';

  @override
  String get tryAdjustingFilters => 'Intente ajustar sus criterios de filtro';

  @override
  String get transactionSource => 'Fuente de Transacción';

  @override
  String get dateTime => 'Fecha y Hora';

  @override
  String get whenDidYouBuySell => '¿Cuándo compraste/vendiste?';

  @override
  String get howMuchBitcoin => '¿Cuánto bitcoin?';

  @override
  String get howMuchFiat => '¿Cuánto fiat?';

  @override
  String get walletNameOptional => 'Nombre de Billetera (Opcional)';

  @override
  String get connectedWalletOptional => 'Billetera Conectada (Opcional)';

  @override
  String get sortTransactions => 'Ordenar Transacciones';

  @override
  String get pleaseEnterValidNumber => 'Por favor ingrese un número válido';

  @override
  String get connected => 'Conectado';

  @override
  String get notSyncedYet => 'Aún no sincronizado';

  @override
  String get confirmDisconnectWallet =>
      '¿Está seguro de que desea desconectar esta billetera?';

  @override
  String get confirmDisconnectExchange =>
      '¿Está seguro de que desea desconectar este exchange?';

  @override
  String get removeAllTransactionsFromSource =>
      'Eliminar todas las transacciones de esta fuente';

  @override
  String get lastSynced => 'Última sincronización';

  @override
  String get chooseExchange => 'Elegir exchange';

  @override
  String get enterApiKeys => 'Introducir claves API';

  @override
  String get choose => 'Elegir';

  @override
  String get configure => 'Configurar';

  @override
  String get enterAddressAndName => 'Introduce dirección y nombre';

  @override
  String get walletDetails => 'Detalles de la billetera';

  @override
  String get recentTransactions => 'Transacciones recientes';

  @override
  String get address => 'Dirección';

  @override
  String get copyAddress => 'Copiar dirección';

  @override
  String get timePeriod => 'Periodo de tiempo';

  @override
  String get selectDateRange => 'Seleccionar rango de fechas';

  @override
  String get resetFilters => 'Restablecer filtros';

  @override
  String get chain => 'Cadena';

  @override
  String get status => 'Estado';

  @override
  String get transactionHash => 'Hash de la transacción';

  @override
  String get pricePerCoin => 'Precio por moneda';

  @override
  String get fee => 'Comisión';

  @override
  String get noFee => 'Sin comisión';

  @override
  String get marketPrice => 'Precio de mercado';

  @override
  String get currency => 'Moneda';

  @override
  String get transactionId => 'ID de la transacción';

  @override
  String get selectServer => 'Seleccionar servidor';

  @override
  String get selectServerSubtitle =>
      'Ingresa la dirección de tu servidor Hodler para conectarte.';

  @override
  String get serverAddress => 'Dirección del servidor';

  @override
  String get serverAddressHint => 'https://your-server.com';

  @override
  String get changeServer => 'Cambiar servidor';

  @override
  String get serverUrlValidationRequired =>
      'La dirección del servidor es obligatoria.';

  @override
  String get serverUrlValidationInvalid =>
      'Ingresa una URL válida que comience con http:// o https://.';

  @override
  String get dataManagement => 'Data Management';

  @override
  String get taxExemptionPeriod => 'Período de exención fiscal';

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
