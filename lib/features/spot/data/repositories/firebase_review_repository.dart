import 'package:spotshare/core/error/firebase_failure.dart';
import 'package:spotshare/features/spot/data/datasources/review_remote_data_source.dart';
import 'package:spotshare/features/spot/data/mappers/review_mapper.dart';
import 'package:spotshare/features/spot/data/mappers/review_reply_mapper.dart';
import 'package:spotshare/features/spot/domain/entities/rating.dart';
import 'package:spotshare/features/spot/domain/entities/review_reply.dart';
import 'package:spotshare/features/spot/domain/entities/spot_review.dart';
import 'package:spotshare/features/spot/domain/repositories/review_repository.dart';

class FirebaseReviewRepository implements ReviewRepository {
  const FirebaseReviewRepository(this._remote);

  final ReviewRemoteDataSource _remote;

  @override
  Stream<List<SpotReview>> watchReviews(String spotId, {required int limit}) =>
      _remote
          .watchReviews(spotId, limit)
          .map((dtos) => dtos.map((d) => d.toEntity()).nonNulls.toList())
          .handleError((Object e) => throw failureFrom(e));

  @override
  Stream<SpotReview?> watchMyReview({
    required String spotId,
    required String userId,
  }) => _remote
      .watchReview(spotId, userId)
      .map((dto) => dto?.toEntity())
      .handleError((Object e) => throw failureFrom(e));

  @override
  Future<void> saveReview({
    required String spotId,
    required String userId,
    required Rating rating,
    required String text,
    required bool isNew,
  }) async {
    try {
      if (isNew) {
        await _remote.createReview(spotId, userId, rating.value, text);
      } else {
        await _remote.updateReview(spotId, userId, rating.value, text);
      }
    } on Object catch (e) {
      throw failureFrom(e);
    }
  }

  @override
  Future<void> deleteReview({
    required String spotId,
    required String userId,
  }) async {
    try {
      await _remote.deleteReview(spotId, userId);
    } on Object catch (e) {
      throw failureFrom(e);
    }
  }

  @override
  Stream<List<ReviewReply>> watchReplies({
    required String spotId,
    required String reviewId,
    required int limit,
  }) => _remote
      .watchReplies(spotId, reviewId, limit)
      .map((dtos) => dtos.map((d) => d.toEntity()).nonNulls.toList())
      .handleError((Object e) => throw failureFrom(e));

  @override
  Future<void> addReply({
    required String spotId,
    required String reviewId,
    required String authorId,
    required String text,
  }) async {
    try {
      await _remote.addReply(spotId, reviewId, authorId, text);
    } on Object catch (e) {
      throw failureFrom(e);
    }
  }

  @override
  Future<void> deleteReply({
    required String spotId,
    required String reviewId,
    required String replyId,
  }) async {
    try {
      await _remote.deleteReply(spotId, reviewId, replyId);
    } on Object catch (e) {
      throw failureFrom(e);
    }
  }
}
