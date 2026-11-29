import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot_editor/domain/usecases/update_spot.dart';

import '../../../../helpers/fake_spot_editor_repository.dart';
import '../../../../helpers/spot_draft_fixtures.dart';

void main() {
  late FakeSpotEditorRepository repository;
  late UpdateSpot updateSpot;

  setUp(() {
    repository = FakeSpotEditorRepository();
    updateSpot = UpdateSpot(repository);
  });

  test('met à jour le spot demandé avec le brouillon nettoyé', () async {
    final draft = buildDraft(address: ' 2 rue de la Paix ');

    await updateSpot('s1', draft, authorId: 'uid');

    final saved = repository.updated.single;
    expect(saved.spotId, 's1');
    expect(saved.authorId, 'uid');
    expect(saved.draft.address, '2 rue de la Paix');
  });

  test('refuse un brouillon invalide sans rien écrire', () async {
    final draft = buildDraft(title: 'ab');

    final result = updateSpot('s1', draft, authorId: 'uid');

    await expectLater(result, throwsArgumentError);
    expect(repository.updated, isEmpty);
  });
}
