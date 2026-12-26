import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_save_result.dart';
import 'package:spotshare/features/spot_editor/domain/usecases/create_spot.dart';
import 'package:spotshare/features/spot_editor/domain/usecases/publish_spot.dart';
import 'package:spotshare/features/spot_editor/domain/usecases/queue_spot.dart';

import '../../../../helpers/fake_pending_spot_repository.dart';
import '../../../../helpers/fake_spot_editor_repository.dart';
import '../../../../helpers/spot_draft_fixtures.dart';

void main() {
  late FakeSpotEditorRepository editor;
  late FakePendingSpotRepository queue;
  late PublishSpot publishSpot;

  setUp(() {
    editor = FakeSpotEditorRepository()..nextId = 'abc';
    queue = FakePendingSpotRepository();
    publishSpot = PublishSpot(
      editor,
      CreateSpot(editor),
      QueueSpot(queue, editor),
    );
  });

  test('publie le spot quand le réseau répond', () async {
    final result = await publishSpot(buildDraft(), authorId: 'uid');

    expect(result, isA<SpotSaved>());
    expect(result.spotId, 'abc');
    expect(editor.created.single.spotId, 'abc');
    expect(queue.spots, isEmpty);
  });

  test('met le spot en file, avec le même id, si le réseau échoue', () async {
    editor.failingSpots['abc'] = const NetworkFailure();

    final result = await publishSpot(buildDraft(), authorId: 'uid');

    expect(result, isA<SpotQueued>());
    final pending = queue.spots.single;
    expect(pending.spotId, 'abc');
    expect(pending.authorId, 'uid');
    expect(pending.status, PendingSpotStatus.waiting);
  });

  test('un refus du serveur n\'est pas mis en file', () async {
    editor.failure = const PermissionFailure();

    final result = publishSpot(buildDraft(), authorId: 'uid');

    await expectLater(result, throwsA(isA<PermissionFailure>()));
    expect(queue.spots, isEmpty);
  });
}
