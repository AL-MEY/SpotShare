import 'package:flutter/material.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_message.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Le spot à modifier est introuvable, n'est pas le nôtre, ou n'a pas pu être chargé.
class SpotEditorUnavailable extends StatelessWidget {
  const SpotEditorUnavailable({required this.failure, this.onRetry, super.key});

  final Failure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final theme = context.appTheme;
    final onRetry = this.onRetry;
    return Scaffold(
      appBar: AppBar(title: Text(t.spotEditor.editTitle)),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(theme.spacing.spacingL),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: theme.spacing.spacingS,
              children: [
                Icon(Icons.error_outline, color: theme.colors.error),
                Text(
                  failure.title(t),
                  style: theme.textStyles.h3,
                  textAlign: TextAlign.center,
                ),
                Text(
                  failure.message(t),
                  style: theme.textStyles.b2.copyWith(
                    color: theme.colors.foregroundMuted,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (onRetry != null)
                  FilledButton(onPressed: onRetry, child: Text(t.errors.retry)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
