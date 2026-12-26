import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/providers/app_database_provider.dart';
import 'package:spotshare/core/providers/submit_controller.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot_editor/data/datasources/pending_spot_local_data_source.dart';
import 'package:spotshare/features/spot_editor/data/repositories/local_pending_spot_repository.dart';
import 'package:spotshare/features/spot_editor/domain/entities/address_suggestion.dart';
import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';
import 'package:spotshare/features/spot_editor/domain/repositories/pending_spot_repository.dart';
import 'package:spotshare/features/spot_editor/domain/usecases/confirm_pending_location.dart';
import 'package:spotshare/features/spot_editor/domain/usecases/publish_spot.dart';
import 'package:spotshare/features/spot_editor/domain/usecases/queue_spot.dart';
import 'package:spotshare/features/spot_editor/domain/usecases/sync_pending_spots.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

final pendingSpotRepositoryProvider = Provider<PendingSpotRepository>(
  (ref) => LocalPendingSpotRepository(
    PendingSpotLocalDataSource(
      ref.watch(appDatabaseProvider),
      getApplicationDocumentsDirectory,
    ),
  ),
);

final queueSpotProvider = Provider(
  (ref) => QueueSpot(
    ref.watch(pendingSpotRepositoryProvider),
    ref.watch(spotEditorRepositoryProvider),
  ),
);

final publishSpotProvider = Provider(
  (ref) => PublishSpot(
    ref.watch(spotEditorRepositoryProvider),
    ref.watch(createSpotProvider),
    ref.watch(queueSpotProvider),
  ),
);

final syncPendingSpotsProvider = Provider(
  (ref) => SyncPendingSpots(
    ref.watch(pendingSpotRepositoryProvider),
    ref.watch(spotEditorRepositoryProvider),
    ref.watch(geocodingRepositoryProvider),
  ),
);

final confirmPendingLocationProvider = Provider(
  (ref) => ConfirmPendingLocation(ref.watch(pendingSpotRepositoryProvider)),
);

// Les spots en attente de l'utilisateur connecté (la file de l'appareil peut en contenir d'un autre compte).
final pendingSpotsProvider = StreamProvider<List<PendingSpot>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref
      .watch(pendingSpotRepositoryProvider)
      .watch()
      .map(
        (spots) => [
          for (final spot in spots)
            if (spot.authorId == userId) spot,
        ],
      );
});

// État du bouton « Enregistrer hors ligne ».
final queueSpotControllerProvider =
    AsyncNotifierProvider.autoDispose<SubmitController, void>(
      SubmitController.new,
    );

// Publie la file d'attente. Gardé en vie par SpotShareApp : il tourne au démarrage,
// puis à chaque retour du réseau ou changement d'utilisateur. Valeur : nombre de spots publiés au dernier passage.
final pendingSpotsSyncProvider = AsyncNotifierProvider<PendingSpotsSync, int>(
  PendingSpotsSync.new,
);

class PendingSpotsSync extends AsyncNotifier<int> {
  // Délai avant de réessayer quand l'appareil se dit connecté mais que l'envoi ne passe pas.
  static const retryDelay = Duration(minutes: 1);

  Future<void> _previousRun = Future.value();

  @override
  Future<int> build() {
    // ref.watch : build est relancé dès que le réseau ou l'utilisateur change.
    final isOnline = ref.watch(isOnlineProvider).value ?? false;
    final userId = ref.watch(currentUserIdProvider);
    if (!isOnline || userId == null) return Future.value(0);
    _retryWhileWaiting();
    final sync = ref.read(syncPendingSpotsProvider);
    // Un passage à la fois : deux envois simultanés du même spot se gêneraient.
    final run = _previousRun.then(
      (_) => sync(
        authorId: userId,
        languageCode: LocaleSettings.currentLocale.languageCode,
      ),
    );
    _previousRun = run.then<void>((_) {}, onError: (_) {});
    return run;
  }

  // Un Wi-Fi sans internet ne prévient pas quand internet revient : tant qu'un spot attend, on réessaie régulièrement.
  void _retryWhileWaiting() {
    Timer? timer;
    ref.onDispose(() => timer?.cancel());
    ref.listen(pendingSpotsProvider, (_, spots) {
      final isWaiting = (spots.value ?? const []).any(
        (spot) => spot.status == PendingSpotStatus.waiting,
      );
      if (isWaiting) {
        timer ??= Timer(retryDelay, ref.invalidateSelf);
      } else {
        timer?.cancel();
        timer = null;
      }
    }, fireImmediately: true);
  }

  // L'utilisateur a choisi l'adresse d'un spot à placer : il peut partir, on relance la publication.
  Future<void> confirmLocation(
    PendingSpot spot,
    AddressSuggestion choice,
  ) async {
    await ref.read(confirmPendingLocationProvider)(spot, choice);
    ref.invalidateSelf();
  }

  // Remet un spot refusé en attente, puis relance la publication.
  Future<void> retry(String spotId) async {
    await ref
        .read(pendingSpotRepositoryProvider)
        .setStatus(spotId, PendingSpotStatus.waiting);
    ref.invalidateSelf();
  }
}
