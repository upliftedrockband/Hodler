import 'biometric_service_contract.dart';
import 'biometric_service_stub.dart'
    if (dart.library.io) 'biometric_service_mobile.dart';

export 'biometric_service_contract.dart';

/// Creates the platform-specific biometric backend.
///
/// Biometric login is mobile-only. Browsers fall back to the unsupported stub,
/// so the setting can never be enabled on web.
BiometricService createBiometricService() => createPlatformBiometricService();
