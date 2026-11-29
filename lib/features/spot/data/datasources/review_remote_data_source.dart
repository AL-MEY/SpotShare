import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:spotshare/features/spot/data/models/review_dto.dart';
import 'package:spotshare/features/spot/data/models/review_reply_dto.dart';

class ReviewRemoteDataSource {
  ReviewRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _reviews(String spotId) =>
      _firestore.collection('spots/$spotId/reviews');

  CollectionReference<Map<String, dynamic>> _replies(
    String spotId,
    String reviewId,
  ) => _reviews(spotId).doc(reviewId).collection('replies');

  Stream<List<ReviewDto>> watchReviews(String spotId, int limit) =>
      _reviews(spotId)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .snapshots()
          .map((q) => q.docs.map(ReviewDto.fromFirestore).toList());

  Stream<ReviewDto?> watchReview(String spotId, String userId) =>
      _reviews(spotId)
          .doc(userId)
          .snapshots()
          .map((s) => s.exists ? ReviewDto.fromFirestore(s) : null);

  Future<void> createReview(
    String spotId,
    String userId,
    int rating,
    String text,
  ) => _reviews(spotId).doc(userId).set({
    'rating': rating,
    'text': text,
    'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  });

  // Pas de createdAt : il doit rester celui de la création.
  Future<void> updateReview(
    String spotId,
    String userId,
    int rating,
    String text,
  ) => _reviews(spotId).doc(userId).update({
    'rating': rating,
    'text': text,
    'updatedAt': FieldValue.serverTimestamp(),
  });

  Future<void> deleteReview(String spotId, String userId) =>
      _reviews(spotId).doc(userId).delete();

  Stream<List<ReviewReplyDto>> watchReplies(
    String spotId,
    String reviewId,
    int limit,
  ) => _replies(spotId, reviewId)
      .orderBy('createdAt')
      .limit(limit)
      .snapshots()
      .map((q) => q.docs.map(ReviewReplyDto.fromFirestore).toList());

  Future<void> addReply(
    String spotId,
    String reviewId,
    String authorId,
    String text,
  ) => _replies(spotId, reviewId).add({
    'authorId': authorId,
    'text': text,
    'createdAt': FieldValue.serverTimestamp(),
  });

  Future<void> deleteReply(String spotId, String reviewId, String replyId) =>
      _replies(spotId, reviewId).doc(replyId).delete();
}
