import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_message.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/app_message.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/map/presentation/widgets/spot_card.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/i18n/strings.g.dart';

class NearbySpotsList extends ConsumerWidget {
  const NearbySpotsList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final theme = context.appTheme;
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
              child: AppMessage(
                icon: Icons.error_outline,
                title: failure.title(t),
                message: failure.loadMessage(
                  t,
                  notLoaded: t.errors.notLoaded.area,
                ),
                actions: [
                  AppButton(
                    label: t.errors.retry,
                    variant: AppButtonVariant.text,
                    onPressed: () => ref.invalidate(nearbySpotsProvider),
                  ),
                ],
              ),
            );
          },
          data: (spots) {
            if (spots.isEmpty) {
              return SliverToBoxAdapter(
                child: hasHiddenSpots
                    ? AppMessage(icon: Icons.search_off, message: t.map.noMatch)
                    : AppMessage(
                        icon: Icons.place_outlined,
                        message: t.map.empty,
                      ),
              );
            }
            final ordered = _selectedFirst(spots, selectedId);
            return SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: theme.spacing.spacingL),
              sliver: SliverList.separated(
                itemCount: ordered.length,
                separatorBuilder: (_, _) =>
                    SizedBox(height: theme.spacing.spacingS),
                itemBuilder: (context, index) {
                  final spot = ordered[index];
                  return SpotCard(key: ValueKey(spot.id), spot: spot);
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
