import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/i18n/strings.g.dart';

class MyPositionButton extends StatelessWidget {
  const MyPositionButton({
    required this.isLoading,
    required this.onPressed,
    super.key,
  });

  static const height = 44.0;

  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final iconSize = theme.spacing.spacingL;
    return ElevatedButton.icon(
      onPressed: AppHaptics.withTap(isLoading ? null : onPressed),
      icon: isLoading
          ? SizedBox.square(
              dimension: iconSize,
              child: CircularProgressIndicator(
                strokeWidth: theme.stroke.strokeM,
              ),
            )
          : Icon(Icons.my_location, size: iconSize),
      label: Text(context.t.spotEditor.location.useMyPosition),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(height, height),
        backgroundColor: theme.colors.surface,
        foregroundColor: theme.colors.foreground,
        disabledBackgroundColor: theme.colors.surface,
        shadowColor: theme.colors.scrim,
        elevation: theme.spacing.spacing2xs,
        textStyle: theme.textStyles.l1,
        padding: EdgeInsets.symmetric(horizontal: theme.spacing.spacingM),
      ),
    );
  }
}
