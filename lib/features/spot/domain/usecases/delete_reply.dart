import 'package:spotshare/features/spot/domain/repositories/review_repository.dart';

class DeleteReply {
  const DeleteReply(this._repository);

  final ReviewRepository _repository;

  Future<void> call({
    required String spotId,
    required String reviewId,
    required String replyId,
  }) => _repository.deleteReply(
    spotId: spotId,
    reviewId: reviewId,
    replyId: replyId,
  );
}
