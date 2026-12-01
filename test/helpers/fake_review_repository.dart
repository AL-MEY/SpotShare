import 'dart:async';

import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/spot/domain/entities/rating.dart';
import 'package:spotshare/features/spot/domain/entities/review_highlight.dart';
import 'package:spotshare/features/spot/domain/entities/review_photo_draft.dart';
import 'package:spotshare/features/spot/domain/entities/review_query.dart';
import 'package:spotshare/features/spot/domain/entities/review_reply.dart';
import 'package:spotshare/features/spot/domain/entities/spot_review.dart';
import 'package:spotshare/features/spot/domain/repositories/review_repository.dart';

class FakeReviewRepository implements ReviewRepository {
  FakeReviewRepository([List<SpotReview>? reviews]) : _reviews = reviews ?? [];

  List<SpotReview> _reviews;
  SpotReview? _myReview;
  final _replies = <String, List<ReviewReply>>{};
  Failure? failure;
  // Si non nul, chaque écriture l'attend avant d'être journalisée.
  Completer<void>? gate;
  // true : watchMyReview n'émet rien, comme un flux encore en chargement.
  bool myReviewPending = false;
  // true : watchReplies n'émet rien, comme un fil encore en chargement.
  bool repliesPending = false;
  // true : saveReview émet l'avis avant gate puis l'annule s'il échoue (compensation de latence).
  bool latencyCompensation = false;
  final saved =
      <
        ({
          int rating,
          String text,
          bool isNew,
          List<ReviewHighlight> highlights,
          List<ReviewPhotoDraft> photos,
        })
      >[];
  final deletedReviews = <String>[];
  final addedReplies = <({String reviewId, String text})>[];
  final deletedReplies = <String>[];
  final requestedLimits = <int>[];
  final requestedQueries = <ReviewQuery>[];
  final _reviewsController = StreamController<List<SpotReview>>.broadcast();
  final _myReviewController = StreamController<SpotReview?>.broadcast();
  final _repliesController =
      StreamController<(String, List<ReviewReply>)>.broadcast();

  Future<void> dispose() => Future.wait([
    _reviewsController.close(),
    _myReviewController.close(),
    _repliesController.close(),
  ]);

  void emit(List<SpotReview> reviews) {
    _reviews = reviews;
    _reviewsController.add(reviews);
  }

  void emitMyReview(SpotReview? review) {
    _myReview = review;
    _myReviewController.add(review);
  }

  void emitReplies(String reviewId, List<ReviewReply> replies) {
    _replies[reviewId] = replies;
    _repliesController.add((reviewId, replies));
  }

  Future<void> _beforeWrite() async {
    final failure = this.failure;
    if (failure != null) throw failure;
    await gate?.future;
  }

  @override
  Stream<List<SpotReview>> watchReviews(
    String spotId, {
    required int limit,
    ReviewQuery query = const ReviewQuery(),
  }) async* {
    requestedLimits.add(limit);
    requestedQueries.add(query);
    final failure = this.failure;
    if (failure != null) throw failure;
    yield _apply(_reviews, limit, query);
    yield* _reviewsController.stream.map((r) => _apply(r, limit, query));
  }

  List<SpotReview> _apply(
    List<SpotReview> reviews,
    int limit,
    ReviewQuery query,
  ) {
    final kept = reviews
        .where((r) => query.filter.ratings.contains(r.rating.value))
        .toList();
    if (query.sort == ReviewSort.best) {
      final indexed = kept.indexed.toList()
        ..sort((a, b) {
          final byRating = b.$2.rating.value.compareTo(a.$2.rating.value);
          return byRating != 0 ? byRating : a.$1.compareTo(b.$1);
        });
      return [for (final (_, r) in indexed) r].take(limit).toList();
    }
    return kept.take(limit).toList();
  }

  @override
  Stream<SpotReview?> watchMyReview({
    required String spotId,
    required String userId,
  }) async* {
    final failure = this.failure;
    if (failure != null) throw failure;
    if (!myReviewPending) yield _myReview;
    yield* _myReviewController.stream;
  }

  @override
  Future<void> saveReview({
    required String spotId,
    required String userId,
    required Rating rating,
    required String text,
    required bool isNew,
    List<ReviewHighlight> highlights = const [],
    List<ReviewPhotoDraft> photos = const [],
  }) async {
    if (latencyCompensation) {
      return _saveWithLatencyCompensation(
        userId,
        rating,
        text,
        isNew,
        highlights,
        photos,
      );
    }
    await _beforeWrite();
    saved.add((
      rating: rating.value,
      text: text,
      isNew: isNew,
      highlights: highlights,
      photos: photos,
    ));
  }

  Future<void> _saveWithLatencyCompensation(
    String userId,
    Rating rating,
    String text,
    bool isNew,
    List<ReviewHighlight> highlights,
    List<ReviewPhotoDraft> photos,
  ) async {
    final previous = _myReview;
    final now = DateTime(2026, 11, 29);
    emitMyReview(
      SpotReview(
        authorId: userId,
        rating: rating,
        text: text,
        createdAt: previous?.createdAt ?? now,
        updatedAt: now,
        replyCount: previous?.replyCount ?? 0,
        highlights: highlights,
        photos: [
          for (final photo in photos)
            switch (photo) {
              PublishedReviewPhoto(:final url) => url,
              NewReviewPhoto(:final path) => 'file://$path',
            },
        ],
      ),
    );
    await gate?.future;
    final failure = this.failure;
    if (failure != null) {
      // Firestore annule l'écriture refusée : la valeur précédente revient.
      emitMyReview(previous);
      throw failure;
    }
    saved.add((
      rating: rating.value,
      text: text,
      isNew: isNew,
      highlights: highlights,
      photos: photos,
    ));
  }

  @override
  Future<void> deleteReview({
    required String spotId,
    required String userId,
  }) async {
    await _beforeWrite();
    deletedReviews.add(userId);
  }

  @override
  Stream<List<ReviewReply>> watchReplies({
    required String spotId,
    required String reviewId,
    required int limit,
  }) async* {
    final failure = this.failure;
    if (failure != null) throw failure;
    if (!repliesPending) {
      yield (_replies[reviewId] ?? const []).take(limit).toList();
    }
    yield* _repliesController.stream
        .where((e) => e.$1 == reviewId)
        .map((e) => e.$2.take(limit).toList());
  }

  @override
  Future<void> addReply({
    required String spotId,
    required String reviewId,
    required String authorId,
    required String text,
  }) async {
    await _beforeWrite();
    addedReplies.add((reviewId: reviewId, text: text));
  }

  @override
  Future<void> deleteReply({
    required String spotId,
    required String reviewId,
    required String replyId,
  }) async {
    await _beforeWrite();
    deletedReplies.add(replyId);
  }
}
