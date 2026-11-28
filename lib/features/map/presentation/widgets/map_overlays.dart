import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/presentation/widgets/map_category_chips.dart';
import 'package:spotshare/features/map/presentation/widgets/map_locate_button.dart';
import 'package:spotshare/features/map/presentation/widgets/map_search_bar.dart';

// Commandes flottantes au-dessus de la carte : recherche, filtres, recentrage.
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
            child: const Align(
              alignment: Alignment.centerRight,
              child: MapLocateButton(),
            ),
          ),
        ],
      ),
    );
  }
}
