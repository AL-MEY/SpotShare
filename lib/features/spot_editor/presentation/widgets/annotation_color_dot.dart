import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/i18n/strings.g.dart';

class AnnotationColorDot extends StatelessWidget {
  const AnnotationColorDot({
    required this.color,
    required this.position,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final Color color;
  // Rang de la couleur (à partir de 1), annoncé par le lecteur d'écran.
  final int position;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Semantics(
      button: true,
      selected: isSelected,
      label: context.t.spotEditor.annotation.color(n: position),
      child: InkResponse(
        onTap: AppHaptics.withSelection(onTap),
        // Zone tactile de 48 dp autour d'une pastille plus petite.
        child: SizedBox.square(
          dimension: theme.spacing.spacing4xl,
          child: Center(
            child: AnimatedContainer(
              duration: kThemeChangeDuration,
              width: theme.spacing.spacingXl,
              height: theme.spacing.spacingXl,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? theme.colors.action : theme.colors.border,
                  width: isSelected
                      ? theme.stroke.strokeL
                      : theme.stroke.strokeS,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
