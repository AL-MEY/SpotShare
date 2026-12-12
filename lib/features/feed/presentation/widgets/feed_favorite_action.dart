import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/favorite_heart.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/feed/presentation/providers/feed_providers.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_action_button.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Cœur et nombre de favoris. Seul ce bouton se reconstruit quand le favori change.
class FeedFavoriteAction extends ConsumerWidget {
  const FeedFavoriteAction({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.feed.actions;
    final colors = context.appTheme.colors;
    final favorite = ref.watch(isFavoriteProvider(spot.id)).value ?? false;
    final enabled =
        ref.watch(currentUserIdProvider) != null &&
        ref.watch(isOnlineNowProvider) &&
        !ref.watch(feedFavoriteControllerProvider).isLoading;
    return FeedActionButton(
      tooltip: favorite ? t.favoriteRemove : t.favoriteAdd,
      label: '${spot.favoriteCount}',
      iconColor: favorite ? colors.favorite : null,
      onPressed: enabled
          ? () => submitFavorite(
              ref,
              controller: feedFavoriteControllerProvider,
              spotId: spot.id,
              favorite: !favorite,
            )
          : null,
      icon: FavoriteHeart(favorite: favorite),
    );
  }
}
