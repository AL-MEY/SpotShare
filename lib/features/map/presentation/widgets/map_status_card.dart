import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

class MapStatusCard extends StatelessWidget {
  const MapStatusCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.spacingL),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.surface,
          borderRadius: BorderRadius.circular(theme.radius.rM),
          boxShadow: theme.shadows.float,
        ),
        child: child,
      ),
    );
  }
}
