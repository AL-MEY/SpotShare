import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Un titre de section et son réglage dessous.
class SettingsSection extends StatelessWidget {
  const SettingsSection({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: theme.spacing.spacingXl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: theme.spacing.spacingS,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: theme.textStyles.h3),
          ),
          child,
        ],
      ),
    );
  }
}
