import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

bool _isOnline(List<ConnectivityResult> results) =>
    results.isNotEmpty && results.any((r) => r != ConnectivityResult.none);

/// true = a network interface is available, false = offline.
///
/// Note: connectivity_plus reports whether a network is *connected*, not
/// whether the internet is reachable (captive portals, dead Wi-Fi). Real
/// request failures should still be handled by your ApiClient error path.
final isOnlineProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();
  yield _isOnline(await connectivity.checkConnectivity());
  yield* connectivity.onConnectivityChanged.map(_isOnline).distinct();
});
