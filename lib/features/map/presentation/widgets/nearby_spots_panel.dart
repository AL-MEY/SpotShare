import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/presentation/widgets/nearby_spots_header.dart';
import 'package:spotshare/features/map/presentation/widgets/nearby_spots_list.dart';

// Liste des spots proches en colonne fixe, pour les écrans larges.
class NearbySpotsPanel extends StatelessWidget {
  const NearbySpotsPanel({super.key});

  static const width = 400.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return SizedBox(
      width: width,
      child: Material(
        color: theme.colors.background,
        child: SafeArea(
          right: false,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: SizedBox(height: theme.spacing.spacingL),
              ),
              const SliverToBoxAdapter(child: NearbySpotsHeader()),
              const NearbySpotsList(),
              SliverToBoxAdapter(
                child: SizedBox(height: theme.spacing.spacingL),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
