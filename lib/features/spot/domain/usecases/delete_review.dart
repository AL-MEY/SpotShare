import 'package:spotshare/features/spot/domain/repositories/review_repository.dart';

class DeleteReview {
  const DeleteReview(this._repository);

  final ReviewRepository _repository;

  Future<void> call({required String spotId, required String userId}) =>
      _repository.deleteReview(spotId: spotId, userId: userId);
}
