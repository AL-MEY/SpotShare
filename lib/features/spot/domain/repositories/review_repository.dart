import 'package:spotshare/features/spot/domain/entities/rating.dart';
import 'package:spotshare/features/spot/domain/entities/review_highlight.dart';
import 'package:spotshare/features/spot/domain/entities/review_photo_draft.dart';
import 'package:spotshare/features/spot/domain/entities/review_query.dart';
import 'package:spotshare/features/spot/domain/entities/review_reply.dart';
import 'package:spotshare/features/spot/domain/entities/spot_review.dart';

abstract interface class ReviewRepository {
  Stream<List<SpotReview>> watchReviews(
    String spotId, {
    required int limit,
    ReviewQuery query = const ReviewQuery(),
  });

  Stream<SpotReview?> watchMyReview({
    required String spotId,
    required String userId,
  });

  Future<void> saveReview({
    required String spotId,
    required String userId,
    required Rating rating,
    required String text,
    required bool isNew,
    List<ReviewHighlight> highlights = const [],
    List<ReviewPhotoDraft> photos = const [],
  });

  Future<void> deleteReview({required String spotId, required String userId});

  Stream<List<ReviewReply>> watchReplies({
    required String spotId,
    required String reviewId,
    required int limit,
  });

  Future<void> addReply({
    required String spotId,
    required String reviewId,
    required String authorId,
    required String text,
  });

  Future<void> deleteReply({
    required String spotId,
    required String reviewId,
    required String replyId,
  });
}
