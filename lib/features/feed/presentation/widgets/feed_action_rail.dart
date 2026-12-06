import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_action_button.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_favorite_action.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_go_action.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_mute_action.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_rate_action.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_reviews_action.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_media.dart';

// Colonne d'actions à droite de la carte : favori, note, avis, itinéraire, son.
class FeedActionRail extends ConsumerWidget {
  const FeedActionRail({super.key, required this.spot});

  static const width = FeedActionButton.size;

  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Comme sur la fiche : l'auteur ne note pas son propre spot.
    final isAuthor = ref.watch(
      currentUserIdProvider.select((id) => id == spot.authorId),
    );
    final hasVideo = spot.media.any((media) => media is SpotVideo);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: context.appTheme.spacing.spacingM,
      children: [
        FeedFavoriteAction(spot: spot),
        if (!isAuthor) FeedRateAction(spot: spot),
        FeedReviewsAction(spot: spot),
        FeedGoAction(spot: spot),
        if (hasVideo) const FeedMuteAction(),
      ],
    );
  }
}
