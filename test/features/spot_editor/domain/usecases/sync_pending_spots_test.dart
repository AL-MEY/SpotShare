import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';
import 'package:spotshare/features/spot_editor/domain/usecases/sync_pending_spots.dart';

import '../../../../helpers/fake_geocoding_repository.dart';
import '../../../../helpers/fake_pending_spot_repository.dart';
import '../../../../helpers/fake_spot_editor_repository.dart';
import '../../../../helpers/spot_draft_fixtures.dart';

void main() {
  late FakeSpotEditorRepository editor;
  late FakeGeocodingRepository geocoding;

  setUp(() {
    editor = FakeSpotEditorRepository();
    geocoding = FakeGeocodingRepository(address: '5 quai Voltaire, Paris');
  });

  // Lance la synchronisation de « uid » sur la file donnée.
  Future<(int, FakePendingSpotRepository)> sync(List<PendingSpot> spots) async {
    final queue = FakePendingSpotRepository(spots);
    final published = await SyncPendingSpots(queue, editor, geocoding)(
      authorId: 'uid',
      languageCode: 'fr',
    );
    return (published, queue);
  }

  test('publie les spots en attente dans l\'ordre et vide la file', () async {
    final (published, queue) = await sync([
      buildPending(),
      buildPending(spotId: 'p2'),
    ]);

    expect(published, 2);
    expect(editor.created.map((s) => s.spotId), ['p1', 'p2']);
    expect(editor.created.first.authorId, 'uid');
    expect(queue.spots, isEmpty);
  });

  test('laisse les spots d\'un autre compte et ceux déjà en échec', () async {
    final others = [
      buildPending(authorId: 'someone-else'),
      buildPending(spotId: 'p2', status: PendingSpotStatus.failed),
    ];

    final (published, queue) = await sync(others);

    expect(published, 0);
    expect(editor.created, isEmpty);
    expect(queue.spots, others);
  });

  test(
    'cherche l\'adresse qui manquait au moment de la mise en attente',
    () async {
      await sync([buildPending(draft: buildDraft(address: ''))]);

      expect(geocoding.reversed.single.position, paris);
      expect(editor.created.single.draft.address, '5 quai Voltaire, Paris');
    },
  );

  test('ne cherche pas une adresse déjà saisie', () async {
    await sync([buildPending()]);

    expect(geocoding.reversed, isEmpty);
    expect(editor.created.single.draft.address, '1 rue de Rivoli, Paris');
  });

  test(
    'ne renvoie pas un spot déjà publié, il sort seulement de la file',
    () async {
      editor.existing.add('p1');

      final (published, queue) = await sync([buildPending()]);

      expect(published, 1);
      expect(editor.created, isEmpty);
      expect(queue.spots, isEmpty);
    },
  );

  test('sans réseau, s\'arrête et garde toute la file en attente', () async {
    editor.failure = const NetworkFailure();
    final spots = [buildPending(), buildPending(spotId: 'p2')];

    final (published, queue) = await sync(spots);

    expect(published, 0);
    expect(queue.spots, spots);
  });

  test(
    'un refus marque le spot en échec et laisse passer les suivants',
    () async {
      editor.failingSpots['p1'] = const PermissionFailure();

      final (published, queue) = await sync([
        buildPending(),
        buildPending(spotId: 'p2'),
      ]);

      expect(published, 1);
      expect(queue.spots.single.spotId, 'p1');
      expect(queue.spots.single.status, PendingSpotStatus.failed);
      expect(editor.created.single.spotId, 'p2');
    },
  );
}
