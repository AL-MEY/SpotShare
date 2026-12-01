import 'package:spotshare/features/spot/domain/entities/rating.dart';
import 'package:spotshare/features/spot/domain/entities/review_highlight.dart';
import 'package:spotshare/features/spot/domain/entities/review_photo_draft.dart';
import 'package:spotshare/features/spot/domain/entities/spot_review.dart';
import 'package:spotshare/features/spot/domain/repositories/review_repository.dart';

class SaveReview {
  const SaveReview(this._repository);

  final ReviewRepository _repository;

  Future<void> call({
    required String spotId,
    required String userId,
    required Rating rating,
    required String text,
    required bool isNew,
    List<ReviewHighlight> highlights = const [],
    List<ReviewPhotoDraft> photos = const [],
  }) {
    if (highlights.length > SpotReview.maxHighlights) {
      throw ArgumentError.value(
        highlights,
        'highlights',
        'trop de points forts',
      );
    }
    if (photos.length > SpotReview.maxPhotos) {
      throw ArgumentError.value(photos, 'photos', 'trop de photos');
    }
    return _repository.saveReview(
      spotId: spotId,
      userId: userId,
      rating: rating,
      text: text.trim(),
      isNew: isNew,
      highlights: highlights.toSet().toList(),
      photos: photos,
    );
  }
}
