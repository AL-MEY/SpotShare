import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_message.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/app_message.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/map/presentation/widgets/map_status_card.dart';
import 'package:spotshare/features/map/presentation/widgets/spot_card.dart';
import 'package:spotshare/features/map/presentation/widgets/spot_carousel.dart';
import 'package:spotshare/i18n/strings.g.dart';

class NearbySpotsCarousel extends ConsumerWidget {
  const NearbySpotsCarousel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final hasHiddenSpots = ref.watch(
      nearbySpotsProvider.select((s) => s.value?.isNotEmpty ?? false),
    );
    return ref
        .watch(visibleSpotsProvider)
        .when(
          skipLoadingOnReload: true,
          loading: () => const MapStatusCard(
            child: SizedBox(
              height: SpotCard.height,
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
          error: (error, _) {
            final failure = asFailure(error);
            return MapStatusCard(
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
            if (spots.isNotEmpty) return SpotCarousel(spots: spots);
            return MapStatusCard(
              child: hasHiddenSpots
                  ? AppMessage(icon: Icons.search_off, message: t.map.noMatch)
                  : AppMessage(
                      icon: Icons.place_outlined,
                      message: t.map.empty,
                    ),
            );
          },
        );
  }
}
