import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

class AppDialog extends StatelessWidget {
  const AppDialog({
    required this.title,
    required this.message,
    required this.actions,
    super.key,
  });

  static const _maxWidth = 360.0;

  final String title;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final spacing = theme.spacing;
    return Dialog(
      backgroundColor: colors.surface,
      insetPadding: EdgeInsets.all(spacing.spacingL),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(theme.radius.rL),
        side: BorderSide(color: colors.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(spacing.spacingL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: spacing.spacingXs,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textStyles.h3.copyWith(color: colors.foreground),
              ),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textStyles.b2.copyWith(
                  color: colors.foregroundMuted,
                ),
              ),
              SizedBox(height: spacing.spacingXs),
              ...actions,
            ],
          ),
        ),
      ),
    );
  }
}
