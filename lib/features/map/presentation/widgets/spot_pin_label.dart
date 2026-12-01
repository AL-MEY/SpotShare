import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

class SpotPinLabel extends StatelessWidget {
  const SpotPinLabel({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.surface,
        borderRadius: BorderRadius.circular(theme.radius.rS),
        boxShadow: theme.shadows.float,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacing.spacingS,
          vertical: theme.spacing.spacing2xs,
        ),
        child: Text(
          title,
          style: theme.textStyles.b3.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colors.foreground,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
