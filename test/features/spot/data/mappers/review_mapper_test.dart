import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot/data/mappers/review_mapper.dart';
import 'package:spotshare/features/spot/data/models/review_dto.dart';
import 'package:spotshare/features/spot/domain/entities/rating.dart';
import 'package:spotshare/features/spot/domain/entities/review_highlight.dart';
import 'package:spotshare/features/spot/domain/entities/spot_review.dart';

void main() {
  final createdAt = DateTime(2026, 11);
  final updatedAt = DateTime(2026, 11, 2);

  ReviewDto dto(int? rating) => ReviewDto(
    authorId: 'u1',
    rating: rating,
    text: 'Super',
    createdAt: createdAt,
    updatedAt: updatedAt,
    replyCount: 2,
  );

  test('convertit un DTO valide en entité', () {
    expect(
      dto(4).toEntity(),
      SpotReview(
        authorId: 'u1',
        rating: Rating(4),
        text: 'Super',
        createdAt: createdAt,
        updatedAt: updatedAt,
        replyCount: 2,
      ),
    );
  });

  test('rating 0, 6 ou absent donne null', () {
    expect(dto(0).toEntity(), isNull);
    expect(dto(6).toEntity(), isNull);
    expect(dto(null).toEntity(), isNull);
  });

  test('garde les points forts connus et les photos', () {
    final review = ReviewDto(
      authorId: 'u1',
      rating: 5,
      text: '',
      createdAt: createdAt,
      updatedAt: updatedAt,
      replyCount: 0,
      highlights: const ['calm', 'unknown', 'view'],
      photoUrls: const ['https://example.com/a.jpg'],
    ).toEntity()!;

    expect(review.highlights, [ReviewHighlight.calm, ReviewHighlight.view]);
    expect(review.photos, ['https://example.com/a.jpg']);
  });
}
