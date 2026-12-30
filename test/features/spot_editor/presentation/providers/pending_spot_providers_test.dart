import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/pending_spot_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';

import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/fake_connectivity.dart';
import '../../../../helpers/fake_geocoding_repository.dart';
import '../../../../helpers/fake_pending_spot_repository.dart';
import '../../../../helpers/fake_spot_editor_repository.dart';
import '../../../../helpers/spot_draft_fixtures.dart';

void main() {
  late FakePendingSpotRepository queue;
  late FakeSpotEditorRepository editor;
  late FakeConnectivity connectivity;
  late FakeAuthRepository auth;

  ProviderContainer containerWith(List<PendingSpot> spots) {
    queue = FakePendingSpotRepository(spots);
    editor = FakeSpotEditorRepository();
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        connectivityProvider.overrideWithValue(connectivity),
        pendingSpotRepositoryProvider.overrideWithValue(queue),
        spotEditorRepositoryProvider.overrideWithValue(editor),
        geocodingRepositoryProvider.overrideWithValue(
          FakeGeocodingRepository(),
        ),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(queue.dispose);
    addTearDown(auth.dispose);
    // Un écouteur garde la synchronisation en vie, comme SpotShareApp.
    container.listen(pendingSpotsSyncProvider, (_, _) {});
    return container;
  }

  setUp(() {
    connectivity = FakeConnectivity();
    auth = FakeAuthRepository(FakeAuthRepository.user);
  });

  // Laisse passer l'état du réseau puis la synchronisation qu'il déclenche.
  Future<void> settle(ProviderContainer container) async {
    await pumpEventQueue();
    await container.read(pendingSpotsSyncProvider.future);
    await pumpEventQueue();
  }

  group('pendingSpotsSyncProvider', () {
    test('en ligne, publie la file au démarrage', () async {
      final container = containerWith([buildPending()]);

      await settle(container);

      expect(editor.created.single.spotId, 'p1');
      expect(queue.spots, isEmpty);
      expect(container.read(pendingSpotsSyncProvider).value, 1);
    });

    test(
      'hors ligne, ne publie rien, puis publie au retour du réseau',
      () async {
        connectivity = FakeConnectivity(online: false);
        final container = containerWith([buildPending()]);
        await settle(container);
        expect(editor.created, isEmpty);

        connectivity.setOnline(true);
        await settle(container);

        expect(editor.created.single.spotId, 'p1');
        expect(queue.spots, isEmpty);
      },
    );

    test('sans utilisateur connecté, ne publie rien', () async {
      auth = FakeAuthRepository();
      final container = containerWith([buildPending()]);

      await settle(container);

      expect(editor.created, isEmpty);
      expect(queue.spots, hasLength(1));
    });

    test('retry remet un spot refusé en attente et le publie', () async {
      final container = containerWith([
        buildPending(status: PendingSpotStatus.failed),
      ]);
      await settle(container);
      expect(editor.created, isEmpty);

      await container.read(pendingSpotsSyncProvider.notifier).retry('p1');
      await settle(container);

      expect(editor.created.single.spotId, 'p1');
      expect(queue.spots, isEmpty);
    });

    testWidgets('en ligne sans internet, réessaie jusqu\'à la publication', (
      tester,
    ) async {
      final container = containerWith([buildPending()]);
      editor.failure = const NetworkFailure();
      await tester.pump();
      await tester.pump();
      expect(queue.spots.single.status, PendingSpotStatus.waiting);

      // Internet revient, sans que l'appareil signale un changement de réseau.
      editor.failure = null;
      await tester.pump(PendingSpotsSync.retryDelay);
      await tester.pump();
      await container.read(pendingSpotsSyncProvider.future);

      expect(editor.created.single.spotId, 'p1');
      expect(queue.spots, isEmpty);
      await tester.pump();
    });

    test('un refus laisse le spot en échec dans la file', () async {
      final container = containerWith([buildPending()]);
      editor.failingSpots['p1'] = const PermissionFailure();

      await settle(container);

      expect(queue.spots.single.status, PendingSpotStatus.failed);
    });
  });

  test(
    'pendingSpotsProvider ne montre que les spots de l\'utilisateur connecté',
    () async {
      final container = containerWith([
        buildPending(status: PendingSpotStatus.failed),
        buildPending(spotId: 'p2', authorId: 'someone-else'),
      ]);
      container.listen(pendingSpotsProvider, (_, _) {});

      final spots = await container.read(pendingSpotsProvider.future);

      expect(spots.map((s) => s.spotId), ['p1']);
    },
  );
}
