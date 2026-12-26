import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft.dart';
import 'package:spotshare/features/spot_editor/domain/usecases/queue_spot.dart';

import '../../../../helpers/fake_pending_spot_repository.dart';
import '../../../../helpers/fake_spot_editor_repository.dart';
import '../../../../helpers/spot_draft_fixtures.dart';

void main() {
  late FakePendingSpotRepository queue;
  late FakeSpotEditorRepository editor;
  late QueueSpot queueSpot;
  final now = DateTime(2026, 11, 29, 10);

  setUp(() {
    queue = FakePendingSpotRepository();
    editor = FakeSpotEditorRepository()..nextId = 'offline-1';
    queueSpot = QueueSpot(queue, editor, now: () => now);
  });

  test(
    'met le brouillon nettoyé en file, avec un id fixé tout de suite',
    () async {
      final draft = buildDraft(
        title: '  Café du coin ',
        tags: const ['#Calme'],
      );

      final pending = await queueSpot(draft, authorId: 'uid');

      expect(pending.spotId, 'offline-1');
      expect(pending.authorId, 'uid');
      expect(pending.queuedAt, now);
      expect(pending.status, PendingSpotStatus.waiting);
      expect(pending.draft.title, 'Café du coin');
      expect(pending.draft.tags, ['calme']);
      expect(queue.spots, [pending]);
    },
  );

  test(
    'accepte une adresse vide : elle sera trouvée à la publication',
    () async {
      await queueSpot(buildDraft(address: ''), authorId: 'uid');

      expect(queue.spots.single.draft.address, isEmpty);
    },
  );

  test('garde l\'id d\'un envoi direct qui vient d\'échouer', () async {
    final pending = await queueSpot(
      buildDraft(),
      authorId: 'uid',
      spotId: 'direct-1',
    );

    expect(pending.spotId, 'direct-1');
  });

  test('n\'écrit rien sur le serveur', () async {
    await queueSpot(buildDraft(), authorId: 'uid');

    expect(editor.created, isEmpty);
  });

  test('refuse un brouillon invalide sans le mettre en file', () {
    expect(
      () => queueSpot(buildDraft(media: const []), authorId: 'uid'),
      throwsArgumentError,
    );
    expect(queue.spots, isEmpty);
  });

  test('une adresse tapée sans position attend d\'être placée', () async {
    final draft = SpotDraft(
      title: 'Belvédère',
      category: buildDraft().category,
      address: ' place du tertre ',
      media: buildDraft().media,
    );

    final pending = await queueSpot(draft, authorId: 'uid');

    expect(pending.status, PendingSpotStatus.needsLocation);
    expect(pending.draft.address, 'place du tertre');
    expect(pending.draft.location, isNull);
  });

  test('refuse un spot sans adresse ni position', () {
    final draft = SpotDraft(
      title: 'Belvédère',
      category: buildDraft().category,
      media: buildDraft().media,
    );

    expect(() => queueSpot(draft, authorId: 'uid'), throwsArgumentError);
    expect(queue.spots, isEmpty);
  });
}
