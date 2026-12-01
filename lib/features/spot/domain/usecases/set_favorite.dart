import 'package:spotshare/features/spot/domain/repositories/favorite_repository.dart';

class SetFavorite {
  const SetFavorite(this._repository);

  final FavoriteRepository _repository;

  Future<void> call({
    required String spotId,
    required String userId,
    required bool favorite,
  }) => _repository.setFavorite(
    spotId: spotId,
    userId: userId,
    favorite: favorite,
  );
}
