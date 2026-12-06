import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/features/feed/presentation/providers/feed_providers.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_spot_view.dart';

// Une carte du feed : le spot n° [index] de la liste, en plein écran.
class FeedSpotCard extends ConsumerWidget {
  const FeedSpotCard({super.key, required this.spotId, required this.index});

  final String spotId;
  final int index;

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
      // La photo vole jusqu'à la fiche (Hero du carrousel).
      onOpenSpot: () =>
          context.push(AppRoutes.spotDetail(spot.id), extra: spot),
    );
  }
}
