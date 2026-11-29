import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/presentation/widgets/map_add_spot_button.dart';
import 'package:spotshare/features/map/presentation/widgets/map_category_chips.dart';
import 'package:spotshare/features/map/presentation/widgets/map_locate_button.dart';
import 'package:spotshare/features/map/presentation/widgets/map_search_bar.dart';
import 'package:spotshare/features/map/presentation/widgets/map_tilt_button.dart';

class MapOverlays extends StatelessWidget {
  const MapOverlays({super.key});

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
            child: Align(
              alignment: Alignment.centerRight,
              child: Column(
                spacing: theme.spacing.spacingXs,
                children: const [
                  MapAddSpotButton(),
                  MapLocateButton(),
                  MapTiltButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
