import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Notifier that manages the active internet status of the user's device.
class ConnectivityNotifier extends StateNotifier<bool> {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription? _subscription;
  bool _isChecking = false;

  /// Constructor
  ConnectivityNotifier() : super(true) {
    _checkInitialConnectivity();
    _subscription = _connectivity.onConnectivityChanged.listen((result) {
      _updateStatus(result);
    });
  }

  Future<void> _checkInitialConnectivity() async {
    final result = await _connectivity.checkConnectivity();
    await _updateStatus(result);
  }

  Future<void> _updateStatus(dynamic result) async {
    if (_isChecking) return;
    _isChecking = true;

    // connectivity_plus v5/v6 returns List<ConnectivityResult>, older versions returned ConnectivityResult.
    // We check and handle both dynamically to prevent runtime casting exceptions.
    bool hasInterface = false;
    if (result is List) {
      hasInterface = result.isNotEmpty && 
                     result.any((element) => element != ConnectivityResult.none);
    } else if (result is ConnectivityResult) {
      hasInterface = result != ConnectivityResult.none;
    }

    if (hasInterface) {
      if (kIsWeb) {
        state = true;
        _isChecking = false;
        return;
      }

      // Perform a quick host lookup to ensure actual internet access, not just a router connection
      try {
        final lookup = await InternetAddress.lookup('google.com')
            .timeout(const Duration(seconds: 4));
        state = lookup.isNotEmpty && lookup[0].rawAddress.isNotEmpty;
      } catch (_) {
        state = false;
      }
    } else {
      state = false;
    }
    _isChecking = false;
  }

  /// Forces a manual refresh of the connection state.
  Future<void> forceCheck() async {
    final result = await _connectivity.checkConnectivity();
    await _updateStatus(result);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

/// Provider exposing the active internet connection state.
/// Returns true if online (internet accessible), false if offline.
final connectivityProvider = StateNotifierProvider<ConnectivityNotifier, bool>((ref) {
  return ConnectivityNotifier();
});
