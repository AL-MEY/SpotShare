import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_message.dart';
import 'package:spotshare/core/geo/geo_distance.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/map/presentation/widgets/map_message.dart';
import 'package:spotshare/features/map/presentation/widgets/nearby_spot_tile.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Sliver des spots proches : chargement, erreur, vide ou liste (spot sélectionné en tête).
class NearbySpotsList extends ConsumerWidget {
  const NearbySpotsList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final theme = context.appTheme;
    // Distances depuis la position réelle ; sans elle, pas de distance affichée.
    final position = ref.watch(userPositionProvider).value;
    final selectedId = ref.watch(selectedSpotIdProvider);
    final hasHiddenSpots = ref.watch(
      nearbySpotsProvider.select((s) => s.value?.isNotEmpty ?? false),
    );
    return ref
        .watch(visibleSpotsProvider)
        .when(
          skipLoadingOnReload: true,
          loading: () => SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(theme.spacing.spacingL),
              child: const Center(child: CircularProgressIndicator()),
            ),
          ),
          error: (error, _) {
            final failure = asFailure(error);
            return SliverToBoxAdapter(
              child: MapMessage(
                icon: Icons.error_outline,
                title: failure.title(t),
                message: failure.message(t),
                actionLabel: t.errors.retry,
                onAction: () => ref.invalidate(nearbySpotsProvider),
              ),
            );
          },
          data: (spots) {
            if (spots.isEmpty) {
              if (!hasHiddenSpots) return const SliverToBoxAdapter();
              return SliverToBoxAdapter(
                child: MapMessage(
                  icon: Icons.search_off,
                  message: t.map.noMatch,
                ),
              );
            }
            final ordered = _selectedFirst(spots, selectedId);
            return SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: theme.spacing.spacingL),
              sliver: SliverList.separated(
                itemCount: ordered.length,
                separatorBuilder: (_, _) =>
                    SizedBox(height: theme.spacing.spacingXs),
                itemBuilder: (context, index) {
                  final spot = ordered[index];
                  return NearbySpotTile(
                    key: ValueKey(spot.id),
                    spot: spot,
                    selected: spot.id == selectedId,
                    distanceInMeters: position == null
                        ? null
                        : distanceInMeters(
                            position.latitude,
                            position.longitude,
                            spot.location.latitude,
                            spot.location.longitude,
                          ),
                  );
                },
              ),
            );
          },
        );
  }

  List<Spot> _selectedFirst(List<Spot> spots, String? selectedId) => [
    ...spots.where((s) => s.id == selectedId),
    ...spots.where((s) => s.id != selectedId),
  ];
}
