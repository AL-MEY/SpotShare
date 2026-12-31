import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/presentation/widgets/pin_painter.dart';

// L'épingle de l'icône de l'app : elle tombe, puis une onde part de sa pointe.
class SplashPin extends StatelessWidget {
  const SplashPin({required this.drop, required this.wave, super.key});

  static const _size = Size(88, 108);
  static const _waveSize = Size(176, 72);
  static const _dotSize = 32.0;
  static const _dropHeight = 220.0;

  final Animation<double> drop;
  final Animation<double> wave;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Positioned(
          top: _size.height - (PinPainter.shadowHeight + _waveSize.height) / 2,
          child: FadeTransition(
            opacity: Tween(begin: 0.5, end: 0.0).animate(wave),
            child: ScaleTransition(
              scale: CurvedAnimation(parent: wave, curve: Curves.easeOutCubic),
              child: SizedBox.fromSize(
                size: _waveSize,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: colors.accent,
                    shape: const OvalBorder(),
                  ),
                ),
              ),
            ),
          ),
        ),
        AnimatedBuilder(
          animation: drop,
          builder: (_, child) => Opacity(
            opacity: (drop.value * 4).clamp(0, 1),
            child: Transform.translate(
              offset: Offset(
                0,
                (Curves.bounceOut.transform(drop.value) - 1) * _dropHeight,
              ),
              child: child,
            ),
          ),
          child: CustomPaint(
            size: _size,
            painter: PinPainter(
              fill: colors.accent,
              outline: colors.onAccent,
              outlineWidth: theme.spacing.spacing2xs,
              shadow: colors.mediaButton,
            ),
            child: SizedBox.fromSize(
              size: _size,
              child: Align(
                alignment: const Alignment(0, -0.4),
                child: SizedBox.square(
                  dimension: _dotSize,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.onAccent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
