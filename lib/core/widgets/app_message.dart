import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// État vide ou erreur, centré : icône, titre, message et actions. onMedia : en clair sur le fond noir du feed.
class AppMessage extends StatelessWidget {
  const AppMessage({
    required this.message,
    this.icon,
    this.title,
    this.actions = const [],
    this.onMedia = false,
    super.key,
  });

  // Largeur de lecture confortable, même sur tablette.
  static const _maxWidth = 360.0;

  final String message;
  final IconData? icon;
  final String? title;
  final List<Widget> actions;
  final bool onMedia;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final strong = onMedia ? colors.onMedia : colors.foreground;
    final muted = onMedia ? colors.onMedia : colors.foregroundMuted;
    final icon = this.icon;
    final title = this.title;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        child: Padding(
          padding: EdgeInsets.all(theme.spacing.spacingL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: theme.spacing.spacingS,
            children: [
              if (icon != null)
                Icon(icon, size: theme.spacing.spacing2xl, color: muted),
              if (title != null)
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textStyles.h3.copyWith(color: strong),
                ),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textStyles.b2.copyWith(color: muted),
              ),
              ...actions,
            ],
          ),
        ),
      ),
    );
  }
}
