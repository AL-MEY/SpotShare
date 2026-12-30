import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';

class PhotoSourceButton extends StatelessWidget {
  const PhotoSourceButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  });

  static const height = 52.0;

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return OutlinedButton.icon(
      onPressed: AppHaptics.withTap(onPressed),
      icon: Icon(icon),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(height),
        backgroundColor: theme.colors.surface,
        foregroundColor: theme.colors.foreground,
        side: BorderSide(
          color: theme.colors.border,
          width: theme.stroke.strokeS,
        ),
      ),
    );
  }
}
