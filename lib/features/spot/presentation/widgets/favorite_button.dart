import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/error_bottom_sheet.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({super.key, required this.spotId});

  static const size = 56.0;

  final String spotId;

  void _toggle(WidgetRef ref, String userId, bool favorite) {
    HapticFeedback.lightImpact();
    ref
        .read(favoriteControllerProvider.notifier)
        .submit(
          () => ref.read(setFavoriteProvider)(
            spotId: spotId,
            userId: userId,
            favorite: !favorite,
          ),
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final t = context.t.spot.favorite;
    ref.listen(favoriteControllerProvider, (_, next) {
      if (next case AsyncError(:final Failure error)) {
        showErrorBottomSheet(context, error);
      }
    });
    final userId = ref.watch(currentUserIdProvider);
    final favorite = ref.watch(isFavoriteProvider(spotId)).value ?? false;
    final online = ref.watch(isOnlineNowProvider);
    final busy = ref.watch(favoriteControllerProvider).isLoading;
    final enabled = userId != null && online && !busy;
    return IconButton(
      tooltip: favorite ? t.remove : t.add,
      isSelected: favorite,
      onPressed: enabled ? () => _toggle(ref, userId, favorite) : null,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(size),
        backgroundColor: colors.surface,
        disabledBackgroundColor: colors.surface,
        side: BorderSide(color: colors.border),
        shadowColor: colors.scrim,
        elevation: theme.spacing.spacing2xs,
      ),
      icon: AnimatedSwitcher(
        duration: Durations.medium2,
        switchInCurve: Curves.easeOutBack,
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          key: ValueKey(favorite),
          size: theme.spacing.spacingXl,
          color: favorite ? colors.favorite : colors.foreground,
        ),
      ),
    );
  }
}
