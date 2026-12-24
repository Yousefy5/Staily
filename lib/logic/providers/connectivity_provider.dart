import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Whether the phone has a network connection. With no [changes] stream (as in
/// widget tests) it always reports online.
class ConnectivityProvider extends ChangeNotifier {
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _offline = false;

  ConnectivityProvider({
    Stream<List<ConnectivityResult>>? changes,
    Future<List<ConnectivityResult>> Function()? check,
  }) {
    _subscription = changes?.listen(_update);
    check?.call().then(_update).catchError((Object error) {
      debugPrint('Connectivity check failed: $error');
    });
  }

  bool get isOffline => _offline;

  void _update(List<ConnectivityResult> results) {
    final offline = results.every((r) => r == ConnectivityResult.none);
    if (offline == _offline) return;
    _offline = offline;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
