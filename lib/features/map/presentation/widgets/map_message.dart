import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Message centré du panneau (vide, erreur), avec une action facultative.
class MapMessage extends StatelessWidget {
  const MapMessage({
    super.key,
    required this.icon,
    required this.message,
    this.title,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String? title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final title = this.title;
    final actionLabel = this.actionLabel;
    return Padding(
      padding: EdgeInsets.all(theme.spacing.spacingL),
      child: Column(
        spacing: theme.spacing.spacingXs,
        children: [
          Icon(icon, color: theme.colors.foregroundMuted),
          if (title != null)
            Text(
              title,
              style: theme.textStyles.h3,
              textAlign: TextAlign.center,
            ),
          Text(
            message,
            style: theme.textStyles.b2.copyWith(
              color: theme.colors.foregroundMuted,
            ),
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null)
            TextButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}
