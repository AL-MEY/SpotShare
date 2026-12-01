import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

enum SpotPillVariant { outlined, muted, onMedia }

class SpotPillButton extends StatelessWidget {
  const SpotPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = SpotPillVariant.outlined,
    this.icon,
    this.small = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final SpotPillVariant variant;
  final IconData? icon;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final height = small ? theme.spacing.spacing2xl : theme.spacing.spacing4xl;
    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(height, height)),
      fixedSize: WidgetStatePropertyAll(Size.fromHeight(height)),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: theme.spacing.spacingS),
      ),
      textStyle: WidgetStatePropertyAll(
        small ? theme.textStyles.b3 : theme.textStyles.l1,
      ),
      tapTargetSize: MaterialTapTargetSize.padded,
    );
    final text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontWeight: theme.textStyles.l1.fontWeight),
    );
    final child = icon == null
        ? text
        : Row(
            mainAxisSize: MainAxisSize.min,
            spacing: theme.spacing.spacing2xs,
            children: [
              Icon(icon, size: theme.spacing.spacingM),
              Flexible(child: text),
            ],
          );
    return switch (variant) {
      SpotPillVariant.outlined => OutlinedButton(
        onPressed: onPressed,
        style: style,
        child: child,
      ),
      SpotPillVariant.muted => FilledButton(
        onPressed: onPressed,
        style: style.merge(
          FilledButton.styleFrom(
            backgroundColor: colors.border,
            foregroundColor: colors.foreground,
          ),
        ),
        child: child,
      ),
      SpotPillVariant.onMedia => FilledButton(
        onPressed: onPressed,
        style: style.merge(
          FilledButton.styleFrom(
            backgroundColor: colors.mediaButton,
            foregroundColor: colors.onMedia,
          ),
        ),
        child: child,
      ),
    };
  }
}
