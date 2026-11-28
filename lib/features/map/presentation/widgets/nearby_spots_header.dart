import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/map/presentation/widgets/location_notice.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Titre du panneau : nombre de spots affichés, autour de soi ou dans la zone où la carte a été déplacée.
class NearbySpotsHeader extends ConsumerWidget {
  const NearbySpotsHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final count = ref.watch(
      visibleSpotsProvider.select((spots) => spots.value?.length),
    );
    final moved = ref.watch(
      movedSearchAreaProvider.select((area) => area != null),
    );
    final t = context.t.map;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LocationNotice(),
          if (count != null)
            Padding(
              padding: EdgeInsets.only(bottom: theme.spacing.spacingS),
              child: Text(
                moved ? t.areaCount(n: count) : t.nearbyCount(n: count),
                style: theme.textStyles.h3,
              ),
            ),
        ],
      ),
    );
  }
}
