import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/providers/submit_controller.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/data/datasources/comment_remote_data_source.dart';
import 'package:spotshare/features/spot/data/datasources/rating_remote_data_source.dart';
import 'package:spotshare/features/spot/data/datasources/review_remote_data_source.dart';
import 'package:spotshare/features/spot/data/datasources/spot_author_remote_data_source.dart';
import 'package:spotshare/features/spot/data/datasources/spot_remote_data_source.dart';
import 'package:spotshare/features/spot/data/repositories/firebase_comment_repository.dart';
import 'package:spotshare/features/spot/data/repositories/firebase_rating_repository.dart';
import 'package:spotshare/features/spot/data/repositories/firebase_review_repository.dart';
import 'package:spotshare/features/spot/data/repositories/firebase_spot_author_repository.dart';
import 'package:spotshare/features/spot/data/repositories/firebase_spot_repository.dart';
import 'package:spotshare/features/spot/domain/entities/rating.dart';
import 'package:spotshare/features/spot/domain/entities/review_reply.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_author.dart';
import 'package:spotshare/features/spot/domain/entities/spot_comment.dart';
import 'package:spotshare/features/spot/domain/entities/spot_review.dart';
import 'package:spotshare/features/spot/domain/repositories/comment_repository.dart';
import 'package:spotshare/features/spot/domain/repositories/rating_repository.dart';
import 'package:spotshare/features/spot/domain/repositories/review_repository.dart';
import 'package:spotshare/features/spot/domain/repositories/spot_author_repository.dart';
import 'package:spotshare/features/spot/domain/repositories/spot_repository.dart';
import 'package:spotshare/features/spot/domain/usecases/add_comment.dart';
import 'package:spotshare/features/spot/domain/usecases/add_reply.dart';
import 'package:spotshare/features/spot/domain/usecases/delete_comment.dart';
import 'package:spotshare/features/spot/domain/usecases/delete_reply.dart';
import 'package:spotshare/features/spot/domain/usecases/delete_review.dart';
import 'package:spotshare/features/spot/domain/usecases/rate_spot.dart';
import 'package:spotshare/features/spot/domain/usecases/save_review.dart';
import 'package:spotshare/features/spot/presentation/providers/review_page.dart';
import 'package:video_player/video_player.dart';

final spotRepositoryProvider = Provider<SpotRepository>(
  (ref) =>
      FirebaseSpotRepository(SpotRemoteDataSource(FirebaseFirestore.instance)),
);

final ratingRepositoryProvider = Provider<RatingRepository>(
  (ref) => FirebaseRatingRepository(
    RatingRemoteDataSource(FirebaseFirestore.instance),
  ),
);

final commentRepositoryProvider = Provider<CommentRepository>(
  (ref) => FirebaseCommentRepository(
    CommentRemoteDataSource(FirebaseFirestore.instance),
  ),
);

final reviewRepositoryProvider = Provider<ReviewRepository>(
  (ref) => FirebaseReviewRepository(
    ReviewRemoteDataSource(FirebaseFirestore.instance),
  ),
);

final spotAuthorRepositoryProvider = Provider<SpotAuthorRepository>(
  (ref) => FirebaseSpotAuthorRepository(
    SpotAuthorRemoteDataSource(FirebaseFirestore.instance),
  ),
);

// Fabrique du lecteur vidéo, surchargée en test (pas de lecteur natif sous flutter test).
final videoControllerFactoryProvider =
    Provider<VideoPlayerController Function(Uri url)>(
      (ref) => VideoPlayerController.networkUrl,
    );

final rateSpotProvider = Provider(
  (ref) => RateSpot(ref.watch(ratingRepositoryProvider)),
);

final addCommentProvider = Provider(
  (ref) => AddComment(ref.watch(commentRepositoryProvider)),
);

final deleteCommentProvider = Provider(
  (ref) => DeleteComment(ref.watch(commentRepositoryProvider)),
);

final saveReviewProvider = Provider(
  (ref) => SaveReview(ref.watch(reviewRepositoryProvider)),
);

final deleteReviewProvider = Provider(
  (ref) => DeleteReview(ref.watch(reviewRepositoryProvider)),
);

final addReplyProvider = Provider(
  (ref) => AddReply(ref.watch(reviewRepositoryProvider)),
);

final deleteReplyProvider = Provider(
  (ref) => DeleteReply(ref.watch(reviewRepositoryProvider)),
);

final spotProvider = StreamProvider.autoDispose.family<Spot, String>(
  (ref, spotId) => ref.watch(spotRepositoryProvider).watchSpot(spotId),
  retry: (_, _) => null,
);

// Compteurs et geohash (écrits par le serveur) neutralisés : pas de rebuild quand seuls eux changent.
Spot withoutServerFields(Spot spot) => spot.copyWith(
  averageRating: 0,
  ratingCount: 0,
  commentCount: 0,
  favoriteCount: 0,
  clearGeohash: true,
);

final spotContentProvider = Provider.autoDispose
    .family<AsyncValue<Spot>, String>(
      (ref, spotId) => ref.watch(
        spotProvider(spotId).select((s) => s.whenData(withoutServerFields)),
      ),
    );

final spotAuthorProvider = StreamProvider.autoDispose
    .family<SpotAuthor?, String>(
      (ref, userId) =>
          ref.watch(spotAuthorRepositoryProvider).watchAuthor(userId),
      retry: (_, _) => null,
    );

// Firestore émet l'écriture locale tout de suite (latency compensation) : pas d'état optimiste à gérer ici.
final myRatingProvider = StreamProvider.autoDispose.family<Rating?, String>((
  ref,
  spotId,
) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(null);
  return ref
      .watch(ratingRepositoryProvider)
      .watchMyRating(spotId: spotId, userId: userId);
}, retry: (_, _) => null);

final commentsLimitProvider = NotifierProvider.autoDispose
    .family<CommentsLimit, int, String>(CommentsLimit.new);

class CommentsLimit extends Notifier<int> {
  CommentsLimit(this.spotId);

  static const pageSize = 20;

  final String spotId;

  @override
  int build() => pageSize;

  void showMore() => state += pageSize;
}

final commentsProvider = StreamProvider.autoDispose
    .family<List<SpotComment>, String>((ref, spotId) {
      final limit = ref.watch(commentsLimitProvider(spotId));
      return ref
          .watch(commentRepositoryProvider)
          .watchComments(spotId, limit: limit);
    }, retry: (_, _) => null);

final rateSpotControllerProvider =
    AsyncNotifierProvider.autoDispose<SubmitController, void>(
      SubmitController.new,
    );

final commentComposerControllerProvider =
    AsyncNotifierProvider.autoDispose<SubmitController, void>(
      SubmitController.new,
    );

final deleteCommentControllerProvider =
    AsyncNotifierProvider.autoDispose<SubmitController, void>(
      SubmitController.new,
    );

final myReviewProvider = StreamProvider.autoDispose.family<SpotReview?, String>(
  (ref, spotId) {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return Stream.value(null);
    return ref
        .watch(reviewRepositoryProvider)
        .watchMyReview(spotId: spotId, userId: userId);
  },
  retry: (_, _) => null,
);

final reviewsLimitProvider = NotifierProvider.autoDispose
    .family<ReviewsLimit, int, String>(ReviewsLimit.new);

class ReviewsLimit extends Notifier<int> {
  ReviewsLimit(this.spotId);

  static const pageSize = 20;

  final String spotId;

  @override
  int build() => pageSize;

  void showMore() => state += pageSize;
}

// Page brute renvoyée par Firestore, mon avis compris.
final reviewsProvider = StreamProvider.autoDispose
    .family<List<SpotReview>, String>((ref, spotId) {
      final limit = ref.watch(reviewsLimitProvider(spotId));
      return ref
          .watch(reviewRepositoryProvider)
          .watchReviews(spotId, limit: limit);
    }, retry: (_, _) => null);

// hasMore se décide sur la page brute, avant d'en retirer mon avis.
final reviewPageProvider = Provider.autoDispose
    .family<AsyncValue<ReviewPage>, String>((ref, spotId) {
      final userId = ref.watch(currentUserIdProvider);
      final limit = ref.watch(reviewsLimitProvider(spotId));
      // whenData perdrait la page pendant un « Voir plus » : on la garde, isLoading se lit sur reviewsProvider.
      return ref.watch(
        reviewsProvider(spotId).select(
          (reviews) => reviews.when(
            skipLoadingOnReload: true,
            data: (raw) => AsyncData(
              ReviewPage(
                ids: [
                  for (final review in raw)
                    if (review.authorId != userId) review.authorId,
                ],
                hasMore: raw.length >= limit,
              ),
            ),
            error: AsyncError.new,
            loading: AsyncLoading.new,
          ),
        ),
      );
    });

typedef ReviewKey = ({String spotId, String reviewId});

final reviewProvider = Provider.autoDispose.family<SpotReview?, ReviewKey>(
  (ref, key) => ref.watch(
    reviewsProvider(key.spotId).select(
      (reviews) =>
          reviews.value?.where((r) => r.authorId == key.reviewId).firstOrNull,
    ),
  ),
);

final repliesLimitProvider = NotifierProvider.autoDispose
    .family<RepliesLimit, int, ReviewKey>(RepliesLimit.new);

class RepliesLimit extends Notifier<int> {
  RepliesLimit(this.key);

  static const pageSize = 20;

  final ReviewKey key;

  @override
  int build() => pageSize;

  void showMore() => state += pageSize;
}

final repliesProvider = StreamProvider.autoDispose
    .family<List<ReviewReply>, ReviewKey>((ref, key) {
      final limit = ref.watch(repliesLimitProvider(key));
      return ref
          .watch(reviewRepositoryProvider)
          .watchReplies(
            spotId: key.spotId,
            reviewId: key.reviewId,
            limit: limit,
          );
    }, retry: (_, _) => null);

final saveReviewControllerProvider =
    AsyncNotifierProvider.autoDispose<SubmitController, void>(
      SubmitController.new,
    );

final deleteReviewControllerProvider =
    AsyncNotifierProvider.autoDispose<SubmitController, void>(
      SubmitController.new,
    );

final deleteReplyControllerProvider =
    AsyncNotifierProvider.autoDispose<SubmitController, void>(
      SubmitController.new,
    );

// Un contrôleur par avis : répondre à un avis ne met pas les autres en chargement.
final replyControllerProvider = AsyncNotifierProvider.autoDispose
    .family<ReplyController, void, String>(ReplyController.new);

class ReplyController extends SubmitController {
  ReplyController(this.reviewId);

  final String reviewId;
}
