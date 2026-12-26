import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Un titre de section, une explication facultative et le réglage dessous.
class SettingsSection extends StatelessWidget {
  const SettingsSection({
    super.key,
    required this.title,
    this.hint,
    required this.child,
  });

  final String title;
  final String? hint;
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
          if (hint case final hint?)
            Text(
              hint,
              style: theme.textStyles.b3.copyWith(
                color: theme.colors.foregroundMuted,
              ),
            ),
          child,
        ],
      ),
    );
  }
}
