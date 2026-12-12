import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';

enum AppButtonVariant { filled, outlined, text }

// Le style (hauteur, forme, typo) vient des thèmes Material posés dans app_theme_impl.dart.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.filled,
    this.isLoading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final onPressed = isLoading || this.onPressed == null
        ? null
        : () {
            AppHaptics.tap();
            this.onPressed!();
          };
    final child = isLoading
        ? SizedBox.square(
            dimension: theme.spacing.spacingL,
            child: CircularProgressIndicator(strokeWidth: theme.stroke.strokeM),
          )
        : Text(label);
    return switch (variant) {
      AppButtonVariant.filled => FilledButton(
        onPressed: onPressed,
        child: child,
      ),
      AppButtonVariant.outlined => OutlinedButton(
        onPressed: onPressed,
        child: child,
      ),
      AppButtonVariant.text => TextButton(onPressed: onPressed, child: child),
    };
  }
}
