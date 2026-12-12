import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Bascule entre la carte en relief et la carte à plat ; affiche la vue vers laquelle on passe.
class MapTiltButton extends ConsumerWidget {
  const MapTiltButton({super.key});

  static const _size = 48.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.map;
    final theme = context.appTheme;
    final tilted = ref.watch(mapTiltedProvider);
    return Tooltip(
      message: tilted ? t.switchTo2d : t.switchTo3d,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: theme.shadows.float,
        ),
        child: Material(
          color: theme.colors.surface,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              AppHaptics.selection();
              ref.read(mapTiltedProvider.notifier).toggle();
            },
            child: SizedBox.square(
              dimension: _size,
              child: Center(
                child: AnimatedSwitcher(
                  duration: Durations.short4,
                  child: Text(
                    tilted ? t.view2d : t.view3d,
                    key: ValueKey(tilted),
                    style: theme.textStyles.l1,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
