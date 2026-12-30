import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/map/presentation/widgets/spot_card_details.dart';
import 'package:spotshare/features/map/presentation/widgets/spot_card_thumbnail.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

class SpotCard extends ConsumerWidget {
  const SpotCard({super.key, required this.spot});

  static const width = 262.0;
  static const height = 116.0;

  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final selected = ref.watch(
      selectedSpotIdProvider.select((id) => id == spot.id),
    );
    final radius = BorderRadius.circular(theme.radius.rM);
    return SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: theme.shadows.float,
        ),
        child: Material(
          color: theme.colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: selected ? theme.colors.action : Colors.transparent,
              width: theme.stroke.strokeM,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: AppHaptics.withTap(
              () => context.push(AppRoutes.spotDetail(spot.id), extra: spot),
            ),
            child: Padding(
              padding: EdgeInsets.all(
                theme.spacing.spacingXs + theme.stroke.strokeM,
              ),
              child: Row(
                spacing: theme.spacing.spacingS,
                children: [
                  SpotCardThumbnail(spot: spot),
                  Expanded(child: SpotCardDetails(spot: spot)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
