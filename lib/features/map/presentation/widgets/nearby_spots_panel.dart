import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/presentation/widgets/location_notice.dart';
import 'package:spotshare/features/map/presentation/widgets/nearby_spots_list.dart';

class NearbySpotsPanel extends StatelessWidget {
  const NearbySpotsPanel({super.key});

  static const width = 400.0;

  @override
  Widget build(BuildContext context) {
    final spacing = context.appTheme.spacing;
    return SizedBox(
      width: width,
      child: Material(
        color: context.appTheme.colors.background,
        child: SafeArea(
          right: false,
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  spacing.spacingL,
                  spacing.spacingL,
                  spacing.spacingL,
                  spacing.spacingS,
                ),
                sliver: const SliverToBoxAdapter(child: LocationNotice()),
              ),
              const NearbySpotsList(),
              SliverToBoxAdapter(child: SizedBox(height: spacing.spacingL)),
            ],
          ),
        ),
      ),
    );
  }
}
