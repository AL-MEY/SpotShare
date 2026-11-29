import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/presentation/widgets/map_add_spot_button.dart';
import 'package:spotshare/features/map/presentation/widgets/map_category_chips.dart';
import 'package:spotshare/features/map/presentation/widgets/map_locate_button.dart';
import 'package:spotshare/features/map/presentation/widgets/map_search_bar.dart';
import 'package:spotshare/features/map/presentation/widgets/map_tilt_button.dart';

class MapOverlays extends StatelessWidget {
  const MapOverlays({this.notice, super.key});

  // Affiché à gauche, en face des boutons ronds.
  final Widget? notice;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              theme.spacing.spacingM,
              theme.spacing.spacingXs,
              theme.spacing.spacingM,
              theme.spacing.spacingXs,
            ),
            child: const MapSearchBar(),
          ),
          const MapCategoryChips(),
          Padding(
            padding: EdgeInsets.all(theme.spacing.spacingM),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: theme.spacing.spacingXs,
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: notice ?? const SizedBox.shrink(),
                  ),
                ),
                Column(
                  spacing: theme.spacing.spacingXs,
                  children: const [
                    MapAddSpotButton(),
                    MapLocateButton(),
                    MapTiltButton(),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
