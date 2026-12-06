import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/feed/presentation/feed_layout.dart';
import 'package:spotshare/features/feed/presentation/providers/feed_providers.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_action_rail.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_double_tap_like.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_media_carousel.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_scrim.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_spot_info.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

// Un spot en plein écran : les médias, les infos en bas à gauche, les actions à droite.
// Utilisé par le feed (FeedSpotCard) et par le post ouvert seul depuis la fiche.
class FeedSpotView extends ConsumerWidget {
  const FeedSpotView({
    super.key,
    required this.spot,
    required this.active,
    required this.onOpenSpot,
    this.withNavigationBar = true,
  });

  final Spot spot;

  // Carte affichée : seule elle lit ses vidéos.
  final bool active;

  // Tap sur le titre.
  final VoidCallback onOpenSpot;

  // Barre de navigation flottante en bas (feed) ou non (post seul).
  final bool withNavigationBar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final spacing = theme.spacing;
    final bottom = feedContentBottom(
      context,
      withNavigationBar: withNavigationBar,
    );
    // Description dépliée : on assombrit la photo pour que le texte reste lisible.
    final expanded = ref.watch(feedDescriptionExpandedProvider(spot.id));
    return Stack(
      fit: StackFit.expand,
      children: [
        FeedDoubleTapLike(
          spotId: spot.id,
          child: FeedMediaCarousel(
            spot: spot,
            active: active,
            withNavigationBar: withNavigationBar,
          ),
        ),
        const FeedScrim(),
        IgnorePointer(
          child: AnimatedOpacity(
            opacity: expanded ? 1 : 0,
            duration: kThemeAnimationDuration,
            child: ColoredBox(color: theme.colors.scrim),
          ),
        ),
        Positioned(
          left: spacing.spacingL,
          right: FeedActionRail.width + spacing.spacingL,
          bottom: bottom,
          child: FeedSpotInfo(spot: spot, onOpenSpot: onOpenSpot),
        ),
        Positioned(
          right: spacing.spacingS,
          bottom: bottom,
          child: FeedActionRail(spot: spot),
        ),
      ],
    );
  }
}
