import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

class SpotCard extends StatelessWidget {
  const SpotCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.surface,
        borderRadius: BorderRadius.circular(theme.radius.rL),
        boxShadow: theme.shadows.float,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(theme.radius.rL),
        child: Padding(
          padding: EdgeInsets.all(theme.spacing.spacingXs),
          child: child,
        ),
      ),
    );
  }
}
