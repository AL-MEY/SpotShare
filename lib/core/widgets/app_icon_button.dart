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
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  // Variante translucide, lisible posée sur une photo.
  final bool onMedia;

  static const _size = 44.0;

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
        fixedSize: const Size.square(_size),
        minimumSize: const Size.square(_size),
        backgroundColor: onMedia ? colors.mediaButton : colors.surface,
        foregroundColor: onMedia ? colors.onMedia : colors.foreground,
        shadowColor: colors.scrim,
        elevation: onMedia ? 0 : theme.spacing.spacing2xs,
      ),
    );
  }
}
