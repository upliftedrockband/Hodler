import 'bitbox_connector_base.dart';
import 'bitbox_connector_stub.dart'
    if (dart.library.io) 'bitbox_connector_android.dart'
    if (dart.library.js_interop) 'bitbox_connector_web.dart'
    as platform;

export 'bitbox_connector_base.dart';

/// Picks the BitBox02 transport for the current platform.
BitBoxConnector createBitBoxConnector() =>
    platform.createPlatformBitBoxConnector();
