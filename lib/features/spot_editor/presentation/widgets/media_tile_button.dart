import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Petit bouton rond posé sur une image : lisible quelle que soit la photo dessous.
class MediaTileButton extends StatelessWidget {
  const MediaTileButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return IconButton(
      icon: Icon(icon, size: theme.spacing.spacingM),
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: theme.colors.mediaButton,
        foregroundColor: theme.colors.onMedia,
      ),
    );
  }
}
