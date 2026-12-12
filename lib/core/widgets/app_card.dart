import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Carte blanche flottante (surface, coins rL, ombre) : les blocs de la fiche spot.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child});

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
