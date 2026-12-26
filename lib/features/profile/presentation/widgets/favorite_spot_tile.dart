import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/profile/presentation/providers/profile_providers.dart';
import 'package:spotshare/features/profile/presentation/widgets/profile_spot_tile.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Une case de mes favoris : charge son spot. Case grisée plutôt que de décaler toute la grille
// si le spot a été supprimé, ou s'il n'a jamais été chargé et qu'on est hors ligne.
class FavoriteSpotTile extends ConsumerWidget {
  const FavoriteSpotTile({super.key, required this.spotId});

  final String spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appTheme.colors;
    final t = context.t;
    return switch (ref.watch(favoriteSpotProvider(spotId))) {
      AsyncValue(value: final spot?) => ProfileSpotTile(spot: spot),
      AsyncError(:final error) => Semantics(
        label: error is NetworkFailure
            ? t.errors.notLoaded.spot
            : t.profile.unavailableSpot,
        child: ColoredBox(
          color: colors.surfaceMuted,
          child: Icon(
            error is NetworkFailure
                ? Icons.wifi_off
                : Icons.hide_image_outlined,
            color: colors.foregroundMuted,
          ),
        ),
      ),
      _ => ColoredBox(color: colors.surfaceMuted),
    };
  }
}
