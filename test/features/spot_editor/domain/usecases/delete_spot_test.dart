import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/spot_editor/domain/usecases/delete_spot.dart';

import '../../../../helpers/fake_spot_editor_repository.dart';

void main() {
  late FakeSpotEditorRepository repository;
  late DeleteSpot deleteSpot;

  setUp(() {
    repository = FakeSpotEditorRepository();
    deleteSpot = DeleteSpot(repository);
  });

  test('supprime le spot demandé', () async {
    await deleteSpot('s1');

    expect(repository.deleted, ['s1']);
  });

  test('laisse passer la Failure du repository', () async {
    repository.failure = const PermissionFailure();

    final result = deleteSpot('s1');

    await expectLater(result, throwsA(isA<PermissionFailure>()));
    expect(repository.deleted, isEmpty);
  });
}
