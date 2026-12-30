import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/firebase_failure.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';

final offlineWriterProvider = Provider<OfflineWriter>(
  (ref) => OfflineWriter(() => ref.read(isOnlineNowProvider)),
);

// Firestore applique une écriture sur l'appareil tout de suite et garde l'envoi en file d'attente.
// Mais son Future attend le serveur : sans réseau, l'écran resterait en chargement.
class OfflineWriter {
  const OfflineWriter(this._isOnline, {this._patience = defaultPatience});

  // Un Wi-Fi sans internet se dit « en ligne » : passé ce délai, on n'attend plus la réponse.
  static const defaultPatience = Duration(seconds: 5);

  final bool Function() _isOnline;
  final Duration _patience;

  // [undo] s'exécute si le serveur refuse l'écriture, même quand on ne l'attendait plus.
  Future<void> call(
    Future<void> Function() write, {
    Future<void> Function()? undo,
  }) async {
    final sent = _send(write, undo);
    if (!_isOnline()) return sent.ignore();
    await sent.timeout(_patience, onTimeout: () {});
  }

  Future<void> _send(
    Future<void> Function() write,
    Future<void> Function()? undo,
  ) async {
    try {
      await write();
    } on Object catch (e) {
      await undo?.call();
      throw failureFrom(e);
    }
  }
}
