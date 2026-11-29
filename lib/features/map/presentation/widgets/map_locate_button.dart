import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Recentre la carte et la recherche sur la position ; sans position, redemande la localisation.
class MapLocateButton extends ConsumerWidget {
  const MapLocateButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    return Material(
      color: theme.colors.background,
      shape: const CircleBorder(),
      shadowColor: theme.colors.scrim,
      elevation: theme.spacing.spacing3xs,
      child: IconButton(
        tooltip: context.t.map.recenter,
        icon: Icon(Icons.my_location, color: theme.colors.foreground),
        onPressed: () {
          final position = ref.read(userPositionProvider).value;
          if (position == null) {
            ref.invalidate(userPositionProvider);
            return;
          }
          ref.read(movedSearchAreaProvider.notifier).reset();
          ref.read(mapCameraProvider)?.moveTo(position, zoom: initialMapZoom);
        },
      ),
    );
  }
}
