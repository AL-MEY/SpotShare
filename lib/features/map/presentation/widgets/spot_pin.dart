import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/map/presentation/spot_category_icon.dart';
import 'package:spotshare/features/map/presentation/widgets/pin_painter.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Marqueur d'un spot : le toucher le sélectionne et recentre la carte dessus.
class SpotPin extends ConsumerWidget {
  const SpotPin({super.key, required this.spot, required this.selected});

  static const size = Size(44, 54);
  static const selectedSize = Size(56, 68);

  final Spot spot;
  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final pinSize = selected ? selectedSize : size;
    return Semantics(
      button: true,
      selected: selected,
      label: '${spot.title}, ${spot.category.label(context.t)}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          ref.read(selectedSpotIdProvider.notifier).select(spot.id);
          ref.read(mapCameraProvider)?.moveTo(spot.location);
        },
        child: CustomPaint(
          size: pinSize,
          painter: PinPainter(
            fill: theme.colors.accent,
            outline: theme.colors.background,
            outlineWidth: theme.stroke.strokeL,
            shadow: theme.colors.mediaButton,
          ),
          child: SizedBox.fromSize(
            size: pinSize,
            child: Align(
              alignment: const Alignment(0, -0.42),
              child: Icon(
                spot.category.icon,
                size: pinSize.width * 0.42,
                color: theme.colors.onAccent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
