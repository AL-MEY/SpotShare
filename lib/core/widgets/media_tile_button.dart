import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Petit bouton rond posé dans le coin d'une photo (la retirer) : 26 px à l'écran, 44 px sous le doigt.
class MediaTileButton extends StatelessWidget {
  const MediaTileButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  static const hitSize = 44.0;
  static const circleSize = 26.0;

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return IconButton(
      tooltip: tooltip,
      onPressed: AppHaptics.withTap(onPressed),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(hitSize),
        minimumSize: const Size.square(hitSize),
        padding: EdgeInsets.zero,
      ),
      icon: Container(
        width: circleSize,
        height: circleSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: theme.colors.mediaLabel,
        ),
        child: Icon(
          icon,
          size: theme.spacing.spacingM,
          color: theme.colors.onMedia,
        ),
      ),
    );
  }
}
