import 'dart:convert';

import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/features/spot/data/mappers/spot_mapper.dart';
import 'package:spotshare/features/spot/data/models/spot_dto.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/entities/rating_distribution.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_media.dart';

extension SpotRowMapper on SpotRow {
  Spot toEntity() => Spot(
    id: id,
    title: title,
    description: description,
    category: spotCategoryNamed(category),
    address: address,
    location: GeoPosition(latitude: latitude, longitude: longitude),
    media: [
      for (final media in jsonDecode(mediaJson) as List<dynamic>)
        ?SpotMediaDto.fromMap(media as Map<String, dynamic>).toEntity(),
    ],
    tags: (jsonDecode(tagsJson) as List<dynamic>).cast<String>(),
    authorId: authorId,
    createdAt: DateTime.fromMicrosecondsSinceEpoch(createdAtMicros),
    averageRating: averageRating,
    ratingCount: ratingCount,
    favoriteCount: favoriteCount,
    ratingDistribution: RatingDistribution(
      oneStar: oneStar,
      twoStars: twoStars,
      threeStars: threeStars,
      fourStars: fourStars,
      fiveStars: fiveStars,
    ),
  );
}

extension SpotToRowMapper on Spot {
  // [geohash] n'existe pas dans l'entité : il ne sert qu'à chercher par zone.
  SpotRow toRow({required String? geohash}) => SpotRow(
    id: id,
    title: title,
    description: description,
    category: category.name,
    address: address,
    latitude: location.latitude,
    longitude: location.longitude,
    geohash: geohash,
    mediaJson: jsonEncode([for (final m in media) _mediaToJson(m)]),
    tagsJson: jsonEncode(tags),
    authorId: authorId,
    createdAtMicros: createdAt.microsecondsSinceEpoch,
    averageRating: averageRating,
    ratingCount: ratingCount,
    favoriteCount: favoriteCount,
    oneStar: ratingDistribution.oneStar,
    twoStars: ratingDistribution.twoStars,
    threeStars: ratingDistribution.threeStars,
    fourStars: ratingDistribution.fourStars,
    fiveStars: ratingDistribution.fiveStars,
  );
}

extension SpotDtoToRowMapper on SpotDto {
  // Null pour un spot mal formé : il n'entre pas dans la base.
  SpotRow? toRow() => toEntity()?.toRow(geohash: geohash);
}

// Mêmes champs que dans Firestore : SpotMediaDto.fromMap relit les deux.
Map<String, dynamic> _mediaToJson(SpotMedia media) => switch (media) {
  SpotPhoto(:final url) => {'type': 'photo', 'url': url},
  SpotVideo(:final url, :final thumbnailUrl, :final duration) => {
    'type': 'video',
    'url': url,
    'thumbnailUrl': thumbnailUrl,
    'durationMs': duration.inMilliseconds,
  },
};
