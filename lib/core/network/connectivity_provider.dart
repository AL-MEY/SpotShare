import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final connectivityProvider = Provider<Connectivity>((ref) => Connectivity());

bool _isOnline(List<ConnectivityResult> results) =>
    results.any((result) => result != ConnectivityResult.none);

// Réseau sans forfait : on peut y télécharger des photos à l'avance.
bool _isOnWifi(List<ConnectivityResult> results) =>
    results.contains(ConnectivityResult.wifi) ||
    results.contains(ConnectivityResult.ethernet);

final isOnlineProvider = StreamProvider<bool>((ref) => _watch(ref, _isOnline));

final isOnWifiProvider = StreamProvider<bool>((ref) => _watch(ref, _isOnWifi));

// L'état actuel, puis chaque changement.
Stream<bool> _watch(Ref ref, bool Function(List<ConnectivityResult>) read) {
  final connectivity = ref.watch(connectivityProvider);
  final controller = StreamController<bool>();
  var changed = false;

  // Abonnement avant la vérification : un changement entre les deux serait perdu.
  final subscription = connectivity.onConnectivityChanged.listen(
    (results) {
      changed = true;
      if (!controller.isClosed) controller.add(read(results));
    },
    onError: (Object error, StackTrace stack) {
      if (!controller.isClosed) controller.addError(error, stack);
    },
  );
  connectivity.checkConnectivity().then(
    (results) {
      if (!changed && !controller.isClosed) controller.add(read(results));
    },
    onError: (Object error, StackTrace stack) {
      if (!controller.isClosed) controller.addError(error, stack);
    },
  );

  ref.onDispose(() {
    subscription.cancel();
    controller.close();
  });
  return controller.stream;
}

// En ligne tant que l'état est inconnu : rien n'est bloqué au démarrage.
final isOnlineNowProvider = Provider<bool>(
  (ref) => ref.watch(isOnlineProvider).value ?? true,
);
