import 'dart:math';

import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Bout de carte incliné avec le point de l'utilisateur au centre ; même illustration que l'accueil.
class LocationIllustration extends StatelessWidget {
  const LocationIllustration({super.key});

  static const _size = 220.0;
  static const _haloSize = 70.0;
  static const _dotSize = 22.0;
  static const _perspective = 0.0014;
  static const _tiltX = 56 * pi / 180;
  static const _tiltZ = -32 * pi / 180;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: SizedBox(
        height: _size + theme.spacing.spacing3xl,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, _perspective)
                ..rotateX(_tiltX)
                ..rotateZ(_tiltZ),
              child: Container(
                width: _size,
                height: _size,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(theme.radius.rL),
                  border: Border.all(
                    color: colors.surface,
                    width: theme.spacing.spacing2xs + theme.spacing.spacing3xs,
                  ),
                  boxShadow: theme.shadows.float,
                ),
                child: Image.asset(
                  dark
                      ? 'assets/images/welcome_map_dark.png'
                      : 'assets/images/welcome_map_light.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Container(
              width: _haloSize,
              height: _haloSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.accent.withValues(alpha: 0.14),
              ),
            ),
            Container(
              width: _dotSize,
              height: _dotSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.accent,
                border: Border.all(
                  color: colors.surface,
                  width: theme.spacing.spacing2xs,
                ),
                boxShadow: theme.shadows.float,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
