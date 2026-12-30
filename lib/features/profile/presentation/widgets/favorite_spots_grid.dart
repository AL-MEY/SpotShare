import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/profile/presentation/providers/profile_providers.dart';
import 'package:spotshare/features/profile/presentation/widgets/favorite_spot_tile.dart';
import 'package:spotshare/features/profile/presentation/widgets/profile_message.dart';
import 'package:spotshare/features/profile/presentation/widgets/profile_spot_grid.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Mes favoris, du plus récent au plus ancien (sliver).
class FavoriteSpotsGrid extends ConsumerWidget {
  const FavoriteSpotsGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.profile;
    return switch (ref.watch(favoriteSpotIdsProvider)) {
      AsyncValue(value: final ids?) when ids.isEmpty => ProfileMessage(
        t.empty.favorites,
      ),
      AsyncValue(value: final ids?) => ProfileSpotGrid(
        children: [
          for (final id in ids) FavoriteSpotTile(key: ValueKey(id), spotId: id),
        ],
      ),
      AsyncError(:final error) => ProfileMessage(
        error is NetworkFailure
            ? context.t.errors.notLoaded.spots
            : t.spotsError,
        onRetry: () => ref.invalidate(favoriteSpotIdsProvider),
      ),
      _ => const ProfileMessage.loading(),
    };
  }
}
