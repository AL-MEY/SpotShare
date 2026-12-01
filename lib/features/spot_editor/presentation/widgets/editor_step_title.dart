import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

class EditorStepTitle extends StatelessWidget {
  const EditorStepTitle({required this.title, this.subtitle, super.key});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final subtitle = this.subtitle;
    return Padding(
      padding: EdgeInsets.only(top: theme.spacing.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: theme.spacing.spacingXs,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: theme.textStyles.h1),
          ),
          if (subtitle != null)
            Text(
              subtitle,
              style: theme.textStyles.b1.copyWith(
                color: theme.colors.foregroundMuted,
              ),
            ),
        ],
      ),
    );
  }
}
