import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/i18n/strings.g.dart';

class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final line = Expanded(child: Divider(color: theme.colors.border));
    return ExcludeSemantics(
      child: Row(
        spacing: theme.spacing.spacingS,
        children: [
          line,
          Text(
            context.t.auth.or,
            style: theme.textStyles.b3.copyWith(
              color: theme.colors.foregroundMuted,
            ),
          ),
          line,
        ],
      ),
    );
  }
}
