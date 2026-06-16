import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

/// Provides connectivity status (online/offline) and listens for changes.
class ConnectivityProvider extends ChangeNotifier {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  bool _isOnline = true;
  bool _isInitialized = false;

  bool get isOnline => _isOnline;
  bool get isOffline => !_isOnline;
  bool get isInitialized => _isInitialized;

  ConnectivityProvider() {
    _init();
  }

  Future<void> _init() async {
    await checkConnectivity();
    _subscription =
        _connectivity.onConnectivityChanged.listen(_onConnectivityChanged);
    _isInitialized = true;
    notifyListeners();
  }

  void _onConnectivityChanged(List<ConnectivityResult> results) {
    _isOnline = _hasConnection(results);
    notifyListeners();
  }

  bool _hasConnection(List<ConnectivityResult> results) {
    if (results.isEmpty) return false;
    return results.any((r) =>
        r != ConnectivityResult.none && r != ConnectivityResult.bluetooth);
  }

  /// Check current connectivity. Call when you need an up-to-date status.
  Future<bool> checkConnectivity() async {
    final results = await _connectivity.checkConnectivity();
    _isOnline = _hasConnection(results);
    _isInitialized = true;
    notifyListeners();
    return _isOnline;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
