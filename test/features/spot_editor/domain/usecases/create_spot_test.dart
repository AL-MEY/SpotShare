import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/spot_editor/domain/usecases/create_spot.dart';

import '../../../../helpers/fake_spot_editor_repository.dart';
import '../../../../helpers/spot_draft_fixtures.dart';

void main() {
  late FakeSpotEditorRepository repository;
  late CreateSpot createSpot;

  setUp(() {
    repository = FakeSpotEditorRepository();
    createSpot = CreateSpot(repository);
  });

  test('crée le spot avec un nouvel id et le renvoie', () async {
    repository.nextId = 'abc';

    final id = await createSpot(buildDraft(), authorId: 'uid');

    expect(id, 'abc');
    expect(repository.created.single.spotId, 'abc');
    expect(repository.created.single.authorId, 'uid');
  });

  test('réutilise l\'id fourni quand on rejoue un envoi', () async {
    const pendingId = 'pending-1';

    final id = await createSpot(
      buildDraft(),
      authorId: 'uid',
      spotId: pendingId,
    );

    expect(id, pendingId);
    expect(repository.created.single.spotId, pendingId);
  });

  test('enregistre le brouillon nettoyé', () async {
    final draft = buildDraft(title: '  Café  ', tags: const ['#Calme']);

    await createSpot(draft, authorId: 'uid');

    final saved = repository.created.single.draft;
    expect(saved.title, 'Café');
    expect(saved.tags, ['calme']);
  });

  test('refuse un brouillon invalide sans rien écrire', () async {
    final draft = buildDraft(media: const []);

    final result = createSpot(draft, authorId: 'uid');

    await expectLater(result, throwsArgumentError);
    expect(repository.created, isEmpty);
  });

  test('laisse passer la Failure du repository', () async {
    repository.failure = const NetworkFailure();

    final result = createSpot(buildDraft(), authorId: 'uid');

    await expectLater(result, throwsA(isA<NetworkFailure>()));
  });
}
