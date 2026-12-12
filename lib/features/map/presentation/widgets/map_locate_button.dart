import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/widgets/app_icon_button.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/map/presentation/widgets/map_tilt_button.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Recentre la carte et la recherche sur la position ; sans position, redemande la localisation.
class MapLocateButton extends ConsumerWidget {
  const MapLocateButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppIconButton(
      icon: Icons.my_location,
      tooltip: context.t.map.recenter,
      size: MapTiltButton.size,
      onPressed: () {
        final position = ref.read(userPositionProvider).value;
        if (position == null) {
          ref.invalidate(userPositionProvider);
          return;
        }
        ref.read(movedSearchAreaProvider.notifier).reset();
        ref.read(mapCameraProvider)?.moveTo(position, zoom: initialMapZoom);
      },
    );
  }
}
