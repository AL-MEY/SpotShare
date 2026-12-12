import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/spot/domain/repositories/favorite_repository.dart';
import 'package:spotshare/features/spot/domain/usecases/set_favorite.dart';

class _MockFavoriteRepository extends Mock implements FavoriteRepository {}

void main() {
  late _MockFavoriteRepository repository;

  setUp(() => repository = _MockFavoriteRepository());

  test('transmet le choix au repository', () async {
    when(
      () => repository.setFavorite(spotId: 's1', userId: 'u1', favorite: true),
    ).thenAnswer((_) async {});

    await SetFavorite(repository)(spotId: 's1', userId: 'u1', favorite: true);

    verify(
      () => repository.setFavorite(spotId: 's1', userId: 'u1', favorite: true),
    ).called(1);
  });

  test('laisse remonter la Failure du repository', () {
    when(
      () => repository.setFavorite(spotId: 's1', userId: 'u1', favorite: false),
    ).thenAnswer((_) async => throw const NetworkFailure());

    expect(
      SetFavorite(repository)(spotId: 's1', userId: 'u1', favorite: false),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
