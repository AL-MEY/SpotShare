import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/feed/presentation/providers/feed_providers.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_action_button.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Cœur et nombre de favoris. Seul ce bouton se reconstruit quand le favori change.
class FeedFavoriteAction extends ConsumerWidget {
  const FeedFavoriteAction({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.feed.actions;
    final colors = context.appTheme.colors;
    final favorite = ref.watch(feedIsFavoriteProvider(spot.id)).value ?? false;
    final enabled =
        ref.watch(currentUserIdProvider) != null &&
        ref.watch(isOnlineNowProvider) &&
        !ref.watch(feedFavoriteControllerProvider).isLoading;
    return FeedActionButton(
      tooltip: favorite ? t.favoriteRemove : t.favoriteAdd,
      label: '${spot.favoriteCount}',
      iconColor: favorite ? colors.favorite : null,
      onPressed: enabled
          ? () {
              HapticFeedback.lightImpact();
              setFeedFavorite(ref, spotId: spot.id, favorite: !favorite);
            }
          : null,
      // Le cœur grossit brièvement en changeant d'état, comme sur la fiche.
      icon: AnimatedSwitcher(
        duration: Durations.medium2,
        switchInCurve: Curves.easeOutBack,
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          key: ValueKey(favorite),
        ),
      ),
    );
  }
}
