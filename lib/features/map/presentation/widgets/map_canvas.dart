import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/map/presentation/providers/map_zone_providers.dart';

class MapCanvas extends ConsumerWidget {
  const MapCanvas({super.key, this.bottomInset = 0});

  final double bottomInset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Garde la caméra en vie tant que la page existe : personne d'autre ne l'observe.
    ref.listen(mapCameraProvider, (_, _) {});
    ref.listen(spotFocusProvider, (_, _) {});
    ref.listen(viewedMapCenterProvider, (_, _) {});
    final center = ref.watch(mapCenterProvider).value;
    if (center == null) {
      return ColoredBox(color: context.appTheme.colors.mapLand);
    }
    return ref.watch(spotMapBuilderProvider)(context, center, bottomInset);
  }
}
