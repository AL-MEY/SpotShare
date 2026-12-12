import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:spotshare/features/spot/data/models/review_dto.dart';
import 'package:spotshare/features/spot/data/models/review_reply_dto.dart';
import 'package:spotshare/features/spot/domain/entities/review_query.dart';

class ReviewRemoteDataSource {
  ReviewRemoteDataSource(this._firestore, this._storage);

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  CollectionReference<Map<String, dynamic>> _reviews(String spotId) =>
      _firestore.collection('spots/$spotId/reviews');

  CollectionReference<Map<String, dynamic>> _replies(
    String spotId,
    String reviewId,
  ) => _reviews(spotId).doc(reviewId).collection('replies');

  Stream<List<ReviewDto>> watchReviews(
    String spotId,
    int limit,
    ReviewQuery query,
  ) => _filtered(_reviews(spotId), query)
      .limit(limit)
      .snapshots()
      .map((q) => q.docs.map(ReviewDto.fromFirestore).toList());

  Query<Map<String, dynamic>> _filtered(
    CollectionReference<Map<String, dynamic>> reviews,
    ReviewQuery query,
  ) {
    final ratings = query.filter.ratings;
    return switch ((query.filter, query.sort)) {
      (ReviewFilter.all, ReviewSort.recent) => reviews.orderBy(
        'createdAt',
        descending: true,
      ),
      (ReviewFilter.all, ReviewSort.best) =>
        reviews
            .orderBy('rating', descending: true)
            .orderBy('createdAt', descending: true),
      (ReviewFilter.fiveStars || ReviewFilter.fourStars, _) =>
        reviews
            .where('rating', isEqualTo: ratings.single)
            .orderBy('createdAt', descending: true),
      (ReviewFilter.threeOrLess, ReviewSort.best) =>
        reviews
            .where('rating', isLessThanOrEqualTo: ratings.last)
            .orderBy('rating', descending: true)
            .orderBy('createdAt', descending: true),
      (ReviewFilter.threeOrLess, ReviewSort.recent) =>
        reviews
            .where('rating', whereIn: ratings)
            .orderBy('createdAt', descending: true),
    };
  }

  Stream<ReviewDto?> watchReview(String spotId, String userId) =>
      _reviews(spotId)
          .doc(userId)
          .snapshots()
          .map((s) => s.exists ? ReviewDto.fromFirestore(s) : null);

  Future<void> createReview(
    String spotId,
    String userId,
    Map<String, Object> content,
  ) => _reviews(spotId).doc(userId).set({
    ...content,
    'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  });

  // Pas de createdAt : il doit rester celui de la création.
  Future<void> updateReview(
    String spotId,
    String userId,
    Map<String, Object> content,
  ) =>
      _reviews(spotId)
          .doc(userId)
          .update({...content, 'updatedAt': FieldValue.serverTimestamp()});

  Future<void> deleteReview(String spotId, String userId) =>
      _reviews(spotId).doc(userId).delete();

  Future<String> uploadPhoto({
    required String spotId,
    required String userId,
    required String filePath,
    required String name,
  }) async {
    final extension = filePath.split('.').last.toLowerCase();
    final ref = _storage.ref('review_photos/$spotId/$userId/$name.$extension');
    await ref.putFile(
      File(filePath),
      SettableMetadata(
        contentType: 'image/${extension == 'jpg' ? 'jpeg' : extension}',
      ),
    );
    return ref.getDownloadURL();
  }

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
