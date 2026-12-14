import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Service monitoring network connectivity for CineStream.
class CineStreamConnectivityService {
  CineStreamConnectivityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  bool _isOnlineResult(List<ConnectivityResult> results) {
    if (results.isEmpty) return false;
    return results.any((r) => r != ConnectivityResult.none);
  }

  /// Checks current connectivity status.
  Future<bool> isConnected() async {
    try {
      final results = await _connectivity.checkConnectivity();
      return _isOnlineResult(results);
    } catch (_) {
      // Fallback to true in unit test or unsupported environments
      return true;
    }
  }

  /// Stream of network availability changes.
  Stream<bool> get onConnectivityChanged {
    try {
      return _connectivity.onConnectivityChanged.map(_isOnlineResult);
    } catch (_) {
      return Stream.value(true);
    }
  }
}

/// Provider for connectivity service.
final cineStreamConnectivityServiceProvider =
    Provider<CineStreamConnectivityService>((ref) {
  return CineStreamConnectivityService();
});

/// Stream provider for live online/offline state.
final isOnlineProvider = StreamProvider<bool>((ref) {
  final service = ref.watch(cineStreamConnectivityServiceProvider);
  return service.onConnectivityChanged;
});

