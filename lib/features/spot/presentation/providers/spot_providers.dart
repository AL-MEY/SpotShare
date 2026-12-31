import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:spotshare/core/network/offline_writer.dart';
import 'package:spotshare/core/providers/app_database_provider.dart';
import 'package:spotshare/core/providers/firebase_storage_provider.dart';
import 'package:spotshare/core/providers/image_picker_provider.dart';
import 'package:spotshare/core/providers/submit_controller.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/data/datasources/favorite_local_data_source.dart';
import 'package:spotshare/features/spot/data/datasources/favorite_remote_data_source.dart';
import 'package:spotshare/features/spot/data/datasources/review_remote_data_source.dart';
import 'package:spotshare/features/spot/data/datasources/spot_author_local_data_source.dart';
import 'package:spotshare/features/spot/data/datasources/spot_author_remote_data_source.dart';
import 'package:spotshare/features/spot/data/datasources/spot_local_data_source.dart';
import 'package:spotshare/features/spot/data/datasources/spot_remote_data_source.dart';
import 'package:spotshare/features/spot/data/repositories/firebase_favorite_repository.dart';
import 'package:spotshare/features/spot/data/repositories/firebase_review_repository.dart';
import 'package:spotshare/features/spot/data/repositories/firebase_spot_author_repository.dart';
import 'package:spotshare/features/spot/data/repositories/firebase_spot_repository.dart';
import 'package:spotshare/features/spot/domain/entities/rating_distribution.dart';
import 'package:spotshare/features/spot/domain/entities/review_highlight.dart';
import 'package:spotshare/features/spot/domain/entities/review_photo_draft.dart';
import 'package:spotshare/features/spot/domain/entities/review_query.dart';
import 'package:spotshare/features/spot/domain/entities/review_reply.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_author.dart';
import 'package:spotshare/features/spot/domain/entities/spot_review.dart';
import 'package:spotshare/features/spot/domain/repositories/favorite_repository.dart';
import 'package:spotshare/features/spot/domain/repositories/review_repository.dart';
import 'package:spotshare/features/spot/domain/repositories/spot_author_repository.dart';
import 'package:spotshare/features/spot/domain/repositories/spot_repository.dart';
import 'package:spotshare/features/spot/domain/usecases/add_reply.dart';
import 'package:spotshare/features/spot/domain/usecases/delete_reply.dart';
import 'package:spotshare/features/spot/domain/usecases/delete_review.dart';
import 'package:spotshare/features/spot/domain/usecases/save_review.dart';
import 'package:spotshare/features/spot/domain/usecases/set_favorite.dart';
import 'package:spotshare/features/spot/presentation/providers/review_draft.dart';
import 'package:spotshare/features/spot/presentation/providers/review_page.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_gallery_item.dart';

final spotRepositoryProvider = Provider<SpotRepository>(
  (ref) => FirebaseSpotRepository(
    SpotRemoteDataSource(FirebaseFirestore.instance),
    SpotLocalDataSource(ref.watch(appDatabaseProvider)),
  ),
);

final reviewRepositoryProvider = Provider<ReviewRepository>(
  (ref) => FirebaseReviewRepository(
    ReviewRemoteDataSource(
      FirebaseFirestore.instance,
      ref.watch(firebaseStorageProvider),
    ),
    ref.watch(offlineWriterProvider),
  ),
);

final favoriteRepositoryProvider = Provider<FavoriteRepository>(
  (ref) => FirebaseFavoriteRepository(
    FavoriteRemoteDataSource(FirebaseFirestore.instance),
    FavoriteLocalDataSource(ref.watch(appDatabaseProvider)),
    ref.watch(offlineWriterProvider),
  ),
);

final setFavoriteProvider = Provider(
  (ref) => SetFavorite(ref.watch(favoriteRepositoryProvider)),
);

final spotAuthorRepositoryProvider = Provider<SpotAuthorRepository>(
  (ref) => FirebaseSpotAuthorRepository(
    SpotAuthorRemoteDataSource(FirebaseFirestore.instance),
    SpotAuthorLocalDataSource(ref.watch(appDatabaseProvider)),
  ),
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
  // Pas de relance auto de Riverpod : l'erreur s'affiche tout de suite.
  retry: (_, _) => null,
);

// Note et compteurs (écrits par le serveur) neutralisés : pas de rebuild quand seuls eux changent.
Spot withoutServerFields(Spot spot) => spot.copyWith(
  averageRating: 0,
  ratingCount: 0,
  favoriteCount: 0,
  ratingDistribution: const RatingDistribution(),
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

final isFavoriteProvider = StreamProvider.autoDispose.family<bool, String>((
  ref,
  spotId,
) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(false);
  return ref
      .watch(favoriteRepositoryProvider)
      .watchIsFavorite(spotId: spotId, userId: userId);
}, retry: (_, _) => null);

typedef FavoriteCountKey = ({String spotId, int serverCount});

class FavoriteCount extends Notifier<int> {
  FavoriteCount(this.key);

  final FavoriteCountKey key;

  @override
  int build() {
    final isFavorite = isFavoriteProvider(key.spotId);
    var counted = ref.read(isFavorite).value;
    ref.listen(isFavorite, (_, next) {
      final favorite = next.value;
      if (favorite == null) return;
      final before = counted ??= favorite;
      final change = (favorite ? 1 : 0) - (before ? 1 : 0);
      state = max(0, key.serverCount + change);
    });
    return key.serverCount;
  }
}

final favoriteCountProvider = NotifierProvider.autoDispose
    .family<FavoriteCount, int, FavoriteCountKey>(FavoriteCount.new);

// Nombre d'éléments demandés, augmenté de pageSize à chaque showMore().
class PageLimit extends Notifier<int> {
  static const pageSize = 20;

  @override
  int build() => pageSize;

  void showMore() => state += pageSize;
}

final reviewsLimitProvider = NotifierProvider.autoDispose
    .family<PageLimit, int, String>((_) => PageLimit());

// Page brute renvoyée par Firestore, mon avis compris.
final reviewsProvider = StreamProvider.autoDispose
    .family<List<SpotReview>, String>((ref, spotId) {
      final limit = ref.watch(reviewsLimitProvider(spotId));
      final query = ref.watch(reviewQueryProvider(spotId));
      return ref
          .watch(reviewRepositoryProvider)
          .watchReviews(spotId, limit: limit, query: query);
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

// reviewId = uid de l'auteur : un seul avis par personne.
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
    .family<PageLimit, int, ReviewKey>((_) => PageLimit());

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

final favoriteControllerProvider =
    AsyncNotifierProvider.autoDispose<SubmitController, void>(
      SubmitController.new,
    );

// Ajoute ou retire un favori. [controller] reçoit chargement et erreur : chaque écran passe le sien
// pour afficher l'erreur une seule fois, même quand la fiche est posée sur le feed.
void submitFavorite(
  WidgetRef ref, {
  required AsyncNotifierProvider<SubmitController, void> controller,
  required String spotId,
  required bool favorite,
}) {
  final userId = ref.read(currentUserIdProvider);
  if (userId == null) return;
  ref
      .read(controller.notifier)
      .submit(
        () => ref.read(setFavoriteProvider)(
          spotId: spotId,
          userId: userId,
          favorite: favorite,
        ),
      );
}

final deleteReviewControllerProvider =
    AsyncNotifierProvider.autoDispose<SubmitController, void>(
      SubmitController.new,
    );

final deleteReplyControllerProvider =
    AsyncNotifierProvider.autoDispose<SubmitController, void>(
      SubmitController.new,
    );

// Un contrôleur par avis (spot + auteur) : répondre à un avis ne met pas les autres en chargement.
final replyControllerProvider = AsyncNotifierProvider.autoDispose
    .family<SubmitController, void, ReviewKey>((_) => SubmitController());

final reviewQueryProvider = NotifierProvider.autoDispose
    .family<ReviewQueryController, ReviewQuery, String>(
      ReviewQueryController.new,
    );

class ReviewQueryController extends Notifier<ReviewQuery> {
  ReviewQueryController(this.spotId);

  final String spotId;

  @override
  ReviewQuery build() => const ReviewQuery();

  void setFilter(ReviewFilter filter) =>
      _update(state.copyWith(filter: filter));

  void setSort(ReviewSort sort) => _update(state.copyWith(sort: sort));

  void _update(ReviewQuery query) {
    if (query == state) return;
    state = query;
    ref.invalidate(reviewsLimitProvider(spotId));
  }
}

final latestReviewProvider = StreamProvider.autoDispose
    .family<SpotReview?, String>(
      (ref, spotId) => ref
          .watch(reviewRepositoryProvider)
          .watchReviews(spotId, limit: 1)
          .map((reviews) => reviews.firstOrNull),
      retry: (_, _) => null,
    );

const galleryReviewLimit = 50;

final reviewsWithPhotosProvider = StreamProvider.autoDispose
    .family<List<SpotReview>, String>(
      (ref, spotId) => ref
          .watch(reviewRepositoryProvider)
          .watchReviews(spotId, limit: galleryReviewLimit)
          .map(
            (reviews) => [
              for (final r in reviews)
                if (r.hasPhotos) r,
            ],
          ),
      retry: (_, _) => null,
    );

final spotGalleryProvider = Provider.autoDispose
    .family<AsyncValue<List<SpotGalleryItem>>, String>((ref, spotId) {
      final spot = ref.watch(spotContentProvider(spotId));
      final reviews = ref.watch(reviewsWithPhotosProvider(spotId));
      if (spot case AsyncError(:final error, :final stackTrace)) {
        return AsyncError(error, stackTrace);
      }
      final value = spot.value;
      final withPhotos = reviews.hasError
          ? const <SpotReview>[]
          : reviews.value;
      if (value == null || withPhotos == null) return const AsyncLoading();
      return AsyncData(spotGalleryOf(value, withPhotos));
    });

final reviewDraftProvider = NotifierProvider.autoDispose
    .family<ReviewDraftController, ReviewDraft, String>(
      ReviewDraftController.new,
    );

class ReviewDraftController extends Notifier<ReviewDraft> {
  ReviewDraftController(this.spotId);

  static const maxPhotoSize = 1600.0;
  static const _photoQuality = 85;

  final String spotId;

  @override
  ReviewDraft build() {
    final mine = ref.read(myReviewProvider(spotId)).value;
    return mine == null ? const ReviewDraft() : ReviewDraft.fromReview(mine);
  }

  void setRating(int rating) => state = state.copyWith(rating: rating);

  void toggleHighlight(ReviewHighlight highlight) {
    final selected = state.highlights;
    if (selected.contains(highlight)) {
      state = state.copyWith(
        highlights: [
          for (final h in selected)
            if (h != highlight) h,
        ],
      );
    } else if (state.canAddHighlight) {
      state = state.copyWith(highlights: [...selected, highlight]);
    }
  }

  Future<void> pickPhotos(ImageSource source) async {
    final room = state.photoRoom;
    if (room <= 0) return;
    final picker = ref.read(imagePickerProvider);
    final files = source == ImageSource.camera || room == 1
        ? [
            ?await picker.pickImage(
              source: source,
              maxWidth: maxPhotoSize,
              maxHeight: maxPhotoSize,
              imageQuality: _photoQuality,
            ),
          ]
        : await picker.pickMultiImage(
            maxWidth: maxPhotoSize,
            maxHeight: maxPhotoSize,
            imageQuality: _photoQuality,
            limit: room,
          );
    if (ref.mounted) addPhotos([for (final file in files) file.path]);
  }

  void addPhotos(Iterable<String> paths) {
    final added = [
      for (final path in paths.take(state.photoRoom)) NewReviewPhoto(path),
    ];
    if (added.isEmpty) return;
    state = state.copyWith(photos: [...state.photos, ...added]);
  }

  void removePhoto(ReviewPhotoDraft photo) => state = state.copyWith(
    photos: [
      for (final p in state.photos)
        if (p != photo) p,
    ],
  );
}
