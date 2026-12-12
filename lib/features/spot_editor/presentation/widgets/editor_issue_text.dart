import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

class EditorIssueText extends StatelessWidget {
  const EditorIssueText(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Semantics(
      liveRegion: true,
      child: Text(
        message,
        style: theme.textStyles.b3.copyWith(color: theme.colors.error),
      ),
    );
  }
}
