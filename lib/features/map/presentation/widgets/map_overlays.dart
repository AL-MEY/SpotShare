import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/presentation/widgets/map_category_chips.dart';
import 'package:spotshare/features/map/presentation/widgets/map_locate_button.dart';
import 'package:spotshare/features/map/presentation/widgets/map_search_bar.dart';
import 'package:spotshare/features/map/presentation/widgets/map_spot_count.dart';
import 'package:spotshare/features/map/presentation/widgets/map_tilt_button.dart';

class MapOverlays extends StatelessWidget {
  const MapOverlays({this.notice, super.key});

  // Affiché à gauche, en face des boutons ronds.
  final Widget? notice;

  @override
  Widget build(BuildContext context) {
    final spacing = context.appTheme.spacing;
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.spacingS,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              spacing.spacingL,
              spacing.spacingXs,
              spacing.spacingL,
              0,
            ),
            child: const MapSearchBar(),
          ),
          const MapCategoryChips(),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.spacingL),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: spacing.spacingXs,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: spacing.spacingXs,
                    children: [const MapSpotCount(), ?notice],
                  ),
                ),
                Column(
                  spacing: spacing.spacingXs,
                  children: const [MapLocateButton(), MapTiltButton()],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
