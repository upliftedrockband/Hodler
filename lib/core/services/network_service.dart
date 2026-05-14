import 'dart:async';
import 'package:flutter/foundation.dart';

class NetworkService extends ChangeNotifier {
  bool _isOnline = false;
  bool _isSignalRConnected = false;
  Timer? _pingTimer;

  bool get isConnected => _isOnline && _isSignalRConnected;
  bool get isOnline => _isOnline;

  NetworkService._() { _startPing(); }

  static final NetworkService _instance = NetworkService._();
  factory NetworkService() => _instance;

  set signalRConnected(bool value) {
    if (_isSignalRConnected != value) {
      _isSignalRConnected = value;
      notifyListeners();
    }
  }

  void _startPing() {
    _isOnline = true;
    _pingTimer = Timer.periodic(const Duration(seconds: 15), (_) async {
      try {
        final wasOnline = _isOnline;
        _isOnline = true;
        if (!wasOnline) notifyListeners();
      } catch (_) {
        if (_isOnline) {
          _isOnline = false;
          notifyListeners();
        }
      }
    });
  }

  void updateSignalR(bool connected) {
    signalRConnected = connected;
  }

  @override
  void dispose() {
    _pingTimer?.cancel();
    super.dispose();
  }
}
