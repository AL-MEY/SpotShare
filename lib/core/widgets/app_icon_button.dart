import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Bouton rond des en-têtes : fermer, revenir en arrière, action secondaire.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.onMedia = false,
    this.size = defaultSize,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  // Variante translucide, lisible posée sur une photo.
  final bool onMedia;

  static const defaultSize = 44.0;

  // 48 à côté d'un autre bouton rond de la carte, 44 dans un en-tête.
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed == null
          ? null
          : () {
              AppHaptics.tap();
              onPressed!();
            },
      iconSize: theme.spacing.spacingL,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        fixedSize: Size.square(size),
        minimumSize: Size.square(size),
        backgroundColor: onMedia ? colors.mediaButton : colors.surface,
        foregroundColor: onMedia ? colors.onMedia : colors.foreground,
        shadowColor: colors.scrim,
        elevation: onMedia ? 0 : theme.spacing.spacing2xs,
      ),
    );
  }
}
