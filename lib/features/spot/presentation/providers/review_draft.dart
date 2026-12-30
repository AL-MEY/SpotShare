import 'package:spotshare/core/collection/list_equals.dart';
import 'package:spotshare/features/spot/domain/entities/review_highlight.dart';
import 'package:spotshare/features/spot/domain/entities/review_photo_draft.dart';
import 'package:spotshare/features/spot/domain/entities/spot_review.dart';

class ReviewDraft {
  const ReviewDraft({
    this.rating = 0,
    this.highlights = const [],
    this.photos = const [],
  });

  factory ReviewDraft.fromReview(SpotReview review) => ReviewDraft(
    rating: review.rating.value,
    highlights: review.highlights,
    photos: [for (final url in review.photos) PublishedReviewPhoto(url)],
  );

  final int rating;
  final List<ReviewHighlight> highlights;
  final List<ReviewPhotoDraft> photos;

  bool get hasRating => rating > 0;

  bool get canAddHighlight => highlights.length < SpotReview.maxHighlights;

  // Une nouvelle photo doit d'abord être envoyée dans Storage : impossible sans réseau.
  bool get hasNewPhotos => photos.any((photo) => photo is NewReviewPhoto);

  int get photoRoom => SpotReview.maxPhotos - photos.length;

  bool matches(SpotReview review, String text) =>
      review.rating.value == rating &&
      review.text == text &&
      listEquals(review.highlights, highlights) &&
      listEquals(review.photos, [
        for (final photo in photos)
          if (photo case PublishedReviewPhoto(:final url)) url,
      ]) &&
      !hasNewPhotos;

  ReviewDraft copyWith({
    int? rating,
    List<ReviewHighlight>? highlights,
    List<ReviewPhotoDraft>? photos,
  }) => ReviewDraft(
    rating: rating ?? this.rating,
    highlights: highlights ?? this.highlights,
    photos: photos ?? this.photos,
  );

  @override
  bool operator ==(Object other) =>
      other is ReviewDraft &&
      other.rating == rating &&
      listEquals(other.highlights, highlights) &&
      listEquals(other.photos, photos);

  @override
  int get hashCode =>
      Object.hash(rating, Object.hashAll(highlights), Object.hashAll(photos));
}
