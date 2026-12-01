import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

class MapSpotCount extends ConsumerWidget {
  const MapSpotCount({super.key});

  static const _height = 32.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(
      visibleSpotsProvider.select((spots) => spots.value?.length),
    );
    final moved = ref.watch(
      movedSearchAreaProvider.select((area) => area != null),
    );
    if (count == null) return const SizedBox.shrink();
    final t = context.t.map;
    final theme = context.appTheme;
    return Container(
      height: _height,
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.spacingS),
      decoration: BoxDecoration(
        color: theme.colors.surface,
        borderRadius: BorderRadius.circular(theme.radius.full),
        boxShadow: theme.shadows.float,
      ),
      child: Center(
        widthFactor: 1,
        child: Text(
          moved ? t.areaCount(n: count) : t.nearbyCount(n: count),
          style: theme.textStyles.b3.copyWith(fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
