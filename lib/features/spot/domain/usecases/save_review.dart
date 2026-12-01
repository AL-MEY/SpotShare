import 'package:spotshare/features/spot/domain/entities/rating.dart';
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
  }) => _repository.saveReview(
    spotId: spotId,
    userId: userId,
    rating: rating,
    text: text.trim(),
    isNew: isNew,
  );
}
