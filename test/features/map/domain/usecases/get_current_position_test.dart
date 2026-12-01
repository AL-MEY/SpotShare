import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/map/domain/usecases/get_current_position.dart';

import '../../../../helpers/fake_location_repository.dart';

void main() {
  test('renvoie la position du repository', () async {
    final repository = FakeLocationRepository();

    final position = await GetCurrentPosition(repository)();

    expect(position, FakeLocationRepository.paris);
    expect(repository.requests, 1);
  });

  test('laisse remonter la Failure du repository', () {
    final repository = FakeLocationRepository(
      failure: const LocationDeniedFailure(),
    );

    expect(
      GetCurrentPosition(repository)(),
      throwsA(isA<LocationDeniedFailure>()),
    );
  });
}
