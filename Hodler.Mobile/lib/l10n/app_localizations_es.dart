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
  String get registrationClosedHint =>
      'El registro está cerrado en esta instancia. Pide una cuenta a su propietario.';

  @override
  String get validationErrorInvalid =>
      'Ups, me temo que esto no es suficiente..';

  @override
  String get passwordValidation =>
      'La contraseña debe tener al menos 6 caracteres';

  @override
  String get passwordPolicyRequirements =>
      'Usa al menos 8 caracteres, incluyendo una mayúscula, una minúscula, un número y un símbolo.';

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
  String get biometricLoginDescription =>
      'Desbloquea la app con tu huella o tu rostro.';

  @override
  String get biometricLoginUnavailable =>
      'El inicio de sesión biométrico no está disponible en este dispositivo.';

  @override
  String get biometricLoginEnableReason =>
      'Confirma tu identidad para activar el inicio de sesión biométrico';

  @override
  String get biometricLoginEnabled => 'Inicio de sesión biométrico activado';

  @override
  String get biometricLoginDisabled =>
      'Inicio de sesión biométrico desactivado';

  @override
  String get biometricLoginFailed =>
      'La autenticación biométrica falló. Inténtalo de nuevo.';

  @override
  String get biometricUnlockTitle => 'Desbloquear Hodler';

  @override
  String get biometricUnlockReason =>
      'Verifica tu identidad para acceder a tu cartera';

  @override
  String get biometricUnlockButton => 'Desbloquear con biometría';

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
  String get openLandingPage => 'Abrir la página de inicio';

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
  String get editNote => 'Editar nota';

  @override
  String get editWallet => 'Editar cartera';

  @override
  String get notes => 'Notas';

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
  String get connectedExchange => 'Exchange conectado';

  @override
  String get active => 'Activo';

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
  String get savingTransaction => 'Guardando…';

  @override
  String get optionalNotesHint => 'Notas opcionales…';

  @override
  String get transactionSaveSlow =>
      'El servidor está tardando más de lo habitual. Espera un momento.';

  @override
  String get transactionSaveTimedOut =>
      'El servidor no confirmó a tiempo. Es posible que la transacción no se haya guardado; revisa el libro antes de volver a añadirla.';

  @override
  String get transactionSaveFailed =>
      'No se pudo guardar la transacción. Tus datos siguen aquí; inténtalo de nuevo.';

  @override
  String get transactionUpdated => 'Transacción actualizada exitosamente';

  @override
  String get transactionDeleted => 'Transacción eliminada exitosamente';

  @override
  String get exportTransactions => 'Exportar';

  @override
  String get transactionsExportSuccess =>
      'Transacciones exportadas correctamente';

  @override
  String get transactionsExportError => 'Error al exportar las transacciones';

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
  String get enterPassphrase => 'Introduce la frase de contraseña o el memo';

  @override
  String get passphraseRequired => 'La frase de contraseña es obligatoria';

  @override
  String get passphrase => 'Frase de contraseña';

  @override
  String get verifying => 'Verificando...';

  @override
  String get verified => 'Verificado';

  @override
  String get connectionFailed => 'Conexión fallida';

  @override
  String get weekly => 'semanal';

  @override
  String get yearly => 'anual';

  @override
  String get monthly => 'mensual';

  @override
  String get january => 'enero';

  @override
  String get february => 'febrero';

  @override
  String get march => 'marzo';

  @override
  String get april => 'abril';

  @override
  String get may => 'mayo';

  @override
  String get june => 'junio';

  @override
  String get july => 'julio';

  @override
  String get august => 'agosto';

  @override
  String get september => 'septiembre';

  @override
  String get october => 'octubre';

  @override
  String get november => 'noviembre';

  @override
  String get december => 'diciembre';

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
  String get exchangeNotSupported => 'No compatible con Hodler';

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
  String get treatTransactionsAsInvestments =>
      'Tratar las transacciones como inversiones';

  @override
  String get treatTransactionsAsInvestmentsInfo =>
      'Las transacciones entrantes cuentan como compras y las salientes como ventas, por lo que la actividad de esta billetera se incluye en el valor y el rendimiento de la cartera.';

  @override
  String get walletDetails => 'Detalles de la billetera';

  @override
  String get recentTransactions => 'Transacciones recientes';

  @override
  String get address => 'Dirección';

  @override
  String get copy => 'Copiar';

  @override
  String get explore => 'Explorar';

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
  String get dataManagement => 'Gestión de datos';

  @override
  String get taxExemptionPeriod => 'Período de exención fiscal';

  @override
  String get taxExemptionAlwaysTaxable => 'Siempre sujeto a impuestos';

  @override
  String get taxExemptionPeriodDescription =>
      'Elige cuánto tiempo debes mantener Bitcoin antes de venderlo libre de impuestos. Selecciona «Siempre sujeto a impuestos» si las ganancias en tu país nunca están exentas, 0 para no exigir un período mínimo, o un número de años.';

  @override
  String taxExemptionPeriodYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count años',
      one: '1 año',
      zero: 'Sin mínimo',
    );
    return '$_temp0';
  }

  @override
  String get taxExemptionPeriodUpdated =>
      'Período de exención fiscal actualizado';

  @override
  String get failedToChangeTaxExemptionPeriod =>
      'No se pudo cambiar el período de exención fiscal. Inténtalo de nuevo.';

  @override
  String get backupPortfolio => 'Respaldar portafolio';

  @override
  String get backupPortfolioInfo =>
      'Guarda una copia de los datos de tu portafolio como archivo JSON';

  @override
  String get restorePortfolio => 'Restaurar portafolio';

  @override
  String get restorePortfolioInfo =>
      'Restaura tu portafolio desde un archivo de respaldo guardado previamente';

  @override
  String get restoreFromBackup => 'Restaurar desde un respaldo';

  @override
  String get portfolioBackupSuccess =>
      'Respaldo del portafolio guardado correctamente';

  @override
  String get portfolioRestoreSuccess => 'Portafolio restaurado correctamente';

  @override
  String get portfolioBackupError => 'Error al respaldar el portafolio';

  @override
  String get backupWithoutEncryptionTitle => '¿Exportar sin cifrar?';

  @override
  String get backupWithoutEncryptionBody =>
      'El archivo contendrá todo tu historial de transacciones en texto plano. Cualquiera que lo abra podrá leerlo. ¿Continuar?';

  @override
  String get backupWithoutEncryptionConfirm => 'Exportar sin cifrar';

  @override
  String get portfolioRestoreError => 'Error al restaurar el portafolio';

  @override
  String get encryptionKey => 'Clave de cifrado';

  @override
  String get encryptionKeyHint => 'Opcional: úsala si tu respaldo está cifrado';

  @override
  String get selectBackupFile => 'Seleccionar archivo de respaldo';

  @override
  String get backupFileName => 'portfolio-backup.json';

  @override
  String get failedToLoadProfile => 'No se pudo cargar el perfil';

  @override
  String get failedToUpdateProfile => 'No se pudo actualizar el perfil';

  @override
  String get failedToChangePassword => 'No se pudo cambiar la contraseña';

  @override
  String get failedToUploadAvatar => 'No se pudo subir el avatar';

  @override
  String get currentPassword => 'Contraseña actual';

  @override
  String get newPassword => 'Nueva contraseña';

  @override
  String get confirmNewPassword => 'Confirmar nueva contraseña';

  @override
  String get displayName => 'Nombre para mostrar';

  @override
  String get changeAvatar => 'Cambiar avatar';

  @override
  String get connectWalletOrExchange =>
      'Conecta una billetera o un exchange para comenzar a seguir tu portafolio';

  @override
  String get helpAboutTitle => 'Acerca de Hodler';

  @override
  String get helpAboutBody =>
      'Hodler es un rastreador de portafolio de Bitcoin centrado en la privacidad que te ayuda a monitorear tus inversiones entre billeteras y exchanges. Sigue tus BTC, calcula ganancias y pérdidas, y mantén el control de tu portafolio.';

  @override
  String get helpCenterIntro =>
      'Respuestas a las preguntas más frecuentes sobre Hodler, monederos, exchanges y tu cartera. Si no encuentras lo que buscas, abre un issue en GitHub.';

  @override
  String get helpWalletsTitle => 'Conectar billeteras';

  @override
  String get helpWalletsBody =>
      'Para conectar una billetera de Bitcoin:\n1. Toca el botón + en el panel\n2. Selecciona Billetera\n3. Elige una billetera física o de software y sigue las instrucciones, o pega tu dirección Bitcoin manualmente\n4. Asigna un nombre y elige un avatar\nEl saldo y las transacciones se sincronizarán automáticamente.';

  @override
  String get helpExchangesTitle => 'Conectar exchanges';

  @override
  String get helpExchangesBody =>
      'Para conectar un exchange de criptomonedas:\n1. Toca el botón + en el panel\n2. Selecciona Exchange\n3. Elige tu exchange de la lista\n4. Ingresa tu clave API y secreto\nTus transacciones del exchange se sincronizarán automáticamente.';

  @override
  String get helpDashboardTitle => 'Entender el panel';

  @override
  String get helpDashboardBody =>
      'El panel te da una vista completa de tu portafolio de Bitcoin:\nValor del portafolio: valor total de tus BTC\nP/L: ganancia o pérdida en el período seleccionado\nGráfico: visualiza el valor del portafolio en el tiempo\nMétricas: estadísticas clave como BTC total, precio promedio y monto neto invertido\nRendimiento anual: gráfico de ganancias y pérdidas por año';

  @override
  String get helpTransactionsTitle => 'Transacciones';

  @override
  String get helpTransactionsBody =>
      'Consulta todas tus transacciones de Bitcoin en la página de Transacciones. Puedes filtrar por tipo, rango de fechas, monto y fuente. Ordena por fecha o monto. Agrega transacciones manuales. Desliza para eliminar o editar.';

  @override
  String get helpPrivacyTitle => 'Privacidad y seguridad';

  @override
  String get helpPrivacyBody =>
      'Hodler se toma tu privacidad en serio:\nTus claves API se almacenan de forma segura y cifrada\nTodos los datos se transmiten por HTTPS\nNo rastreamos ni compartimos los datos de tu portafolio\nMantienes control total de tus fondos: Hodler es de solo lectura';

  @override
  String get helpSupportTitle => '¿Necesitas más ayuda?';

  @override
  String get helpSupportBody =>
      'Para soporte adicional, contáctanos en GitHub.';

  @override
  String get privacyLastUpdated => 'Última actualización: noviembre de 2026';

  @override
  String get privacyIntro =>
      'Hodler está comprometido con la protección de tu privacidad. Esta Política de privacidad explica cómo recopilamos, usamos y protegemos tu información.';

  @override
  String get privacyCollectTitle => 'Información que recopilamos';

  @override
  String get privacyCollectBody =>
      'Recopilamos solo la información mínima necesaria:\nInformación de cuenta: correo y contraseña para autenticación\nDatos del portafolio: direcciones de Bitcoin, historial de transacciones y claves API de exchanges\nPreferencias: moneda de visualización, tema y selección de idioma\nNO recopilamos información de identificación personal, ubicación, identificadores del dispositivo ni analíticas de uso.';

  @override
  String get privacyUseTitle => 'Cómo usamos tu información';

  @override
  String get privacyUseBody =>
      'Tu información se usa únicamente para proporcionar seguimiento y visualización del portafolio, sincronizar datos de transacciones de exchanges conectados y personalizar tu experiencia en la app. Nunca vendemos, comercializamos ni compartimos tu información personal con terceros.';

  @override
  String get privacySecurityTitle => 'Almacenamiento y seguridad de datos';

  @override
  String get privacySecurityBody =>
      'Implementamos medidas de seguridad estándar de la industria, incluyendo cifrado de extremo a extremo para datos sensibles en tránsito, almacenamiento cifrado para claves API y secretos, autenticación segura con tokens JWT y auditorías de seguridad periódicas.';

  @override
  String get privacyThirdPartyTitle => 'Servicios de terceros';

  @override
  String get privacyThirdPartyBody =>
      'Hodler se integra con exchanges de criptomonedas de terceros solo cuando tú lo solicitas. Cada integración requiere autorización explícita mediante claves API. Solo tenemos acceso de solo lectura a tus datos de transacciones.';

  @override
  String get privacyExternalTitle => 'Enlaces externos y soporte';

  @override
  String get privacyExternalBody =>
      'Hodler contiene enlaces a sitios web externos, incluido el repositorio de GitHub del proyecto y la plataforma Buy Me a Coffee. Al abrir uno de estos enlaces, abandonas Hodler y se aplica la política de privacidad del proveedor correspondiente. Hodler no transmite datos personales a estos proveedores; tu navegador o dispositivo se conecta directamente a ellos. No tenemos control sobre el contenido ni el tratamiento de datos de estos sitios de terceros.';

  @override
  String get privacyRightsTitle => 'Tus derechos';

  @override
  String get privacyRightsBody =>
      'Bajo el RGPD y leyes de privacidad aplicables, tienes derecho a acceder, corregir o eliminar tus datos personales, exportar tus datos y oponerte al procesamiento de datos. Para ejercer estos derechos, contáctanos a través de nuestro repositorio de GitHub.';

  @override
  String get privacyChangesTitle => 'Cambios en esta política';

  @override
  String get privacyChangesBody =>
      'Podemos actualizar esta Política de privacidad ocasionalmente. Te notificaremos cualquier cambio publicando la nueva política en la app. El uso continuado de Hodler después de los cambios constituye tu aceptación.';

  @override
  String get privacyContactTitle => 'Contacto';

  @override
  String get privacyContactBody =>
      'Para preguntas sobre esta Política de privacidad, abre un issue en nuestro repositorio de GitHub.';

  @override
  String get currentPasswordHint => 'Ingresa la contraseña actual';

  @override
  String get newPasswordHint => 'Ingresa la nueva contraseña';

  @override
  String get confirmNewPasswordHint => 'Confirma la nueva contraseña';

  @override
  String get pleaseEnterCurrentPassword =>
      'Por favor, ingresa tu contraseña actual';

  @override
  String get pleaseEnterNewPassword =>
      'Por favor, ingresa una nueva contraseña';

  @override
  String get passwordAtLeast8Characters =>
      'La contraseña debe tener al menos 8 caracteres';

  @override
  String get pleaseConfirmNewPassword =>
      'Por favor, confirma tu nueva contraseña';

  @override
  String get passwordsDoNotMatch => 'Las contraseñas no coinciden';

  @override
  String get enterDisplayName => 'Ingresa tu nombre para mostrar';

  @override
  String get pleaseEnterDisplayName =>
      'Por favor, ingresa un nombre para mostrar';

  @override
  String get avatarUploadComingSoon =>
      'La carga de avatar estará disponible pronto';

  @override
  String get yearlyPerformance => 'Rendimiento anual';

  @override
  String get netGainsLossesPerYear => 'Ganancias/pérdidas netas por año';

  @override
  String get portfolioTitle => 'Portafolio';

  @override
  String get online => 'En línea';

  @override
  String get offline => 'Sin conexión';

  @override
  String get live => 'En vivo';

  @override
  String get totalBitcoin => 'Bitcoin total';

  @override
  String get totalPL => 'P/L total';

  @override
  String get btcPrice => 'Precio de BTC';

  @override
  String get avgCost => 'Coste medio';

  @override
  String get netInvested => 'Inversión neta';

  @override
  String get taxFreeAmount => 'Importe libre de impuestos';

  @override
  String get totalBitcoinTooltip =>
      'Los BTC adquiridos mediante compras, menos los BTC vendidos. Las transacciones de monedero solo cuentan si ese monedero está marcado como inversión.';

  @override
  String get totalPlTooltip =>
      'Valor actual del portafolio menos el importe neto invertido. El porcentaje es el rendimiento relativo a lo invertido neto.';

  @override
  String get btcPriceTooltip =>
      'El precio de mercado actual de 1 BTC en tu moneda de visualización.';

  @override
  String get avgCostTooltip =>
      'Tu coste medio ponderado: inversión neta dividida entre los BTC que aún tienes. Es tu precio de equilibrio.';

  @override
  String get netInvestedTooltip =>
      'Fiat gastado en compras menos el fiat recibido por ventas.';

  @override
  String get taxFreeAmountTooltip =>
      'El importe en fiat que podrías retirar hoy libre de impuestos vendiendo los BTC que has mantenido más tiempo que tu periodo de exención fiscal.';

  @override
  String get netBtcTooltip =>
      'BTC neto adquirido mediante compras y ventas. Las transferencias de monedero solo cuentan si ese monedero está marcado como inversión.';

  @override
  String get netFiatTooltip => 'Fiat neto invertido: compras menos ventas.';

  @override
  String get portfolioValueTooltip =>
      'El valor de mercado de tus BTC al precio actual.';

  @override
  String get gain => 'Ganancia';

  @override
  String get loss => 'Pérdida';

  @override
  String get viewLedger => 'Ver libro';

  @override
  String get browseLedgerDescription =>
      'Consulta el libro completo de compras, ventas y transferencias en todas las fuentes.';

  @override
  String yearPerformanceTitle(int year) {
    return 'Rendimiento del año $year';
  }

  @override
  String get netGain => 'Ganancia neta';

  @override
  String get netLoss => 'Pérdida neta';

  @override
  String get fiscalYear => 'Año fiscal';

  @override
  String get portfolioValueMonthly => 'Valor del portafolio · mensual';

  @override
  String get chartMonthlySubtitle =>
      'Equivalente al precio de cierre de 12 meses en ';

  @override
  String transactionsInYear(Object year) {
    return 'Transacciones en $year';
  }

  @override
  String get transactionsInYearSubtitle =>
      'Todas las compras, ventas y transferencias registradas en este año fiscal.';

  @override
  String get fiatPriceLabel => 'Precio fiat:';

  @override
  String get synced => 'Sincronizado';

  @override
  String get syncing => 'Sincronizando';

  @override
  String get syncFailed => 'Sincronización fallida';

  @override
  String get invalidWalletAddress => 'Dirección de cartera no válida';

  @override
  String get retrySync => 'Reintentar sincronización';

  @override
  String get syncFailedGeneric =>
      'No se pudo sincronizar la cartera. Comprueba la conexión con el servidor Esplora/mempool e inténtalo de nuevo.';

  @override
  String get syncFailedProvider =>
      'Hodler no pudo sincronizar esta cartera. Comprueba que la dirección sea válida y que el servidor Esplora/mempool esté disponible, e inténtalo de nuevo.';

  @override
  String get syncFailedInvalidAddress =>
      'Esta no es una dirección de Bitcoin válida. Elimina esta cartera y vuelve a conectarla con la dirección correcta.';

  @override
  String get syncFailedHistoryMismatch =>
      'Las transacciones importadas no coinciden con el saldo de la cartera. Vuelve a intentar la sincronización.';

  @override
  String get retryRequestFailed =>
      'No se pudo iniciar otro intento de sincronización. Inténtalo de nuevo en un momento.';

  @override
  String get watchOnly => 'Solo observación';

  @override
  String get publicAddress => 'Dirección pública';

  @override
  String get publicAddresses => 'Direcciones públicas';

  @override
  String addressesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count direcciones',
      one: '1 dirección',
    );
    return '$_temp0';
  }

  @override
  String get showAllAddresses => 'Mostrar todas las direcciones';

  @override
  String get primaryAddress => 'Principal';

  @override
  String get noAddresses => 'No hay ninguna dirección';

  @override
  String get showQrCode => 'Mostrar código QR';

  @override
  String get network_label => 'Red';

  @override
  String get derivation => 'Derivación';

  @override
  String get recentActivity => 'Actividad reciente';

  @override
  String get ledger => 'Libro mayor';

  @override
  String get transactionLedgerDescription =>
      'Un registro consolidado de cada compra, venta y movimiento en cadena a través de sus fuentes conectadas.';

  @override
  String get netBtc => 'BTC neto';

  @override
  String get netFiat => 'Fiat neto';

  @override
  String get searchTransactionsHint => 'Buscar ID, fuente, hash...';

  @override
  String get transactionColumn => 'Transacción';

  @override
  String get valueColumn => 'Valor';

  @override
  String showingTransactionsCount(int count, int total) {
    return 'Mostrando $count de $total transacciones';
  }

  @override
  String get statusOK => 'OK';

  @override
  String get totalProceeds => 'Ingresos totales';

  @override
  String get totalCost => 'Costo total';

  @override
  String get netMoved => 'Neto movido';

  @override
  String get unitPrice => 'Precio unitario';

  @override
  String get onChain => 'En cadena';

  @override
  String get txHash => 'Hash de tx';

  @override
  String get copiedToClipboard => 'Copiado al portapapeles';

  @override
  String get viewOnExplorer => 'Ver en explorador';

  @override
  String get verifiedAgainstSourceLedger => 'Verificado contra el libro fuente';

  @override
  String get closeAction => 'Cerrar';

  @override
  String get newest => 'Más reciente';

  @override
  String get oldest => 'Más antiguo';

  @override
  String get highAmount => 'Más alto';

  @override
  String get lowAmount => 'Más bajo';

  @override
  String get amountSection => 'Cantidad';

  @override
  String get openIssueOnGithub => 'Abrir un issue en GitHub';

  @override
  String get communityAndSupport => 'Comunidad y soporte';

  @override
  String get githubStarTitle => 'Da una estrella a Hodler en GitHub';

  @override
  String get githubStarSubtitle =>
      'Hodler es gratuito y de código abierto. Una estrella ayuda a que otros descubran el proyecto y motiva su desarrollo continuo.';

  @override
  String get githubStarButton => 'Dar una estrella en GitHub';

  @override
  String get donateTitle => 'Apoya a Hodler';

  @override
  String get donateSubtitle =>
      'Si Hodler te ayuda a seguir tu cartera, puedes dar las gracias de la forma que prefieras.';

  @override
  String get donationLegalNote =>
      'Apoyo voluntario. No es una donación desgravable y no da derecho a bienes ni servicios. Hodler sigue siendo gratuito y plenamente funcional sin apoyo. Los botones de café, Ko-fi, Patreon y Liberapay abren buymeacoffee.com (Buy Me a Coffee, EE. UU.), ko-fi.com (Ko-fi), patreon.com (Patreon) o liberapay.com (Liberapay) en tu navegador, donde se aplican la política de privacidad y los términos de ese proveedor. El botón de Bitcoin muestra la dirección on-chain de esta instancia en un diálogo; Hodler no procesa el pago.';

  @override
  String get externalLinkOpenFailed =>
      'No se pudo abrir el enlace. Inténtalo de nuevo.';

  @override
  String get genericErrorMessage => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get serverUrlHint =>
      'Los servidores autoalojados pueden usar http:// en tu red local. Las direcciones públicas deberían usar https://.';

  @override
  String get close => 'Cerrar';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get syncTransactions => 'Sincronizar transacciones';

  @override
  String get selectDate => 'Seleccionar fecha';

  @override
  String get pasteAddress => 'Pegar dirección';

  @override
  String get avatarColorOption => 'Color del avatar';

  @override
  String get avatarIconOption => 'Icono del avatar';

  @override
  String get useWalletLogo => 'Usar el logo de la cartera';

  @override
  String get discardChangesTitle => '¿Descartar cambios?';

  @override
  String get discard => 'Descartar';

  @override
  String get selectWalletHint =>
      'Elige cómo quieres conectar tu billetera de Bitcoin.';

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
  String get walletMethodBitbox => 'Descriptor desde la app de BitBox';

  @override
  String get walletMethodColdcard => 'Descriptor desde el dispositivo';

  @override
  String get walletMethodCoordinator => 'xpub mediante un coordinador';

  @override
  String get walletMethodKeystone => 'xpub por QR o microSD';

  @override
  String get walletMethodLiana => 'Archivo de descriptor Miniscript';

  @override
  String get walletMethodManual => 'Pega una dirección de recepción';

  @override
  String get walletTypeManual => 'Entrada manual';

  @override
  String get enterAddressManually =>
      'Introduce la dirección de la billetera manualmente';

  @override
  String get walletManualHint =>
      'Copia la dirección de recepción desde la app de la billetera y pégala abajo.';

  @override
  String get bitboxDefaultWalletName => 'BitBox Wallet';

  @override
  String get walletDescriptorLabel => 'Descriptor (wpkh) o xpub';

  @override
  String get walletDescriptorHint =>
      'Pega el descriptor o xpub de esta cartera';

  @override
  String get walletDescriptorHelper =>
      'Usa el descriptor Native SegWit (empieza por wpkh) o la clave pública extendida. Solo lectura: Hodler lee saldos, no puede gastar.';

  @override
  String get walletInstructionsTitle => 'Dónde encontrarlo';

  @override
  String get bitboxInstructions =>
      'En la app de BitBox, selecciona tu cuenta de Bitcoin, abre Account info → View account details y copia el Descriptor (wpkh) o la Extended public key. Esta clave de solo lectura permite a Hodler leer saldos y direcciones sin el dispositivo; no puede gastar fondos.';

  @override
  String get coldcardInstructions =>
      'En el dispositivo, abre Advanced/Tools → Export Wallet → Descriptor, elige tu cuenta y Segwit P2WPKH, y exporta a tarjeta SD, disco virtual o QR. Pega la cadena wpkh() completa, con su checksum.';

  @override
  String get ledgerInstructions =>
      'Ledger solo exporta el xpub de la cuenta. Conéctalo a un coordinador como Sparrow, Specter o Entropy Lab, exporta el xpub en m/84\'/0\'/0\' y apruébalo en el dispositivo. Pega el descriptor que construya el coordinador o el xpub.';

  @override
  String get trezorInstructions =>
      'Conecta el Trezor a un coordinador como Sparrow o Specter para exportar el xpub en m/84\'/0\'/0\', o ejecuta trezorctl btc get-descriptor -t wpkh -n 0. Pega el descriptor o el xpub y confirma la exportación en el dispositivo.';

  @override
  String get keystoneInstructions =>
      'En el Keystone, abre Receive BTC → […] → Export xPub para ver el xpub como QR, o expórtalo a microSD. Pega el xpub o el descriptor wpkh() que construya un coordinador como Sparrow, Specter o Nunchuk.';

  @override
  String get lianaInstructions =>
      'En Liana, abre Settings → Wallet → Export descriptor y guarda el archivo. Pega su contenido. Las carteras Liana con ruta de recuperación exportan Miniscript; importa el descriptor wpkh() de una cartera de una sola clave.';

  @override
  String get changeWallet => 'Cambiar billetera';

  @override
  String get netOfBuysAndTransfers => 'Neto de compras y transferencias';

  @override
  String get aes256Encrypted => 'Cifrado con AES-256';

  @override
  String get backToLogin => 'Volver al inicio de sesión';

  @override
  String get twoFactorRequiredTitle => 'Autenticación de dos factores';

  @override
  String get twoFactorRequiredDescription =>
      'Ingresa el código de 6 dígitos de tu app de autenticación para terminar de iniciar sesión.';

  @override
  String get twoFactorEnterCode => 'Código de autenticación';

  @override
  String get twoFactorRecoveryCode => 'Código de recuperación';

  @override
  String get twoFactorVerify => 'Verificar';

  @override
  String get twoFactorUseRecoveryCode => 'Usar un código de recuperación';

  @override
  String get twoFactorUseTotpCode =>
      'Usar un código de la app de autenticación';

  @override
  String get twoFactorInvalidCode =>
      'Ese código no es válido. Inténtalo de nuevo.';

  @override
  String get twoFactorChallengeExpired =>
      'La sesión de verificación ha caducado. Inicia sesión de nuevo.';

  @override
  String get twoFactorTooManyAttempts =>
      'Demasiados intentos. Espera un momento e inténtalo de nuevo.';

  @override
  String get twoFactorDisabled =>
      'La autenticación de dos factores está desactivada';

  @override
  String get twoFactorNotEnabledDescription =>
      'Protege tu cuenta con una app de autenticación. También recibirás códigos de recuperación de un solo uso.';

  @override
  String get twoFactorSetUp => 'Configurar app de autenticación';

  @override
  String get twoFactorSetupTitle => 'Configura tu app de autenticación';

  @override
  String get twoFactorSetupDescription =>
      'Escanea el código QR con tu app de autenticación y luego ingresa el código de 6 dígitos que muestra.';

  @override
  String get twoFactorScanQr =>
      'Escanea este código QR con tu app de autenticación.';

  @override
  String get twoFactorManualKey =>
      '¿No puedes escanear? Ingresa esta clave manualmente:';

  @override
  String get twoFactorCopyKey => 'Copiar clave';

  @override
  String get twoFactorConfirmCode => 'Código de 6 dígitos';

  @override
  String get twoFactorEnable => 'Activar la autenticación de dos factores';

  @override
  String get twoFactorRecoveryCodesTitle =>
      'Guarda tus códigos de recuperación';

  @override
  String get twoFactorRegenerateRecoveryCodes =>
      'Regenerar códigos de recuperación';

  @override
  String get twoFactorRecoveryCodesWarning =>
      'Cada uno de estos códigos se puede usar una vez para iniciar sesión si pierdes acceso a tu app de autenticación.';

  @override
  String get twoFactorCopyAll => 'Copiar todos los códigos';

  @override
  String get twoFactorRecoveryCodesShownOnce =>
      'Estos códigos se muestran solo una vez. Guárdalos en un lugar seguro.';

  @override
  String get twoFactorDone => 'Listo';

  @override
  String get twoFactorEnabled =>
      'La autenticación de dos factores está activada';

  @override
  String get twoFactorEnabledDescription =>
      'Se te pedirá un código de tu app de autenticación al iniciar sesión.';

  @override
  String get twoFactorRecoveryCodesRemaining =>
      'Códigos de recuperación restantes';

  @override
  String get twoFactorDisableTitle =>
      'Desactivar la autenticación de dos factores';

  @override
  String get twoFactorDisableConfirm => 'Desactivar';

  @override
  String get twoFactorDisableDialogDescription =>
      'A partir de ahora iniciarás sesión solo con tu contraseña. Confirma tu contraseña y el código de 6 dígitos actual de tu app de autenticación.';

  @override
  String get twoFactorPasswordToDisable => 'Contraseña';

  @override
  String get twoFactorCodeToDisable => 'Código de autenticación';

  @override
  String get twoFactorRegenerateDialogDescription =>
      'Ingresa un código de autenticación o de recuperación actual para sustituir tus códigos de recuperación.';

  @override
  String get twoFactorCurrentCode => 'Código actual';

  @override
  String get twoFactorSetupFailed =>
      'No se pudo iniciar la configuración de dos factores. Inténtalo de nuevo.';

  @override
  String get twoFactorEnableFailed =>
      'No se pudo activar la autenticación de dos factores. Inténtalo de nuevo.';

  @override
  String get twoFactorDisableFailed =>
      'No se pudo desactivar la autenticación de dos factores. Inténtalo de nuevo.';

  @override
  String get twoFactorRecoveryCodesFailed =>
      'No se pudieron actualizar los códigos de recuperación. Inténtalo de nuevo.';

  @override
  String get twoFactorInvalidPassword => 'Esa contraseña no es correcta.';

  @override
  String get authInvalidCredentials =>
      'Correo electrónico o contraseña no válidos.';

  @override
  String get authLoginFailed =>
      'No se pudo iniciar sesión. Comprueba tus credenciales e inténtalo de nuevo.';

  @override
  String get authRegistrationFailed =>
      'No se pudo completar el registro. Inténtalo de nuevo.';

  @override
  String get authTwoFactorStartFailed =>
      'No se pudo iniciar la autenticación de dos factores. Inténtalo de nuevo.';

  @override
  String get authUnexpectedError =>
      'Se produjo un error inesperado. Inténtalo de nuevo.';

  @override
  String get authRequestTimeout =>
      'Se agotó el tiempo de espera de la solicitud. Comprueba tu conexión a internet e inténtalo de nuevo.';

  @override
  String get authServerUnreachable =>
      'No se puede conectar con el servidor. Comprueba tu conexión a internet o la dirección del servidor e inténtalo de nuevo.';

  @override
  String get authServerUnavailable =>
      'El servidor no está disponible temporalmente. Inténtalo de nuevo más tarde.';

  @override
  String get authResourceNotFound =>
      'No se encontró el recurso. Inténtalo de nuevo más tarde.';

  @override
  String get authRequestCancelled =>
      'Se canceló la solicitud. Inténtalo de nuevo.';

  @override
  String get authTooManyAttempts =>
      'Demasiados intentos. Espera un momento e inténtalo de nuevo.';

  @override
  String get authUserCreated => '¡Usuario registrado correctamente!';

  @override
  String get hideValues => 'Ocultar valores';

  @override
  String get showValues => 'Mostrar valores';

  @override
  String get valuesHidden => 'Valores ocultos';

  @override
  String get landingNavProduct => 'Producto';

  @override
  String get landingNavPrivacy => 'Privacidad';

  @override
  String get landingNavIntegrations => 'Integraciones';

  @override
  String get landingNavFaq => 'Preguntas';

  @override
  String get landingOpenApp => 'Abrir Hodler';

  @override
  String get landingOpenAppShort => 'Abrir app';

  @override
  String get landingViewGithub => 'Ver en GitHub';

  @override
  String get landingHeroTitleLead => 'Tu Bitcoin.';

  @override
  String get landingHeroTitleAccent => 'En perspectiva.';

  @override
  String get landingHeroBody =>
      'Gestiona todas tus carteras y exchanges en un único portafolio privado. Mira lo que tienes, lo que costó y lo que podrías vender sin impuestos, sin entregar tus cifras a un proveedor.';

  @override
  String get landingTrustSelfHosted => 'Autoalojable';

  @override
  String get landingTrustWatchOnly => 'Solo lectura';

  @override
  String get landingTrustOpenSource => 'Código abierto';

  @override
  String get landingIllustrative =>
      'Datos ilustrativos: los reales los aporta tu servidor.';

  @override
  String get landingWallets => 'Carteras';

  @override
  String get landingIntegrationsTitle =>
      'Tus carteras y exchanges, en un solo sitio.';

  @override
  String get landingIntegrationsBody =>
      'Conecta carteras en modo solo lectura, añade cualquier dirección Bitcoin o vincula una cuenta de exchange con claves API de solo lectura. Hodler nunca pide una frase semilla, una clave privada ni una firma.';

  @override
  String get landingIntegrationsPrev => 'Integraciones anteriores';

  @override
  String get landingIntegrationsNext => 'Siguientes integraciones';

  @override
  String get landingAnyAddress => 'Cualquier dirección Bitcoin';

  @override
  String get landingHowConnectionsWork => 'Cómo funcionan las conexiones';

  @override
  String get landingFeaturesTitle => 'Más claridad en cada paso.';

  @override
  String get landingFeature1Title => 'Cada sat. Una imagen clara.';

  @override
  String get landingFeature1Body =>
      'Saldo, coste medio, ganancias y pérdidas, inversión neta y rendimiento anual, todo en una tarjeta que sigue el precio en vivo.';

  @override
  String get landingFeature1Point1 =>
      'Valor del portafolio y G/P, con el porcentaje junto al importe';

  @override
  String get landingFeature1Point2 =>
      'Coste medio e inversión neta de todo el portafolio';

  @override
  String get landingFeature1Point3 =>
      'Ganancias y pérdidas de cada año, año tras año';

  @override
  String get landingFeature2Title => 'Todo el libro. Desde cualquier fuente.';

  @override
  String get landingFeature2Body =>
      'Entradas manuales, operaciones de exchange y actividad on-chain en un libro filtrable. Abre una fila para ver detalles, una nota o el explorador de bloques.';

  @override
  String get landingFeature2Point1 => 'Filtra por año, tipo o exchange';

  @override
  String get landingFeature2Point2 =>
      'Las filas on-chain siguen en solo lectura mientras la cartera está conectada';

  @override
  String get landingFeature2Point3 =>
      'Edita notas de cartera sin convertir una fila de la cadena en una operación manual';

  @override
  String get landingFeature3Title => 'Sabe qué podrías vender sin impuestos.';

  @override
  String get landingFeature3Body =>
      'Define el periodo de tenencia de tu jurisdicción. Hodler lo aplica a tu libro y muestra el importe fiat que podrías cobrar hoy sin impuestos.';

  @override
  String get landingFeature3Point1 =>
      'Un año, cinco años, sin mínimo o siempre sujeto a impuestos';

  @override
  String get landingFeature3Point2 =>
      'El importe libre de impuestos sigue el precio BTC en vivo';

  @override
  String get landingFeature3Point3 =>
      'Un toque oculta cada cifra del portafolio en toda la app';

  @override
  String get landingEverywhereTitleLead => 'Un portafolio.';

  @override
  String get landingEverywhereTitleAccent => 'Cada pantalla.';

  @override
  String get landingEverywhereBody =>
      'En el escritorio o en movimiento. Cada pantalla lee el mismo servidor, así que el libro, el gráfico y la cifra fiscal nunca divergen.';

  @override
  String get landingEverywhereWeb => 'App web (PWA)';

  @override
  String get landingEverywhereAndroid => 'Android (APK)';

  @override
  String get landingEverywhereAlt =>
      'El mismo portafolio en escritorio, tableta y teléfono.';

  @override
  String get landingTaxFreeAmount => 'Importe libre de impuestos';

  @override
  String get landingHoldingPeriod => 'Periodo de tenencia';

  @override
  String get landingHoldingNone => 'Sin mínimo';

  @override
  String get landingHoldingOneYear => '1 año';

  @override
  String get landingHoldingFiveYears => '5 años';

  @override
  String get landingOfPortfolio => 'del portafolio';

  @override
  String get landingPrivacyToggle => 'Activar modo privacidad';

  @override
  String get landingPrivacyDemo =>
      'Pruébalo: el modo privacidad está a un toque en la app.';

  @override
  String get landingPrivacyTitle => 'Tu servidor. Tus claves. Tus cifras.';

  @override
  String get landingPrivacyBody =>
      'Hodler no tiene cuenta con nosotros, ni anuncios ni pago. Pide la dirección de una API de Hodler y solo habla con ese servidor. Ejecuta tu propia instancia o usa una de confianza.';

  @override
  String get landingPrivacyPoint1Title => 'Solo lectura por diseño';

  @override
  String get landingPrivacyPoint1Body =>
      'Solo descriptores, xpubs y direcciones públicas. Sin firmas ni frases semilla.';

  @override
  String get landingPrivacyPoint2Title => 'Autoalojado cuando quieras';

  @override
  String get landingPrivacyPoint2Body =>
      'La versión web se publica como imagen Docker. La app de Android acepta cualquier URL de servidor.';

  @override
  String get landingPrivacyPoint3Title => 'Privado por defecto';

  @override
  String get landingPrivacyPoint3Body =>
      'El modo privacidad oculta tus cifras de portafolio, gráficos y chips de ganancia/pérdida en toda la app.';

  @override
  String get landingReadSource => 'Leer el código';

  @override
  String get landingLanguagesTitle =>
      'Diez monedas. Cinco idiomas. Un Bitcoin.';

  @override
  String get landingLanguagesBody =>
      'Lee cada cifra en la moneda fiat en la que piensas. La interfaz está en inglés, alemán, español, persa y árabe, con diseños completos de derecha a izquierda.';

  @override
  String get landingCurrencies => 'Monedas';

  @override
  String get landingLanguages => 'Idiomas';

  @override
  String get landingLanguageNote =>
      'Toda la app sigue el idioma que elijas aquí.';

  @override
  String get landingFaqTitle => 'Unas cuantas cosas que conviene saber.';

  @override
  String get landingFaqConnectionsQ => '¿Cómo funcionan las conexiones?';

  @override
  String get landingFaqConnectionsA =>
      'Elige una cartera o un exchange y pega lo que te da: el descriptor o la clave pública extendida de una cartera, cualquier dirección Bitcoin, o claves API de solo lectura para un exchange compatible. Hodler lo pasa a tu servidor, que lee saldos e historial de la cadena o del exchange.\n\nNada que pueda gastar una moneda pasa por Hodler: ni frase semilla, ni clave privada, ni firma. Elimina una conexión cuando quieras y revoca allí la clave del exchange para cortarla en origen.';

  @override
  String get landingFaq1Q => '¿Tengo que ejecutar mi propio servidor?';

  @override
  String get landingFaq1A =>
      'Hodler necesita una API de Hodler. Apunta la app a una instancia que ejecutes o en la que confíes; no hay cuenta con nosotros y nada se envía a otro sitio.';

  @override
  String get landingFaq2Q => '¿Hodler ve alguna vez mis claves?';

  @override
  String get landingFaq2A =>
      'No. Las conexiones son de solo lectura: un descriptor, una clave pública extendida o una dirección. Hodler nunca pide frase semilla, clave privada ni firma.';

  @override
  String get landingFaq3Q => '¿Cuánto cuesta?';

  @override
  String get landingFaq3A =>
      'Nada. Hodler es gratis y de código abierto. Si lo autoalojas, solo pagas la máquina.';

  @override
  String get landingFaq4Q => '¿La cifra de impuestos es asesoramiento fiscal?';

  @override
  String get landingFaq4A =>
      'No. Hodler sigue los periodos de tenencia y muestra el importe que podrías vender sin impuestos según el periodo que elijas. Consulta tus normas locales con un asesor cualificado.';

  @override
  String get landingFaq5Q => '¿Qué monedas admite?';

  @override
  String get landingFaq5A =>
      'Bitcoin. Solo Bitcoin. Sin altcoins, sin tokens, sin panel de «cripto».';

  @override
  String get landingGithubTitle => 'Código abierto, de principio a fin.';

  @override
  String get landingGithubBody =>
      'Lee cada línea antes de confiarle una cifra. Hodler se desarrolla en abierto; las issues y los pull requests son bienvenidos.';

  @override
  String get landingStarGithub => 'Dar una estrella en GitHub';

  @override
  String get landingReportIssue => 'Informar de un problema';

  @override
  String get landingSupportTitle => 'Apoya el proyecto';

  @override
  String get landingSupportBody =>
      'Hodler es gratis y de código abierto, sin anuncios, sin cuenta y sin muro de pago. Si te ahorra tiempo, una propina puntual mantiene el trabajo en marcha. Nada en la app queda bloqueado por ello.';

  @override
  String get supportCoffeeButton => 'Invítame a un café';

  @override
  String get landingSupportKofi => 'Ko-fi';

  @override
  String get supportBitcoinButton => 'Donar';

  @override
  String get supportBitcoinTooltip => 'Donar bitcoin';

  @override
  String get donateBitcoinIntro =>
      'Escanea el código QR o abre tu monedero Bitcoin. Opcionalmente puedes rellenar un importe abajo.';

  @override
  String get donateBitcoinSendWith => 'Enviar con Bitcoin';

  @override
  String get donateBitcoinOnly => 'SOLO BITCOIN · ON-CHAIN';

  @override
  String get donateBitcoinOpenInWallet => 'Abrir en monedero';

  @override
  String get donateBitcoinCopyAddress => 'Copiar dirección';

  @override
  String get donateBitcoinPrefillAmount => 'Rellenar un importe (opcional)';

  @override
  String get donateBitcoinBtcAmount => 'Importe en BTC';

  @override
  String get donateBitcoinQrLabel =>
      'Código QR de la dirección de donación Bitcoin';

  @override
  String donateBitcoinPresetBtc(String btc) {
    return '≈ $btc BTC';
  }

  @override
  String get supportKofiButton => 'Apóyame en Ko-fi';

  @override
  String get supportPatreonButton => 'Apóyame en Patreon';

  @override
  String get supportLiberapayButton => 'Apóyame en Liberapay';

  @override
  String get supportWaysButton => 'Formas de apoyar';

  @override
  String get landingFinalTitle => 'Ve Bitcoin con más claridad.';

  @override
  String get landingFinalBody =>
      'Abre Hodler, apúntalo a tu servidor y recupera tus cifras.';

  @override
  String get landingFinalCta => 'Abrir Hodler';

  @override
  String get landingGetCta => 'Obtener Hodler';

  @override
  String get landingGetTitle => 'Úsalo a tu manera.';

  @override
  String get landingGetBody =>
      'Instala la app de Android en tu teléfono, inicia un servidor con un clic o instala Hodler desde la tienda de apps de tu servidor doméstico. Todas las opciones ejecutan el mismo código abierto.';

  @override
  String get landingGetMobileTitle => 'Descarga la app móvil';

  @override
  String get landingGetMobileBody =>
      'La app de Android para teléfonos y tabletas. Descarga el APK desde GitHub o deja que Obtainium la instale y la mantenga actualizada desde las mismas versiones.';

  @override
  String get landingGetDeployTitle => 'Despliega con un clic';

  @override
  String get landingGetDeployBody =>
      'Una plataforma de hosting inicia tu propio servidor de Hodler con la base de datos y las claves ya configuradas. La instancia es tuya; la plataforma solo opera la máquina.';

  @override
  String get landingGetStoresTitle => 'Disponible en';

  @override
  String get landingGetStoresBody =>
      '¿Ya tienes un servidor doméstico? Instala Hodler desde su tienda de apps comunitaria y guarda tus números en hardware propio.';

  @override
  String get landingDesktopTitle => 'Descarga la app de escritorio';

  @override
  String get landingDesktopBody =>
      'Instaladores para Windows, macOS y Linux. La edición All-in-One incluye su propio servidor local y base de datos; el Client se conecta a un servidor que ya tengas.';

  @override
  String landingDesktopLatestVersion(String version) {
    return 'Última versión $version';
  }

  @override
  String get landingDesktopLatestRelease => 'Última versión en GitHub';

  @override
  String get landingDesktopWindows => 'Windows';

  @override
  String get landingDesktopMacos => 'macOS';

  @override
  String get landingDesktopLinux => 'Linux';

  @override
  String get landingDesktopAllInOneTitle => 'All-in-One';

  @override
  String get landingDesktopRecommended => 'Recomendado';

  @override
  String get landingDesktopAllInOneBody =>
      'Hodler de escritorio con su propio servidor local y base de datos PostgreSQL. Tu portafolio se queda en este ordenador.';

  @override
  String get landingDesktopClientTitle => 'Cliente de escritorio';

  @override
  String get landingDesktopClientBody =>
      'Solo la app de escritorio. Conéctala a un servidor Hodler que ya tengas.';

  @override
  String get landingDesktopArchX64 => 'x64';

  @override
  String get landingDesktopArchArm64 => 'ARM64';

  @override
  String landingDesktopDownload(String format) {
    return 'Descargar $format';
  }

  @override
  String get landingDesktopChecksums => 'Sumas SHA256';

  @override
  String get landingDesktopAllReleases => 'Todas las versiones';

  @override
  String get landingBadgeGetItOn => 'Disponible en';

  @override
  String get landingBadgeDeployOn => 'Desplegar en';

  @override
  String get landingBadgeAvailableOn => 'Disponible en';

  @override
  String get landingBadgeComingSoon => 'Próximamente';

  @override
  String get landingBadgeVoteFor => 'Vota por';

  @override
  String get landingSiteFinalBody =>
      'Instala la app, inicia tu propio servidor y recupera tus números.';

  @override
  String get landingFooterSource => 'Código';

  @override
  String get landingFooterBitcoinOnly => 'Solo Bitcoin.';

  @override
  String get landingFooterImpressum => 'Aviso legal';

  @override
  String get landingFooterTerms => 'Términos de uso';

  @override
  String get impressumTitle => 'Aviso legal';

  @override
  String get impressumIntro =>
      'Datos del operador de esta instancia de Hodler.';

  @override
  String get impressumOperatorLabel => 'Operador';

  @override
  String get impressumAddressLabel => 'Dirección';

  @override
  String get impressumContactLabel => 'Contacto';

  @override
  String get insights => 'Perspectivas';

  @override
  String get insightsHeadline => 'Entiende qué mueve a Bitcoin';

  @override
  String get insightsIntro =>
      'Contexto en lenguaje sencillo para la cifra de tu panel: dónde está el precio, cómo se siente el mercado, qué es un sat, por qué la oferta se reduce cada cuatro años y qué significa todo eso para tus fondos.';

  @override
  String get insightsPromoTitle => 'Aprender y entender';

  @override
  String get insightsPromoBody =>
      'Entiende Bitcoin con guías claras, contexto de mercado y respuestas a tus preguntas.';

  @override
  String get insightsPromoAction => 'Abrir perspectivas';

  @override
  String get seeAll => 'Ver todo';

  @override
  String get insightsPriceNow => 'Precio de Bitcoin ahora';

  @override
  String get insightsChange7d => '7 días';

  @override
  String get insightsChange30d => '30 días';

  @override
  String get insightsChange1y => '1 año';

  @override
  String get insightsPriceChartLabel => 'Gráfico del precio de Bitcoin';

  @override
  String get insightsPriceHistoryUnavailable =>
      'Historial de precios no disponible';

  @override
  String get insightsSentimentTitle => 'Miedo y codicia';

  @override
  String get insightsSentimentIntro =>
      'Dónde está hoy el ánimo del mercado de bitcoin, entre el miedo y la codicia.';

  @override
  String get insightsSentimentNote => 'Fuente: alternative.me';

  @override
  String get insightsSentimentUnavailable =>
      'Ahora mismo no hay lectura. Vuelve con la próxima actualización diaria.';

  @override
  String get insightsSentimentMeasured => 'Actualizado';

  @override
  String get insightsSentimentContrarian =>
      'Describe a la multitud, no al precio. No es una señal para operar.';

  @override
  String get insightsSentimentExtremeFear => 'Miedo extremo';

  @override
  String get insightsSentimentFear => 'Miedo';

  @override
  String get insightsSentimentNeutral => 'Neutral';

  @override
  String get insightsSentimentGreed => 'Codicia';

  @override
  String get insightsSentimentExtremeGreed => 'Codicia extrema';

  @override
  String get insightsSentimentExtremeFearMeaning =>
      'Los inversores tienen miedo y venden. El miedo es mayor cuando el precio cae.';

  @override
  String get insightsSentimentFearMeaning =>
      'Los inversores actúan con cautela y compran menos. La confianza en el mercado es frágil.';

  @override
  String get insightsSentimentNeutralMeaning =>
      'Los inversores están divididos, así que el ánimo no se inclina a ningún lado.';

  @override
  String get insightsSentimentGreedMeaning =>
      'Los inversores confían y compran. La codicia es mayor cuando el precio sube.';

  @override
  String get insightsSentimentExtremeGreedMeaning =>
      'Los inversores están eufóricos y entran en masa tras una larga subida.';

  @override
  String get insightsNewsTitle => 'Noticias de Bitcoin';

  @override
  String get insightsNewsIntro =>
      'Titulares de los feeds de Bitcoin que sigue esta instancia, unidos y actualizados aquí.';

  @override
  String get insightsNewsEmpty =>
      'Ahora mismo no hay titulares. Esta tarjeta se completará en cuanto se pueda alcanzar un feed.';

  @override
  String get insightsYourHoldings => 'Tus fondos';

  @override
  String get insightsAverageCost => 'Coste medio';

  @override
  String get insightsHoldingsAtPriceTitle => 'Tus fondos a cualquier precio';

  @override
  String get insightsHoldingsAtPriceIntro =>
      'Arrastra para ver cuánto valdrían tus bitcoins a otro precio.';

  @override
  String insightsAtPrice(String price) {
    return 'BTC a $price';
  }

  @override
  String insightsNetInvestedNote(String amount) {
    return 'Aportaste $amount.';
  }

  @override
  String get insightsHypotheticalNote =>
      'Una hipótesis, no un pronóstico ni un consejo. Bitcoin puede bajar tanto como subir.';

  @override
  String get insightsSatsTitle => 'Conversor BTC ↔ sats';

  @override
  String get insightsSatsIntro =>
      '1 BTC = 100.000.000 sats. Piensa en los sats como los céntimos de Bitcoin.';

  @override
  String get insightsSatsBitcoinLabel => 'Bitcoin';

  @override
  String get insightsSatsLabel => 'Satoshis';

  @override
  String get insightsSatsFiatLabel => 'Valor';

  @override
  String insightsSatsFiatLabelCurrency(String currency) {
    return 'Valor en $currency';
  }

  @override
  String get insightsHalvingTitle => 'El ciclo de halving';

  @override
  String get insightsHalvingIntro =>
      'Cada 210.000 bloques —unos cuatro años— el bitcoin que reciben los mineros se reduce a la mitad. La nueva oferta baja según un calendario que nadie puede editar.';

  @override
  String get insightsHalvingReward => 'Recompensa';

  @override
  String get insightsHalvingPriceThen => 'Precio entonces';

  @override
  String get insightsHalvingPriceAfter => '12 meses después';

  @override
  String get insightsNextHalving => 'Próximo halving';

  @override
  String get insightsNextHalvingValue => '≈ 2028 · bloque 1.050.000';

  @override
  String get insightsConceptsTitle => 'En resumen';

  @override
  String get insightsConceptPriceTitle => 'Por qué se mueve el precio';

  @override
  String get insightsConceptPriceBody =>
      'Bitcoin no tiene beneficios ni dirección. Su precio nace de la oferta (limitada a 21 millones de monedas), la demanda (ETF, exchanges, mineros, tenedores), la liquidez (tipos de interés y dólar) y la atención (noticias, regulación, sentimiento). Los movimientos bruscos suelen venir de la demanda y el apalancamiento, no del calendario de oferta.';

  @override
  String get insightsConceptSatoshiTitle => '¿Qué es un satoshi?';

  @override
  String get insightsConceptSatoshiBody =>
      'La unidad más pequeña de bitcoin: 0,00000001 BTC. Lleva el nombre de Satoshi Nakamoto. Los precios se cotizan por moneda entera, pero puedes tener, enviar y acumular fracciones: la mayoría nunca tendrá un bitcoin completo.';

  @override
  String get insightsConceptHalvingTitle => '¿Qué es el halving?';

  @override
  String get insightsConceptHalvingBody =>
      'Cada 210.000 bloques la recompensa por producir un bloque se reduce a la mitad, así que cada ciclo entra menos bitcoin nuevo en circulación. Es código, no política: ningún gobierno ni empresa puede cambiar el calendario.';

  @override
  String get insightsConceptSupplyTitle => '¿Por qué 21 millones?';

  @override
  String get insightsConceptSupplyBody =>
      'El límite está escrito en el protocolo y lo aplica cada nodo. Es una escasez que ningún banco central puede igualar, pero escaso no significa estable, y pocos mercados tienen tan pocos vendedores marcando el precio.';

  @override
  String get insightsConceptSentimentTitle =>
      '¿Qué es la puntuación de miedo y codicia?';

  @override
  String get insightsConceptSentimentBody =>
      'Una puntuación de 0 a 100 para el ánimo del mercado de bitcoin. Baja significa miedo y ventas; alta, confianza y compras. Dice cómo se siente la multitud, no adónde irá el precio.';

  @override
  String get insightsConceptDashboardTitle => 'Cómo leer tu panel';

  @override
  String get insightsConceptDashboardBody =>
      'El valor del portafolio es lo que valen tus bitcoins al precio actual. Lo invertido neto es lo que pagaste, con comisiones. El rendimiento anual compara valores entre años, así que comprar o vender también lo mueve. El importe libre de impuestos es la parte que podrías vender sin impuestos tras tu periodo de tenencia.';

  @override
  String get insightsDisclaimer =>
      'Solo contenido educativo. Hodler no es un asesor de inversiones y no predice precios.';

  @override
  String get insightsAllWalletsHint =>
      'Todo lo conectado a este portafolio. Desliza una cartera para editarla o desconectarla.';

  @override
  String get insightsAllExchangesHint =>
      'Todo lo conectado a este portafolio. Desliza un exchange para desconectarlo.';

  @override
  String insightsBreakEven(String price) {
    return 'Punto de equilibrio en $price';
  }

  @override
  String get insightsSatsQuick => 'Prueba algunos importes';

  @override
  String get privacyDocTitle => 'Política de privacidad';

  @override
  String get privacyDocLastUpdated => 'Última actualización: diciembre de 2026';

  @override
  String get privacyDocIntro =>
      'Hodler es un rastreador de carteras de Bitcoin de código abierto que puedes alojar tú mismo. Esta política explica qué datos personales procesan la aplicación web y la API de Hodler, con qué finalidad y qué derechos te corresponden según el Reglamento General de Protección de Datos (RGPD) de la UE.';

  @override
  String get privacyDocContents => 'Contenido';

  @override
  String get privacyDocScopeTitle => 'Quién es el responsable';

  @override
  String get privacyDocScopeBody =>
      'Los datos personales los procesa el operador de la instancia de Hodler que utilizas. Es quien decide sobre los fines y medios del tratamiento y actúa como responsable en el sentido del art. 4.7 del RGPD.\n\nLa página pública y el repositorio de código abierto los mantiene el responsable del proyecto. Si ejecutas tu propia instancia de Hodler, eres el responsable de los datos que almacena.';

  @override
  String get privacyDocWebsiteTitle => 'Al visitar este sitio web';

  @override
  String get privacyDocWebsiteBody =>
      'El servidor web que entrega Hodler procesa automáticamente los datos que envía tu navegador: dirección IP, fecha y hora de la solicitud, archivo o interfaz solicitados, referente, navegador y sistema operativo. La API también registra metadatos de las solicitudes para detectar abusos.\n\nUsamos estos datos para entregar la página, mantener el servicio seguro y diagnosticar fallos. La base jurídica es el art. 6.1.f del RGPD (interés legítimo en un funcionamiento seguro y fiable). No se elaboran perfiles con ellos.\n\nLos registros del servidor se eliminan a los 7 días, salvo que se necesiten más tiempo para investigar un ataque.';

  @override
  String get privacyDocStorageTitle => 'Cookies y almacenamiento local';

  @override
  String get privacyDocStorageBody =>
      'Hodler no utiliza cookies publicitarias, analíticas ni de seguimiento, ni servicios de análisis de terceros.\n\nLa aplicación web guarda en el navegador solo información estrictamente necesaria: la dirección de la API que elegiste, tu token de sesión y tus preferencias de idioma y tema. Estos datos son necesarios para que la aplicación funcione (art. 6.1.b del RGPD y § 25.2 de la TDDDG alemana) y se eliminan al cerrar sesión o borrar los datos del sitio.\n\nComo no se usan cookies no esenciales, no se muestra ningún banner de consentimiento.';

  @override
  String get privacyDocAccountTitle => 'Cuenta y autenticación';

  @override
  String get privacyDocAccountBody =>
      'Para usar una instancia de Hodler creas una cuenta. Tratamos tu dirección de correo, un hash de tu contraseña y, si lo activas, un secreto TOTP para la autenticación en dos pasos. Las sesiones se autorizan con un token JWT.\n\nLa base jurídica es el art. 6.1.b del RGPD (prestación del servicio que solicitas). Los datos de la cuenta se conservan hasta que la elimines; los registros de seguridad siguen los plazos indicados arriba.\n\nLas contraseñas solo se guardan como hash y el operador no puede leerlas.';

  @override
  String get privacyDocPortfolioTitle => 'Datos de cartera y conexiones';

  @override
  String get privacyDocPortfolioBody =>
      'Hodler guarda lo que añades o conectas para calcular tu cartera: transacciones manuales (importes, fechas, notas), claves API de exchanges, direcciones de cartera, claves públicas extendidas o descriptores de solo lectura y transacciones importadas de la cadena.\n\nLas claves API de los exchanges se solicitan solo con permisos de lectura. Las conexiones de cartera usan únicamente direcciones públicas, xpubs y descriptores; Hodler nunca pide una frase semilla ni un dispositivo de firma.\n\nLa base jurídica es el art. 6.1.b del RGPD. Los datos importados se eliminan junto con la cartera o el exchange conectado y con tu cuenta.';

  @override
  String get privacyDocRecipientsTitle => 'Destinatarios y encargados';

  @override
  String get privacyDocRecipientsBody =>
      'El funcionamiento de una instancia de Hodler puede implicar estos destinatarios:\n\n- Proveedor de alojamiento: aloja esta instancia y trata datos por cuenta del operador según el art. 28 del RGPD.\n- CoinGecko: obtiene precios de mercado de Bitcoin. Las solicitudes no contienen datos de cuenta ni de cartera, pero el proveedor ve la dirección IP del servidor o de tu dispositivo.\n- API de Esplora (mempool.space por defecto): consulta transacciones de la cadena. Las direcciones que conectas se envían al servicio configurado, lo que revela que esta instancia las observa.\n- Exchanges conectados: solo si conectas uno. La clave API se usa para leer saldos y operaciones.\n\nNo se venden datos. No hay publicidad, análisis ni seguimiento.';

  @override
  String get privacyDocTransfersTitle => 'Transferencias fuera de la UE/EEE';

  @override
  String get privacyDocTransfersBody =>
      'Algunos destinatarios pueden estar fuera de la UE/EEE (CoinGecko, GitHub, Buy Me a Coffee, Ko-fi y el proveedor de Esplora configurado). Hay transferencia cuando la instancia contacta con estos servicios o cuando abres un enlace externo.\n\nCuando es necesario, la transferencia se basa en una decisión de adecuación como el Marco de Privacidad de Datos UE-EE. UU. o en cláusulas contractuales tipo (art. 46 del RGPD). Si no se aplica ninguna, se basa en el art. 49.1.b del RGPD, por ser necesaria para prestar el servicio que solicitas.\n\nEl autoalojamiento mantiene más datos en tu propia infraestructura: si ejecutas la API y una instancia propia de Esplora, las direcciones dejan de salir de tu servidor.';

  @override
  String get privacyDocRetentionTitle => 'Cuánto tiempo se conservan los datos';

  @override
  String get privacyDocRetentionBody =>
      'El operador de la instancia configura los plazos. Salvo que se configure otra cosa:\n\n- Datos de cuenta, cartera y conexiones: hasta que los elimines tú o tu cuenta.\n- Tokens de sesión: hasta que caduquen o cierres sesión.\n- Registros del servidor: 7 días.\n- Copias de seguridad: hasta 30 días.\n- Precios y datos de mercado en caché: de minutos a horas; no contienen datos personales.\n\nLos datos eliminados pueden seguir en las copias de seguridad hasta que estas caduquen.';

  @override
  String get privacyDocSecurityTitle => 'Seguridad';

  @override
  String get privacyDocSecurityBody =>
      'Hodler transmite los datos por HTTPS, guarda cifradas las claves API de los exchanges, conserva las contraseñas solo como hash y protege las sesiones con tokens firmados y autenticación en dos pasos opcional. El acceso al servidor está limitado al operador.\n\nNingún sistema es completamente seguro. Si alojas tu propia instancia, la seguridad de los datos también depende de cómo la ejecutes y actualices.';

  @override
  String get privacyDocRightsTitle => 'Tus derechos';

  @override
  String get privacyDocRightsBody =>
      'Según el RGPD, tienes derecho a acceder a tus datos (art. 15), rectificarlos (art. 16), suprimirlos (art. 17), limitar el tratamiento (art. 18) y a la portabilidad (art. 20). Puedes oponerte al tratamiento basado en intereses legítimos (art. 21) y retirar tu consentimiento en cualquier momento con efectos futuros (art. 7.3).\n\nPara ejercerlos, contacta con el operador indicado arriba. Si crees que tus datos se tratan ilegalmente, puedes reclamar ante una autoridad de control (art. 77), en particular en el Estado miembro de tu residencia habitual, tu lugar de trabajo o el lugar de la presunta infracción.';

  @override
  String get privacyDocObjectTitle => 'Derecho de oposición';

  @override
  String get privacyDocObjectBody =>
      'Cuando el tratamiento se base en el art. 6.1.f del RGPD, puedes oponerte en cualquier momento por motivos relacionados con tu situación particular. El operador deberá entonces cesar el tratamiento salvo que acredite motivos legítimos imperiosos que prevalezcan sobre tus intereses, o que el tratamiento sirva para formular, ejercer o defender reclamaciones. Oponerte al tratamiento imprescindible para el servicio puede implicar que este ya no pueda prestarse.';

  @override
  String get privacyDocAutomatedTitle => 'Sin decisiones automatizadas';

  @override
  String get privacyDocAutomatedBody =>
      'Hodler no utiliza decisiones automatizadas, incluido el perfilado, que produzcan efectos jurídicos o te afecten significativamente de modo similar (art. 22 del RGPD). El sentimiento de mercado y las cifras de la cartera son cálculos informativos; no deciden nada sobre ti.';

  @override
  String get privacyDocProvisionTitle => 'Facilitar los datos y menores';

  @override
  String get privacyDocProvisionBody =>
      'Facilitas los datos voluntariamente. Los datos de cuenta y conexiones son necesarios para seguir la cartera; sin ellos la aplicación no funciona. No existe obligación legal ni contractual de facilitarlos.\n\nHodler no se dirige a menores. El operador no trata conscientemente datos de menores por debajo de la edad de consentimiento fijada por el RGPD (16 años en Alemania, menos cuando el Estado miembro lo prevea).';

  @override
  String get privacyDocChangesTitle => 'Cambios en esta política';

  @override
  String get privacyDocChangesBody =>
      'Esta política se actualiza cuando cambia el tratamiento o la ley lo exige. La fecha superior indica la versión vigente. Los cambios sustanciales se anuncian en esta página; si tienes cuenta, el operador debería informarte también en la aplicación.';

  @override
  String get privacyDocContactTitle => 'Contacto';

  @override
  String get privacyDocContactBody =>
      'Las preguntas sobre esta política y las solicitudes sobre tus datos deben dirigirse al operador indicado arriba. Las preguntas técnicas sobre el proyecto de código abierto pueden plantearse en el repositorio de GitHub.';

  @override
  String get privacyDocBackToTop => 'Volver arriba';

  @override
  String get termsDocTitle => 'Términos de uso y descargo de responsabilidad';

  @override
  String get termsDocLastUpdated => 'Última actualización: diciembre de 2026';

  @override
  String get termsDocIntro =>
      'Estos términos regulan el uso de esta instancia de Hodler. Describen qué es el servicio, qué no garantiza y las reglas que se aplican mientras lo utilizas.';

  @override
  String get termsDocContents => 'Contenido';

  @override
  String get termsDocScopeTitle => 'Ámbito y proveedor';

  @override
  String get termsDocScopeBody =>
      'Este servicio lo opera Assem Hussein (en adelante, «nosotros») como un proyecto puramente de código abierto. El uso de la aplicación web disponible en la dirección de esta instancia (en adelante, «el Servicio») se rige exclusivamente por estos Términos de uso.\n\nEl Servicio es un rastreador de carteras de Bitcoin que permite a los usuarios registrar sus tenencias de criptomonedas y seguir su evolución de valor.';

  @override
  String get termsDocFreeTitle => 'Prestación gratuita y donaciones';

  @override
  String get termsDocFreeBody =>
      'El uso del Servicio es gratuito. No existe obligación de pago. Las donaciones voluntarias sirven exclusivamente para cubrir los costes de funcionamiento (servidor, mantenimiento) y no otorgan derecho a funciones concretas, soporte ni un nivel de disponibilidad determinado.';

  @override
  String get termsDocAdviceTitle =>
      'Sin asesoramiento financiero, de inversión ni fiscal';

  @override
  String get termsDocAdviceBody =>
      'El Servicio no constituye en ningún caso asesoramiento de inversión, asesoramiento financiero, asesoramiento fiscal ni ninguna otra forma de asesoramiento profesional. Toda la información, los datos de precios y los cálculos mostrados en el Servicio tienen únicamente fines informativos y de entretenimiento. No son aptos como base para decisiones financieras.\n\nNo asumimos responsabilidad alguna por pérdidas financieras, lucro cesante u otros perjuicios derivados del uso de los datos mostrados o de las decisiones tomadas a partir de ellos. No se garantiza la exactitud, integridad ni actualidad de los datos de precios mostrados. Para cuestiones financieras y fiscales, consulta a un asesor profesional cualificado.';

  @override
  String get termsDocAsIsTitle => 'Prestación «tal cual»';

  @override
  String get termsDocAsIsBody =>
      'El Servicio se presta «tal cual» y «según disponibilidad». No ofrecemos garantía expresa ni implícita sobre la disponibilidad, ausencia de errores, seguridad o idoneidad del Servicio para un fin concreto.\n\nNos reservamos el derecho de modificar, restringir, suspender o interrumpir definitivamente el Servicio en cualquier momento y sin previo aviso. No existe derecho a una duración de disponibilidad determinada.';

  @override
  String get termsDocLiabilityTitle => 'Limitación de responsabilidad';

  @override
  String get termsDocLiabilityBody =>
      'Respondemos sin limitación por dolo y negligencia grave, así como por lesiones a la vida, el cuerpo o la salud.\n\nPor los daños causados por negligencia leve, solo respondemos en caso de incumplimiento de una obligación contractual esencial (una obligación cuyo cumplimiento hace posible la ejecución correcta del contrato y en cuyo cumplimiento el usuario puede confiar habitualmente). En tal caso, la responsabilidad se limita al daño previsible y típico del contrato.\n\nDado que el Servicio se presta de forma gratuita, la responsabilidad por negligencia leve se limita —en la medida permitida por la ley— al importe de las donaciones que nos hayas hecho en los últimos doce meses. Para los usuarios que no hayan hecho donaciones, esta responsabilidad queda excluida en la medida permitida por la ley.\n\nEn particular, no respondemos de:\n\n- La pérdida de datos causada por fallos técnicos, fuerza mayor o uso indebido;\n- Las caídas o fallos de servicios de terceros (p. ej., interfaces API para datos de precios);\n- Los daños derivados de confiar en la exactitud de los datos mostrados.\n\nEsta limitación de responsabilidad también se aplica en favor de nuestros auxiliares ejecutivos.';

  @override
  String get termsDocUseTitle => 'Obligaciones del usuario y uso permitido';

  @override
  String get termsDocUseBody =>
      'Te comprometes a no hacer un uso abusivo del Servicio. En particular, queda prohibido:\n\n- Realizar escaneos automatizados, pruebas de penetración o ataques contra la infraestructura;\n- Eludir o desactivar mecanismos de seguridad;\n- Utilizar el Servicio de forma que perjudique su disponibilidad para otros usuarios (p. ej., carga excesiva mediante scripts);\n- Subir o transmitir contenidos ilegales, dañinos o que vulneren derechos de terceros.\n\nEn caso de infracción, nos reservamos el derecho de bloquear el acceso al Servicio sin previo aviso.';

  @override
  String get termsDocLicenseTitle =>
      'Licencia de código abierto y descargo de la licencia';

  @override
  String get termsDocLicenseBody =>
      'El código fuente de este Servicio está bajo la GNU Affero General Public License v3.0 (AGPL-3.0). La AGPL-3.0 contiene su propio descargo de garantía y limitación de responsabilidad (secciones 15 y 16 de la licencia), que se aplican de forma independiente y adicional a estos Términos de uso. La versión jurídicamente vinculante es el texto original en inglés de la AGPL-3.0.\n\nEn la medida en que terceros reutilicen el código fuente, se aplican las condiciones de la AGPL-3.0. Estos Términos de uso regulan exclusivamente el uso de la aplicación web que operamos (el Servicio) y no los derechos sobre el propio software.';

  @override
  String get termsDocPrivacyTitle => 'Protección de datos';

  @override
  String get termsDocPrivacyBody =>
      'El tratamiento de datos personales (p. ej., la dirección de correo electrónico al registrarte, la dirección IP) se realiza conforme a nuestra Política de privacidad, disponible como documento independiente en el sitio web. Allí también encontrarás información sobre tus derechos conforme al RGPD.';

  @override
  String get termsDocChangesTitle => 'Cambios en estos términos de uso';

  @override
  String get termsDocChangesBody =>
      'Nos reservamos el derecho de modificar estos Términos de uso con efecto futuro, en la medida en que sea necesario por motivos legales o técnicos. Los usuarios registrados serán informados de los cambios sustanciales por correo electrónico o mediante un aviso en el sitio web. El uso continuado del Servicio tras la entrada en vigor de los cambios constituye su aceptación.';

  @override
  String get termsDocLawTitle => 'Derecho aplicable y cláusula de salvaguarda';

  @override
  String get termsDocLawBody =>
      'Se aplica el derecho alemán, con exclusión de la Convención de las Naciones Unidas sobre los Contratos de Compraventa Internacional de Mercaderías (CISG).\n\nSi alguna disposición de estos Términos de uso fuera o llegara a ser inválida, la validez de las demás disposiciones no se verá afectada. La disposición legal sustituirá a la disposición inválida.';

  @override
  String get termsDocContactTitle => 'Contacto';

  @override
  String get termsDocContactBody =>
      'Las preguntas sobre estos Términos de uso y las solicitudes legales deben dirigirse al operador indicado arriba. Las preguntas técnicas sobre el proyecto de código abierto pueden plantearse en el repositorio de GitHub.';

  @override
  String get termsDocOpenLicense => 'Leer la AGPL-3.0';

  @override
  String get termsDocOpenPrivacy => 'Abrir la política de privacidad';

  @override
  String get termsDocBackToTop => 'Volver arriba';

  @override
  String get landingFooterPrivacy => 'Privacidad';

  @override
  String get landingPrivacyPolicyLink => 'Leer la política de privacidad';

  @override
  String get insightsWhitepaperEyebrow => 'Fundamentos de Bitcoin';

  @override
  String get insightsWhitepaperTitle => 'El libro blanco de Bitcoin';

  @override
  String get insightsWhitepaperSubtitle =>
      'Satoshi Nakamoto · 2008 · Bitcoin: A Peer-to-Peer Electronic Cash System';

  @override
  String get insightsLevelNonTechnical => 'Sin tecnicismos';

  @override
  String get insightsLevelTechnical => 'Técnico';

  @override
  String get insightsSectionExpand => 'Mostrar sección';

  @override
  String get insightsSectionCollapse => 'Ocultar sección';

  @override
  String get insightsWhitepaperSimpleEyebrow =>
      'La gran idea · Explicado fácil';

  @override
  String get insightsWhitepaperTechnicalEyebrow => 'Resumen · Síntesis técnica';

  @override
  String get insightsWhitepaperSimpleSummary =>
      'Imagina un cuaderno compartido para el dinero del que mucha gente guarda una copia. Puedes enviar dinero digital directamente a otra persona, sin que un banco lleve el cuaderno por ti. La gran idea de Bitcoin es un modo de que esas personas se pongan de acuerdo sobre qué pagos ocurrieron, para que el mismo dinero no pueda gastarse dos veces.';

  @override
  String get insightsWhitepaperTechnicalSummary =>
      'El libro blanco propone un sistema de efectivo electrónico entre pares que evita el doble gasto sin un intermediario financiero de confianza. Las firmas digitales autorizan las transferencias; un servidor de marcas de tiempo distribuido ordena las transacciones en una cadena de prueba de trabajo enlazada por hash. Los nodos convergen en la cadena válida que representa el mayor trabajo acumulado, bajo el supuesto de que la mayoría honesta controla la potencia de hash.';

  @override
  String get insightsWhitepaperSimpleStep1 => 'Firmas un pago';

  @override
  String get insightsWhitepaperSimpleStep2 => 'La red lo comprueba';

  @override
  String get insightsWhitepaperSimpleStep3 => 'Los mineros agrupan los pagos';

  @override
  String get insightsWhitepaperSimpleStep4 => 'Un bloque se une al historial';

  @override
  String get insightsWhitepaperTechnicalStep1 =>
      'Firmar las entradas de la transacción';

  @override
  String get insightsWhitepaperTechnicalStep2 => 'Difundir y validar';

  @override
  String get insightsWhitepaperTechnicalStep3 =>
      'Construir la prueba de trabajo';

  @override
  String get insightsWhitepaperTechnicalStep4 => 'Extender la cadena válida';

  @override
  String get insightsWhitepaperSimpleKeyReference => '§2 · Transacciones';

  @override
  String get insightsWhitepaperSimpleKeyTitle => 'Tu clave aprueba un pago';

  @override
  String get insightsWhitepaperSimpleKeyText =>
      'Tu cartera usa una clave secreta para aprobar un pago, como una firma especial que solo tú puedes hacer. Cualquiera puede comprobar la firma sin conocer tu secreto. Demuestra permiso para gastar, no tu identidad real.';

  @override
  String get insightsWhitepaperSimpleNotebookReference =>
      '§3–5 · Tiempo y acuerdo';

  @override
  String get insightsWhitepaperSimpleNotebookTitle =>
      'Todos comprueban el mismo cuaderno';

  @override
  String get insightsWhitepaperSimpleNotebookText =>
      'Los pagos se agrupan en páginas llamadas bloques. Cada página apunta a la anterior. Quienes ejecutan Bitcoin comprueban las reglas por sí mismos. Si aparecen dos versiones, siguen el historial válido con más trabajo de minería total, no simplemente el que tiene más páginas.';

  @override
  String get insightsWhitepaperSimpleWorkReference =>
      '§4 y §6 · Trabajo y recompensas';

  @override
  String get insightsWhitepaperSimpleWorkTitle =>
      'Añadir una página exige trabajo real';

  @override
  String get insightsWhitepaperSimpleWorkText =>
      'Los mineros hacen muchas conjeturas para resolver un complicado rompecabezas numérico. El ganador puede añadir un bloque y cobrar nuevos bitcoins más las comisiones. Reescribir páginas antiguas obliga a repetir ese trabajo y alcanzar a los demás, lo que dificulta el fraude.';

  @override
  String get insightsWhitepaperSimpleChangeReference =>
      '§7–9 · Almacenamiento y pagos';

  @override
  String get insightsWhitepaperSimpleChangeTitle =>
      'Los pagos pueden incluir cambio';

  @override
  String get insightsWhitepaperSimpleChangeText =>
      'Como pagar con un billete grande y recibir cambio, un pago de Bitcoin puede gastar cantidades anteriores, pagar a alguien y devolverte el sobrante. El documento también explica cómo ahorrar almacenamiento y cómo una cartera ligera puede comprobar un pago con menos datos, aunque con garantías más débiles que comprobarlo todo por sí misma.';

  @override
  String get insightsWhitepaperSimplePrivacyReference => '§10 · Privacidad';

  @override
  String get insightsWhitepaperSimplePrivacyTitle =>
      'Pagos públicos, no un diario privado';

  @override
  String get insightsWhitepaperSimplePrivacyText =>
      'El historial de pagos es público, pero usa claves en lugar de nombres. Eso no hace anónimo a Bitcoin: los pagos pueden relacionarse entre sí y, a veces, con una persona. El documento propone usar claves nuevas para dificultar la vinculación de pagos.';

  @override
  String get insightsWhitepaperSimpleSecurityReference => '§11–12 · Seguridad';

  @override
  String get insightsWhitepaperSimpleSecurityTitle =>
      'Más bloques significan más confianza';

  @override
  String get insightsWhitepaperSimpleSecurityText =>
      'Un pago es más difícil de deshacer cuantos más bloques se añaden después. Esto no promete que el fraude sea imposible. El argumento de seguridad del documento supone que los mineros honestos controlan más potencia de cálculo que un atacante. Trata de pagos seguros, no de predecir el precio de Bitcoin.';

  @override
  String get insightsWhitepaperTechnicalKeyReference => '§2 · Transacciones';

  @override
  String get insightsWhitepaperTechnicalKeyTitle =>
      'Firmas digitales y propiedad';

  @override
  String get insightsWhitepaperTechnicalKeyText =>
      'El documento modela una moneda como una cadena de firmas digitales. Cada propietario firma el hash de la transacción anterior y la clave pública del siguiente propietario. Las firmas establecen la autorización, pero no pueden demostrar por sí solas que una entrada no se haya gastado ya; el orden de las transacciones requiere consenso de la red.';

  @override
  String get insightsWhitepaperTechnicalNotebookReference =>
      '§3–5 · Tiempo y acuerdo';

  @override
  String get insightsWhitepaperTechnicalNotebookTitle =>
      'Marcas de tiempo y selección de cadena';

  @override
  String get insightsWhitepaperTechnicalNotebookText =>
      'Los bloques enlazados por hash comprometen el historial de transacciones. Los nodos validan transacciones y prueba de trabajo, y extienden la cadena válida con el mayor trabajo acumulado. El término «cadena más larga» del documento se refiere al trabajo acumulado, no a una preferencia incondicional por el número de bloques. Las ramas competidoras pueden coexistir temporalmente hasta que más trabajo las resuelva.';

  @override
  String get insightsWhitepaperTechnicalWorkReference =>
      '§4 y §6 · Trabajo y recompensas';

  @override
  String get insightsWhitepaperTechnicalWorkTitle =>
      'Prueba de trabajo e incentivos económicos';

  @override
  String get insightsWhitepaperTechnicalWorkText =>
      'Los mineros buscan un nonce cuyo hash de bloque cumpla el objetivo de dificultad. Alterar un bloque histórico exige recalcular su prueba de trabajo y la de los bloques posteriores, y luego superar a la cadena honesta. Las monedas recién emitidas y las comisiones incentivan la participación; el documento prevé una transición hacia recompensas financiadas por comisiones.';

  @override
  String get insightsWhitepaperTechnicalChangeReference =>
      '§7–9 · Almacenamiento y pagos';

  @override
  String get insightsWhitepaperTechnicalChangeTitle =>
      'Pruebas de Merkle y estructura de transacciones';

  @override
  String get insightsWhitepaperTechnicalChangeText =>
      'Los árboles de Merkle permiten pruebas de inclusión de transacciones y podar datos antiguos. La verificación de pago simplificada usa cabeceras de bloque y ramas de Merkle en lugar de validación completa, con garantías más débiles frente a un atacante. Varias entradas y salidas permiten agregar valor y dar cambio; las entradas consumen salidas de transacción no gastadas.';

  @override
  String get insightsWhitepaperTechnicalPrivacyReference => '§10 · Privacidad';

  @override
  String get insightsWhitepaperTechnicalPrivacyTitle =>
      'Pseudonimia y vinculabilidad';

  @override
  String get insightsWhitepaperTechnicalPrivacyText =>
      'La privacidad depende de separar las claves públicas de las identidades reales, no de ocultar el grafo de transacciones. Los pares de claves nuevas reducen la vinculación directa, pero las transacciones con varias entradas y otras relaciones observables pueden revelar propiedad común. El modelo propuesto no garantiza el anonimato.';

  @override
  String get insightsWhitepaperTechnicalSecurityReference =>
      '§11–12 · Seguridad';

  @override
  String get insightsWhitepaperTechnicalSecurityTitle =>
      'Liquidación probabilística y supuestos';

  @override
  String get insightsWhitepaperTechnicalSecurityText =>
      'El análisis del atacante modela una carrera entre cadenas de prueba de trabajo honestas y adversarias. Cuando la cuota de potencia del atacante es inferior a la honesta, la probabilidad de alcanzar disminuye con la profundidad de confirmaciones bajo los supuestos del documento. Las confirmaciones dan finalidad probabilística, no absoluta; el análisis no establece valor de mercado ni rentabilidad.';

  @override
  String get insightsWhitepaperSimpleTakeaway =>
      'Bitcoin sustituye a un único contable de confianza por un historial público, reglas comprobadas de forma independiente y trabajo de minería que dificulta reescribir ese historial.';

  @override
  String get insightsWhitepaperTechnicalTakeaway =>
      'La aportación es la combinación de autorización mediante firmas, sellado de tiempo con prueba de trabajo, validación independiente e incentivos para lograr consenso probabilístico sin un intermediario central.';

  @override
  String get insightsWhitepaperKeyTakeaway => 'Idea clave:';

  @override
  String get insightsWhitepaperReadOriginal => 'Leer el original';

  @override
  String get insightsWhitepaperDiagramSimple1 =>
      'Solo tu clave secreta puede aprobar tu pago.';

  @override
  String get insightsWhitepaperDiagramSimple2 =>
      'Cada página nueva se enlaza con la anterior.';

  @override
  String get insightsWhitepaperDiagramSimple3 =>
      'Los mineros prueban muchas conjeturas para ganar el siguiente bloque.';

  @override
  String get insightsWhitepaperDiagramSimple4 =>
      'Paga a alguien y devuelve el sobrante a tu cartera.';

  @override
  String get insightsWhitepaperDiagramSimple5 =>
      'Los nombres están ocultos, pero los pagos aún pueden vincularse.';

  @override
  String get insightsWhitepaperDiagramSimple6 =>
      'Más bloques tras un pago generan más confianza.';

  @override
  String get insightsWhitepaperDiagramTechnical1 =>
      'Una clave privada firma; la clave pública verifica.';

  @override
  String get insightsWhitepaperDiagramTechnical2 =>
      'Cada bloque compromete el hash del bloque anterior.';

  @override
  String get insightsWhitepaperDiagramTechnical3 =>
      'Muchos intentos de nonce; solo un hash válido cumple el objetivo.';

  @override
  String get insightsWhitepaperDiagramTechnical4 =>
      'Las entradas financian una salida de pago y una de cambio.';

  @override
  String get insightsWhitepaperDiagramTechnical5 =>
      'Las claves públicas son visibles; aún pueden surgir vínculos de identidad.';

  @override
  String get insightsWhitepaperDiagramTechnical6 =>
      'La prueba de trabajo posterior dificulta reescribir el historial.';

  @override
  String get insightsLightningEyebrow => 'Más allá de la cadena base';

  @override
  String get insightsLightningTitle => 'La red Lightning';

  @override
  String get insightsLightningSubtitle =>
      'El mismo bitcoin. Otra forma de pagar.';

  @override
  String get insightsLightningSimpleSummary =>
      'Lightning te permite enviar bitcoin real mediante canales de pago en lugar de registrar cada pago en la cadena principal de Bitcoin. Piensa en una cuenta compartida: apartas bitcoin, actualizas quién posee qué mientras pagas y liquidas el saldo final on-chain al cerrar el canal. No es una moneda nueva.';

  @override
  String get insightsLightningTechnicalSummary =>
      'Lightning es un protocolo de capa 2 de Bitcoin construido con canales de pago bidireccionales. Una salida de financiación on-chain respalda las actualizaciones de compromiso off-chain. Los pagos multihop suelen usar contratos con bloqueo temporal por hash (HTLC) y enrutamiento cebolla para condicionar el reenvío al secreto de pago del receptor, sin publicar cada transferencia en la cadena base.';

  @override
  String get insightsLightningSimpleStage1Title =>
      'Abrir una cuenta compartida';

  @override
  String get insightsLightningSimpleStage1Text =>
      'Un canal bloquea bitcoin en una transacción on-chain. Con una cartera Lightning de autocustodia controlas tus claves; algunas carteras gestionan los canales por ti.';

  @override
  String get insightsLightningSimpleStage2Title => 'Enviar sats por la red';

  @override
  String get insightsLightningSimpleStage2Text =>
      'Los pagos actualizan los saldos de los canales. No necesitas un canal directo con cada persona: un pago puede viajar por canales conectados, con pequeñas comisiones de enrutamiento.';

  @override
  String get insightsLightningSimpleStage3Title => 'Liquidar en Bitcoin';

  @override
  String get insightsLightningSimpleStage3Text =>
      'Cerrar el canal devuelve los saldos finales on-chain. Entre la apertura y el cierre pueden ocurrir muchos pagos sin una transacción on-chain separada cada vez.';

  @override
  String get insightsLightningTechnicalStage1Title => 'Financiar un canal';

  @override
  String get insightsLightningTechnicalStage1Text =>
      'Una transacción de financiación suele crear una salida multifirma 2-de-2. Las transacciones de compromiso representan los saldos de los pares; los mecanismos de revocación disuaden de publicar estados obsoletos.';

  @override
  String get insightsLightningTechnicalStage2Title =>
      'Actualizar y enrutar off-chain';

  @override
  String get insightsLightningTechnicalStage2Text =>
      'Los pares intercambian actualizaciones de estado firmadas. Los HTLC multihop enlazan transferencias condicionales entre canales; el preimagen del receptor permite la liquidación por la ruta. Las comisiones y la liquidez direccional limitan los caminos.';

  @override
  String get insightsLightningTechnicalStage3Title =>
      'Cerrar y ejecutar on-chain';

  @override
  String get insightsLightningTechnicalStage3Text =>
      'Un cierre cooperativo liquida los saldos acordados. Un cierre unilateral publica una transacción de compromiso y puede implicar bloqueos temporales y transacciones adicionales, con comisiones on-chain y gasto diferido.';

  @override
  String get insightsLightningSimpleRouting =>
      'Alice puede pagar a una tienda a través de un relay conectado. El relay reenvía el pago: no recibe el dinero de la tienda como propio.';

  @override
  String get insightsLightningTechnicalRouting =>
      'Un pago multihop desplaza saldos locales en cada canal. Las condiciones HTLC coordinan la liquidación; el enrutamiento cebolla limita la visión de cada nodo de reenvío, pero no garantiza el anonimato.';

  @override
  String get insightsLightningTradeoffTitle => 'Las contrapartidas';

  @override
  String get insightsLightningSimpleTradeoff =>
      'Rápido no significa garantizado: una ruta necesita suficiente saldo gastable en la dirección correcta. Los pagos pueden fallar y las comisiones varían. Los canales de autocustodia requieren vigilancia (o una watchtower); un cierre forzado puede retrasar el acceso a los fondos. Una cartera de custodia añade confianza en su proveedor.';

  @override
  String get insightsLightningTechnicalTradeoff =>
      'El éxito depende de la liquidez direccional de los canales, pares alcanzables y restricciones de ruta. Recibir requiere liquidez entrante. Los usuarios sin custodia deben vigilar compromisos revocados o delegar la vigilancia en una watchtower. Los saldos en custodia son derechos frente a un proveedor, no fondos de canal controlados de forma independiente.';

  @override
  String get insightsLightningResources => 'Recursos de Lightning';

  @override
  String get insightsLightningSpeedTitle => 'Velocidad';

  @override
  String get insightsLightningSpeedText =>
      'Los pagos Lightning suelen completarse en segundos; la confirmación on-chain depende de la inclusión en un bloque.';

  @override
  String get insightsLightningFeesTitle => 'Comisiones';

  @override
  String get insightsLightningFeesText =>
      'Las comisiones de enrutamiento suelen ser pequeñas, no siempre cero. Abrir y cerrar canales incurre en comisiones on-chain.';

  @override
  String get insightsLightningBestSuitedTitle => 'Más adecuado para';

  @override
  String get insightsLightningBestSuitedText =>
      'Pagos frecuentes y pequeños. Las transferencias grandes pueden verse limitadas por la liquidez disponible en la ruta.';

  @override
  String get insightsLightningAlice => 'Alice';

  @override
  String get insightsLightningRelay => 'Relay';

  @override
  String get insightsLightningShop => 'Tienda';

  @override
  String get insightsLightningSimpleAliceDetail => 'Tu cartera';

  @override
  String get insightsLightningSimpleRelayDetail => 'Cartera conectada';

  @override
  String get insightsLightningSimpleShopDetail => 'Recibe tus sats';

  @override
  String get insightsLightningTechnicalAliceDetail => 'Emisor';

  @override
  String get insightsLightningTechnicalRelayDetail => 'Nodo de reenvío';

  @override
  String get insightsLightningTechnicalShopDetail => 'Receptor';

  @override
  String get insightsLightningSimpleChannel1 => 'Canal 1';

  @override
  String get insightsLightningSimpleChannel2 => 'Canal 2';

  @override
  String get insightsLightningTechnicalChannel1 => 'HTLC · salto 1';

  @override
  String get insightsLightningTechnicalChannel2 => 'HTLC · salto 2';

  @override
  String get insightsLightningSimpleDiagramNote =>
      'No se necesita un canal directo de Alice a la tienda';

  @override
  String get insightsLightningTechnicalDiagramNote =>
      'Actualizaciones off-chain · ejecución on-chain';

  @override
  String get insightsLightningDiagramAria =>
      'Alice paga a una tienda a través de un relay usando dos canales Lightning conectados';

  @override
  String get authPasswordChangeStartFailed =>
      'El servidor pidió una contraseña nueva pero no inició el cambio. Vuelve a iniciar sesión.';

  @override
  String get authPasswordChangeExpired =>
      'Se acabó el tiempo para elegir una contraseña nueva. Vuelve a iniciar sesión con tu contraseña temporal.';

  @override
  String get authPasswordChangeFailed =>
      'No se pudo guardar tu nueva contraseña. Inténtalo de nuevo.';

  @override
  String get passwordChangeRequiredTitle => 'Elige una contraseña nueva';

  @override
  String get passwordChangeRequiredDescription =>
      'Has iniciado sesión con una contraseña temporal de tu administrador. Elige tu propia contraseña para continuar.';

  @override
  String get passwordPolicyHint =>
      'Al menos 8 caracteres con una mayúscula, una minúscula, un dígito y un símbolo. Debe ser distinta de la contraseña temporal.';

  @override
  String get passwordChangeRequiredSubmit => 'Guardar y continuar';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get deleteAccountTitle => '¿Eliminar tu cuenta?';

  @override
  String get deleteAccountDescription =>
      'Esto elimina de forma permanente tu cuenta y todos sus datos: cartera, monederos, transacciones, conexiones con exchanges y ajustes. No se puede deshacer.';

  @override
  String get deleteAccountTwoFactorCode =>
      'Código del autenticador o de recuperación';

  @override
  String get deleteAccountTwoFactorCodeOptional =>
      'Código del autenticador (si tienes doble factor)';

  @override
  String get deleteAccountConfirm => 'Eliminar definitivamente';

  @override
  String get deleteAccountInvalidCredentials =>
      'La contraseña o el código de doble factor no es correcto.';

  @override
  String get deleteAccountFailed =>
      'No se pudo eliminar tu cuenta. Inténtalo de nuevo.';

  @override
  String get deleteAccountSuccess =>
      'Tu cuenta y todos sus datos se han eliminado.';

  @override
  String get administration => 'Administración';

  @override
  String get adminUsers => 'Usuarios';

  @override
  String get adminMarketFeeds => 'Noticias e índice de miedo y codicia';

  @override
  String get adminMarketFeedsDescription =>
      'Muestra titulares de bitcoin y el índice de sentimiento del mercado de servicios de terceros. Desactívalo para que el servidor solo contacte con tu API de Esplora y las fuentes de precios.';

  @override
  String get adminForbidden => 'Solo los administradores pueden hacer esto.';

  @override
  String get adminLoadUsersFailed => 'No se pudieron cargar los usuarios.';

  @override
  String get adminActionFailed =>
      'No se pudo guardar el cambio. Inténtalo de nuevo.';

  @override
  String get adminLoadSettingsFailed =>
      'No se pudieron cargar los ajustes de la instancia.';

  @override
  String get adminSaveSettingsFailed =>
      'No se pudieron guardar los ajustes de la instancia.';

  @override
  String get adminTemporaryPasswordTitle => 'Contraseña temporal';

  @override
  String get adminTemporaryPasswordNote =>
      'Esta contraseña solo se muestra una vez. Compártela de forma segura: el usuario deberá elegir una nueva al iniciar sesión por primera vez.';

  @override
  String get adminCopyPassword => 'Copiar contraseña';

  @override
  String get adminAddUser => 'Añadir usuario';

  @override
  String get adminAddUserDescription =>
      'La cuenta recibe una contraseña temporal que tú entregas. El usuario elige su propia contraseña al iniciar sesión por primera vez.';

  @override
  String get adminAdministrator => 'Administrador';

  @override
  String get adminAdministratorDescription =>
      'Puede gestionar usuarios y ajustes de la instancia.';

  @override
  String get adminCreateUser => 'Crear usuario';

  @override
  String get adminResetPassword => 'Restablecer contraseña';

  @override
  String adminResetPasswordConfirm(String email) {
    return '¿Emitir una nueva contraseña temporal para $email? Su contraseña actual dejará de funcionar y deberá elegir una nueva en el próximo inicio de sesión.';
  }

  @override
  String get adminDeleteUser => 'Eliminar usuario';

  @override
  String adminDeleteUserConfirm(String email) {
    return '¿Eliminar $email definitivamente? Se eliminarán todos sus datos (cartera, monederos, transacciones, conexiones con exchanges y ajustes). No se puede deshacer.';
  }

  @override
  String get adminRoleGranted => 'El usuario ahora es administrador.';

  @override
  String get adminRoleRemoved => 'El usuario ya no es administrador.';

  @override
  String get adminUserDeleted => 'Se eliminaron el usuario y todos sus datos.';

  @override
  String get adminYou => 'Tú';

  @override
  String get adminBadgeAdmin => 'Admin';

  @override
  String get adminBadgeMustChangePassword => 'Debe cambiar la contraseña';

  @override
  String get adminBadgeTwoFactor => '2FA';

  @override
  String get adminUserActions => 'Acciones del usuario';

  @override
  String get adminMakeAdmin => 'Hacer administrador';

  @override
  String get adminRemoveAdmin => 'Quitar administrador';

  @override
  String get desktopStartingTitle => 'Iniciando Hodler';

  @override
  String get desktopStartingBody =>
      'Configurando el servidor local y la base de datos. El primer inicio puede tardar un momento.';

  @override
  String get desktopStagePreparing => 'Preparando…';

  @override
  String get desktopStageInitializingDatabase =>
      'Inicializando la base de datos local…';

  @override
  String get desktopStageStartingDatabase =>
      'Iniciando la base de datos local…';

  @override
  String get desktopStageStartingApi => 'Iniciando el servidor de Hodler…';

  @override
  String get desktopStageWaitingForServer =>
      'Esperando a que el servidor esté listo…';

  @override
  String get desktopStageStopping => 'Deteniendo el servidor local…';

  @override
  String get desktopStartupFailedTitle => 'Hodler no pudo iniciarse';

  @override
  String get desktopStartupFailedBody => 'El servidor local no se inició.';

  @override
  String get desktopLogsLabel => 'Los registros se guardan en:';

  @override
  String get desktopRetry => 'Reintentar';

  @override
  String get desktopQuit => 'Salir';

  @override
  String get desktopUpdateAvailable => 'Actualización disponible';

  @override
  String desktopUpdateAvailableWithVersion(String version) {
    return 'Hodler $version está disponible.';
  }

  @override
  String get desktopUpdateUpgrade => 'Actualizar';

  @override
  String get desktopUpdateDownloading => 'Descargando actualización…';

  @override
  String get desktopUpdateInstalling => 'Instalando actualización…';

  @override
  String get desktopUpdateRestarting =>
      'Hodler se reiniciará para terminar la actualización.';

  @override
  String get desktopUpdateFailed =>
      'No se pudo instalar la actualización. Reinténtalo o descárgala desde GitHub Releases.';

  @override
  String get desktopUpdateRetry => 'Reintentar';

  @override
  String get desktopCheckForUpdates => 'Buscar actualizaciones';

  @override
  String get desktopUpToDate => 'Hodler está actualizado';

  @override
  String get desktopCheckingForUpdates => 'Buscando actualizaciones…';

  @override
  String get desktopUpdatesDescription =>
      'Hodler busca actualizaciones de escritorio en GitHub Releases.';

  @override
  String get updates => 'Actualizaciones';
}
