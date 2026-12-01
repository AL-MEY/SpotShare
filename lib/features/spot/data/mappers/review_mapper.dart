import 'package:spotshare/features/spot/data/models/review_dto.dart';
import 'package:spotshare/features/spot/domain/entities/rating.dart';
import 'package:spotshare/features/spot/domain/entities/review_highlight.dart';
import 'package:spotshare/features/spot/domain/entities/spot_review.dart';

extension ReviewDtoMapper on ReviewDto {
  // Null si la note est absente ou hors bornes : avis mal formé écarté.
  SpotReview? toEntity() {
    final value = rating;
    if (value == null || value < Rating.min || value > Rating.max) return null;
    return SpotReview(
      authorId: authorId,
      rating: Rating(value),
      text: text,
      createdAt: createdAt,
      updatedAt: updatedAt,
      replyCount: replyCount,
      highlights: [for (final id in highlights) ?ReviewHighlight.fromId(id)],
      photos: photoUrls,
    );
  }
}
