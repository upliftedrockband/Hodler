import 'biometric_service_contract.dart';
import 'biometric_service_stub.dart'
    if (dart.library.io) 'biometric_service_mobile.dart'
    if (dart.library.js_interop) 'biometric_service_web.dart';

export 'biometric_service_contract.dart';

/// Creates the platform-specific biometric backend.
///
/// Android uses `local_auth`; the web uses the platform authenticator exposed
/// through WebAuthn. Unsupported platforms fall back to a no-op service.
BiometricService createBiometricService() => createPlatformBiometricService();
