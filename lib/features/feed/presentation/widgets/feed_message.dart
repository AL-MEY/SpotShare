import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Message centré sur le fond noir du feed (vide, erreur), avec ses boutons éventuels.
class FeedMessage extends StatelessWidget {
  const FeedMessage({
    super.key,
    required this.icon,
    required this.message,
    this.title,
    this.actions = const [],
  });

  // Largeur de lecture confortable, même sur tablette.
  static const _maxWidth = 360.0;

  final IconData icon;
  final String? title;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final title = this.title;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        child: Padding(
          padding: EdgeInsets.all(theme.spacing.spacingXl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: theme.spacing.spacingM,
            children: [
              Icon(icon, size: theme.spacing.spacing3xl, color: colors.onMedia),
              if (title != null)
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textStyles.h3.copyWith(color: colors.onMedia),
                ),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textStyles.b2.copyWith(color: colors.onMedia),
              ),
              ...actions,
            ],
          ),
        ),
      ),
    );
  }
}
