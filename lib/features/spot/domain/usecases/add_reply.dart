import 'package:spotshare/features/spot/domain/repositories/review_repository.dart';

class AddReply {
  const AddReply(this._repository);

  final ReviewRepository _repository;

  Future<void> call({
    required String spotId,
    required String reviewId,
    required String authorId,
    required String text,
  }) => _repository.addReply(
    spotId: spotId,
    reviewId: reviewId,
    authorId: authorId,
    text: text.trim(),
  );
}
