import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_providers.dart';

/// true = a network is available, false = offline. Backed by
/// core_package's [ConnectivityService] (the same source as the app-wide
/// offline banner), so there is a single connectivity source of truth.
///
/// Note: this reports whether a network is *connected*, not whether the
/// internet is reachable (captive portals, dead Wi-Fi). Real request
/// failures should still be handled by your ApiClient error path.
final isOnlineProvider = StreamProvider<bool>((ref) async* {
  final service = ref.watch(connectivityServiceProvider);
  yield await service.isConnected;
  yield* service.onConnectivityChanged.distinct();
});
