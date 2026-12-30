import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/features/spot/data/models/favorite_dto.dart';

extension FavoriteDtoMapper on FavoriteDto {
  FavoriteRow toRow(String userId) => FavoriteRow(
    userId: userId,
    spotId: spotId,
    createdAtMicros: (createdAt ?? DateTime.now()).microsecondsSinceEpoch,
  );
}
