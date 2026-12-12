import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/spot_category_ui.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/map/presentation/widgets/pin_painter.dart';
import 'package:spotshare/features/map/presentation/widgets/spot_pin_label.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotPin extends ConsumerWidget {
  const SpotPin({super.key, required this.spot, required this.selected});

  static const size = Size(44, 54);
  static const _selectedPinWidth = 56.0;
  static const _selectedPinHeight = 68.0;
  static const _selectedPinSize = Size(_selectedPinWidth, _selectedPinHeight);
  static const _labelMaxWidth = 140.0;
  static const _labelGap = 6.0;
  static const selectedSize = Size(
    _selectedPinWidth + 2 * (_labelMaxWidth + _labelGap),
    _selectedPinHeight,
  );

  final Spot spot;
  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final pinSize = selected ? _selectedPinSize : size;
    final pin = Semantics(
      button: true,
      selected: selected,
      label: '${spot.title}, ${spot.category.label(context.t)}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          AppHaptics.selection();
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
    if (!selected) return pin;
    return SizedBox.fromSize(
      size: selectedSize,
      child: Stack(
        children: [
          Align(alignment: Alignment.bottomCenter, child: pin),
          Positioned(
            left: 0,
            right:
                (selectedSize.width + _selectedPinSize.width) / 2 + _labelGap,
            top: theme.spacing.spacingS,
            child: Align(
              alignment: Alignment.topRight,
              child: IgnorePointer(
                child: ExcludeSemantics(child: SpotPinLabel(title: spot.title)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
