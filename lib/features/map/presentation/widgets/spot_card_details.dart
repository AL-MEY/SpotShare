import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/geo/geo_distance.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/spot_category_ui.dart';
import 'package:spotshare/features/map/presentation/distance_label.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/map/presentation/widgets/spot_rating_label.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotCardDetails extends ConsumerWidget {
  const SpotCardDetails({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final theme = context.appTheme;
    final position = ref.watch(userPositionProvider.select((p) => p.value));
    final category = spot.category.label(t);
    final subtitle = position == null
        ? category
        : '$category · ${distanceLabel(t, distanceInMeters(position.latitude, position.longitude, spot.location.latitude, spot.location.longitude))}';
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: theme.spacing.spacing2xs,
      children: [
        Text(
          subtitle,
          style: theme.textStyles.b3.copyWith(
            color: theme.colors.foregroundMuted,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          spot.title,
          style: theme.textStyles.b1.copyWith(fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        SpotRatingLabel(spot: spot),
      ],
    );
  }
}
