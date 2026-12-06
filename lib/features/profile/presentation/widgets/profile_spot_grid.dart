import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Grille de vignettes sur 3 colonnes, au format portrait (sliver).
class ProfileSpotGrid extends StatelessWidget {
  const ProfileSpotGrid({super.key, required this.children});

  static const columns = 3;
  static const tileAspectRatio = 3 / 4;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final spacing = context.appTheme.spacing;
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: spacing.spacingL),
      sliver: SliverGrid.count(
        crossAxisCount: columns,
        mainAxisSpacing: spacing.spacing2xs,
        crossAxisSpacing: spacing.spacing2xs,
        childAspectRatio: tileAspectRatio,
        children: children,
      ),
    );
  }
}
