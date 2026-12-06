import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/collection/list_equals.dart';
import 'package:spotshare/core/providers/submit_controller.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/feed/domain/entities/feed_tab.dart';
import 'package:spotshare/features/feed/domain/entities/feed_zone.dart';
import 'package:spotshare/features/feed/domain/usecases/rank_for_you.dart';
import 'package:spotshare/features/feed/presentation/feed_photo_image.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';

// Nombre de spots récents lus pour « Pour toi », avant de les classer.
const forYouPoolSize = 50;

final rankForYouProvider = Provider((ref) => const RankForYou());

// --- Choix de l'utilisateur -------------------------------------------------

class FeedTabController extends Notifier<FeedTab> {
  @override
  FeedTab build() => FeedTab.forYou;

  void select(FeedTab tab) => state = tab;
}

final feedTabProvider = NotifierProvider<FeedTabController, FeedTab>(
  FeedTabController.new,
);

class FeedCategoryFilter extends Notifier<SpotCategory?> {
  @override
  SpotCategory? build() => null;

  void select(SpotCategory? category) => state = category;
}

final feedCategoryProvider =
    NotifierProvider<FeedCategoryFilter, SpotCategory?>(FeedCategoryFilter.new);

class FeedZoneController extends Notifier<FeedZone> {
  @override
  FeedZone build() => const FeedZone();

  void aroundMe() => state = state.copyWith(center: const AroundMe());

  void choosePlace(GeoPosition position) =>
      state = state.copyWith(center: ChosenPlace(position));

  void setRadius(double radiusInMeters) =>
      state = state.copyWith(radiusInMeters: radiusInMeters);
}

final feedZoneProvider = NotifierProvider<FeedZoneController, FeedZone>(
  FeedZoneController.new,
);

// Son des vidéos : coupé par défaut, comme sur Instagram ; le choix vaut pour tout le feed.
class FeedMuted extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;
}

final feedMutedProvider = NotifierProvider<FeedMuted, bool>(FeedMuted.new);

// Index de la carte affichée. Revient à 0 quand le flux change (onglet, filtre, zone).
class FeedActiveIndex extends Notifier<int> {
  @override
  int build() {
    ref
      ..watch(feedTabProvider)
      ..watch(feedCategoryProvider)
      ..watch(feedZoneProvider);
    return 0;
  }

  void show(int index) => state = index;
}

final feedActiveIndexProvider = NotifierProvider<FeedActiveIndex, int>(
  FeedActiveIndex.new,
);

// Description d'un spot dépliée sur sa carte (tap sur le texte).
// autoDispose : elle se replie quand la carte quitte l'écran.
class FeedDescriptionExpanded extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
}

final feedDescriptionExpandedProvider = NotifierProvider.autoDispose
    .family<FeedDescriptionExpanded, bool, String>(
      (_) => FeedDescriptionExpanded(),
    );

// --- Données ----------------------------------------------------------------

// Position de l'utilisateur ; en erreur si elle est refusée (affichée tout de suite, sans relance).
final feedUserPositionProvider = FutureProvider.autoDispose<GeoPosition>(
  (ref) => ref.watch(getCurrentPositionProvider)(),
  retry: (_, _) => null,
);

final forYouSpotsProvider = StreamProvider.autoDispose<List<Spot>>((ref) {
  final rank = ref.watch(rankForYouProvider);
  return ref
      .watch(spotRepositoryProvider)
      .watchRecentSpots(limit: forYouPoolSize)
      .map((spots) => rank(spots, now: DateTime.now()));
}, retry: (_, _) => null);

// Centre de la zone « À proximité » ; en erreur si c'est ma position et qu'elle est refusée.
final nearbyFeedCenterProvider = FutureProvider.autoDispose<GeoPosition>((
  ref,
) async {
  final center = ref.watch(feedZoneProvider.select((zone) => zone.center));
  return switch (center) {
    ChosenPlace(:final position) => position,
    AroundMe() => ref.watch(feedUserPositionProvider.future),
  };
}, retry: (_, _) => null);

// Spots de la zone, du plus proche au plus loin (tri fait par le repository).
final nearbyFeedSpotsProvider = StreamProvider.autoDispose<List<Spot>>((
  ref,
) async* {
  final radius = ref.watch(
    feedZoneProvider.select((zone) => zone.radiusInMeters),
  );
  final center = await ref.watch(nearbyFeedCenterProvider.future);
  yield* ref
      .watch(spotRepositoryProvider)
      .watchNearbySpots(center, radiusInMeters: radius);
}, retry: (_, _) => null);

// Le flux affiché : celui de l'onglet choisi, filtré par catégorie.
final feedSpotsProvider = Provider.autoDispose<AsyncValue<List<Spot>>>((ref) {
  final source = switch (ref.watch(feedTabProvider)) {
    FeedTab.forYou => forYouSpotsProvider,
    FeedTab.nearby => nearbyFeedSpotsProvider,
  };
  final category = ref.watch(feedCategoryProvider);
  final filter = ref.watch(filterSpotsProvider);
  return ref
      .watch(source)
      .whenData((spots) => filter(spots, category: category));
});

// Les ids seulement : le pager ne se reconstruit pas quand un compteur change.
final feedSpotIdsProvider = Provider.autoDispose<AsyncValue<SpotIds>>(
  (ref) => ref.watch(feedSpotsProvider).whenData(SpotIds.of),
);

// Un spot du flux : chaque carte n'observe que le sien.
final feedSpotProvider = Provider.autoDispose.family<Spot?, String>(
  (ref, spotId) => ref.watch(
    feedSpotsProvider.select(
      (spots) => spots.value?.where((spot) => spot.id == spotId).firstOrNull,
    ),
  ),
);

// Rejoue le flux de l'onglet affiché (bouton « Réessayer »).
void retryFeed(WidgetRef ref) {
  switch (ref.read(feedTabProvider)) {
    case FeedTab.forYou:
      ref.invalidate(forYouSpotsProvider);
    case FeedTab.nearby:
      ref
        ..invalidate(feedUserPositionProvider)
        ..invalidate(nearbyFeedCenterProvider)
        ..invalidate(nearbyFeedSpotsProvider);
  }
}

// --- Favori -----------------------------------------------------------------

final feedIsFavoriteProvider = StreamProvider.autoDispose.family<bool, String>((
  ref,
  spotId,
) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(false);
  return ref
      .watch(favoriteRepositoryProvider)
      .watchIsFavorite(spotId: spotId, userId: userId);
}, retry: (_, _) => null);

final feedFavoriteControllerProvider =
    AsyncNotifierProvider.autoDispose<SubmitController, void>(
      SubmitController.new,
    );

// Ajoute ou retire un spot des favoris. L'erreur éventuelle arrive dans
// feedFavoriteControllerProvider, que le feed écoute pour l'afficher.
void setFeedFavorite(
  WidgetRef ref, {
  required String spotId,
  required bool favorite,
}) {
  final userId = ref.read(currentUserIdProvider);
  if (userId == null) return;
  ref
      .read(feedFavoriteControllerProvider.notifier)
      .submit(
        () => ref.read(setFavoriteProvider)(
          spotId: spotId,
          userId: userId,
          favorite: favorite,
        ),
      );
}

// Liste d'ids comparée par valeur : deux émissions avec les mêmes spots ne notifient pas.
class SpotIds {
  const SpotIds(this.ids);

  SpotIds.of(List<Spot> spots) : ids = [for (final spot in spots) spot.id];

  final List<String> ids;

  @override
  bool operator ==(Object other) =>
      other is SpotIds && listEquals(other.ids, ids);

  @override
  int get hashCode => Object.hashAll(ids);
}

// --- Préchargement des photos ----------------------------------------------

// Télécharge une image du feed avant qu'elle soit affichée.
// Surchargé en test : pas de téléchargement, on note seulement les adresses demandées.
typedef FeedPhotoPreloader = void Function(BuildContext context, String url);

final feedPhotoPreloaderProvider = Provider<FeedPhotoPreloader>(
  (ref) => precacheFeedPhoto,
);
