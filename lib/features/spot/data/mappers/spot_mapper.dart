import 'package:spotshare/features/spot/data/models/spot_dto.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/entities/rating_distribution.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot/domain/entities/spot_media.dart';

extension SpotDtoMapper on SpotDto {
  // Null si un champ requis manque : spot mal formé écarté plutôt que de casser le flux.
  Spot? toEntity() {
    final title = this.title;
    final category = this.category;
    final address = this.address;
    final location = this.location;
    final authorId = this.authorId;
    if (title == null ||
        category == null ||
        address == null ||
        location == null ||
        authorId == null) {
      return null;
    }
    return Spot(
      id: id,
      title: title,
      description: description ?? '',
      category: spotCategoryNamed(category),
      address: address,
      location: GeoPosition(
        latitude: location.latitude,
        longitude: location.longitude,
      ),
      media: [for (final m in media) ?m.toEntity()],
      tags: tags,
      authorId: authorId,
      createdAt: createdAt,
      averageRating: averageRating,
      ratingCount: ratingCount,
      favoriteCount: favoriteCount,
      ratingDistribution: RatingDistribution(
        oneStar: ratingDistribution[1] ?? 0,
        twoStars: ratingDistribution[2] ?? 0,
        threeStars: ratingDistribution[3] ?? 0,
        fourStars: ratingDistribution[4] ?? 0,
        fiveStars: ratingDistribution[5] ?? 0,
      ),
    );
  }
}

SpotCategory spotCategoryNamed(String name) => SpotCategory.values.firstWhere(
  (c) => c.name == name,
  orElse: () => SpotCategory.other,
);

extension SpotMediaDtoMapper on SpotMediaDto {
  // Null pour un média mal formé : ignoré plutôt que de casser tout le spot.
  SpotMedia? toEntity() => switch (this) {
    SpotMediaDto(type: 'photo', :final url?) => SpotPhoto(url: url),
    SpotMediaDto(
      type: 'video',
      :final url?,
      :final thumbnailUrl?,
      :final durationMs?,
    ) =>
      SpotVideo(
        url: url,
        thumbnailUrl: thumbnailUrl,
        duration: Duration(milliseconds: durationMs),
      ),
    _ => null,
  };
}
