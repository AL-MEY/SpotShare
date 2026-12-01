import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Halo de la position, posé à plat sur la carte (il s'écrase avec l'inclinaison).
class UserLocationHalo extends StatelessWidget {
  const UserLocationHalo({super.key});

  static const size = Size.square(56);

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.action.withValues(
            alpha: theme.opacity.stateDragged,
          ),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
