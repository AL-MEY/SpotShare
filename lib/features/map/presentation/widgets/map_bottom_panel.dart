import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_navigation_bar.dart';
import 'package:spotshare/features/map/presentation/widgets/location_notice.dart';
import 'package:spotshare/features/map/presentation/widgets/map_navigation_bar.dart';
import 'package:spotshare/features/map/presentation/widgets/nearby_spots_carousel.dart';
import 'package:spotshare/features/map/presentation/widgets/spot_card.dart';

class MapBottomPanel extends StatelessWidget {
  const MapBottomPanel({super.key, this.showSpots = true});

  final bool showSpots;

  static double mapInsetOf(BuildContext context) {
    final spacing = context.appTheme.spacing;
    return MediaQuery.paddingOf(context).bottom +
        spacing.spacingL +
        AppNavigationBar.height +
        spacing.spacingS +
        SpotCard.height;
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.appTheme.spacing;
    final horizontal = EdgeInsets.symmetric(horizontal: spacing.spacingL);
    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(bottom: spacing.spacingL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: spacing.spacingS,
            children: [
              if (showSpots) ...[
                Padding(padding: horizontal, child: const LocationNotice()),
                const NearbySpotsCarousel(),
              ],
              Padding(padding: horizontal, child: const MapNavigationBar()),
            ],
          ),
        ),
      ),
    );
  }
}
