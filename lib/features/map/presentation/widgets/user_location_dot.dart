import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Position de l'utilisateur : point plein, toujours face à l'écran.
class UserLocationDot extends StatelessWidget {
  const UserLocationDot({super.key});

  static const size = Size.square(20);

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.action,
          shape: BoxShape.circle,
          border: Border.all(
            color: theme.colors.background,
            width: theme.stroke.strokeL,
          ),
          boxShadow: theme.shadows.float,
        ),
      ),
    );
  }
}
