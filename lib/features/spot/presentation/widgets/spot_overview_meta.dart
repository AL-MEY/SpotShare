import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/spot_category_ui.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/distance_format.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_distance_providers.dart';
import 'package:spotshare/features/spot/presentation/travel_estimate.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotOverviewMeta extends ConsumerWidget {
  const SpotOverviewMeta({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = context.t;
    final distance = ref.watch(spotDistanceProvider(spot.id));
    final category = spot.category.label(t);
    final label = distance == null
        ? category
        : t.spot.overview.meta(
            category: category,
            distance: formatDistance(t, distance),
            minutes: travelMinutes(distance, TravelMode.walking),
          );
    // Pas de limite de lignes : rien n'est coupé, la ligne passe à la suivante.
    return Text(
      label,
      style: theme.textStyles.b3.copyWith(color: theme.colors.foregroundMuted),
    );
  }
}
