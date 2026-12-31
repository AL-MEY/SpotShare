import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/features/feed/presentation/providers/feed_providers.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_spot_view.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

// Une carte du feed : le spot n° [index] de la liste, en plein écran.
class FeedSpotCard extends ConsumerWidget {
  const FeedSpotCard({super.key, required this.spotId, required this.index});

  final String spotId;
  final int index;

  // La fiche est transparente, faite pour être posée sur la carte : on l'ouvre là, puis on revient au feed.
  Future<void> _openSpot(BuildContext context, Spot spot) async {
    final router = GoRouter.of(context);
    // Garde le feed chargé et dans le même ordre pendant qu'il est fermé.
    final feed = ProviderScope.containerOf(
      context,
      listen: false,
    ).listen(feedSpotIdsProvider, (_, _) {});
    router.go(AppRoutes.home);
    await router.push(AppRoutes.spotDetail(spot.id), extra: spot);
    if (router.state.uri.path == AppRoutes.home) router.go(AppRoutes.feed);
    WidgetsBinding.instance.addPostFrameCallback((_) => feed.close());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spot = ref.watch(feedSpotProvider(spotId));
    if (spot == null) return const SizedBox.shrink();
    // Seule la carte affichée lit ses vidéos.
    final active = ref.watch(
      feedActiveIndexProvider.select((current) => current == index),
    );
    return FeedSpotView(
      spot: spot,
      active: active,
      onOpenSpot: () => _openSpot(context, spot),
    );
  }
}
