import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Une section du formulaire : titre, contenu, et l'erreur de la section s'il y en a une.
class EditorSection extends StatelessWidget {
  const EditorSection({
    required this.title,
    required this.child,
    this.trailing,
    this.error,
    super.key,
  });

  final String title;
  final Widget child;
  final String? trailing;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final trailing = this.trailing;
    final error = this.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: theme.spacing.spacingXs,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(title, style: theme.textStyles.h3),
              ),
            ),
            if (trailing != null)
              Text(
                trailing,
                style: theme.textStyles.b3.copyWith(
                  color: theme.colors.foregroundMuted,
                ),
              ),
          ],
        ),
        child,
        if (error != null)
          Text(
            error,
            style: theme.textStyles.b3.copyWith(color: theme.colors.error),
          ),
      ],
    );
  }
}
