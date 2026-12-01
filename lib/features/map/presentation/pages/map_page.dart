import 'package:flutter/material.dart';
import 'package:spotshare/core/layout/breakpoints.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/status_bar_style.dart';
import 'package:spotshare/features/map/presentation/widgets/map_canvas.dart';
import 'package:spotshare/features/map/presentation/widgets/map_navigation_bar.dart';
import 'package:spotshare/features/map/presentation/widgets/map_overlays.dart';
import 'package:spotshare/features/map/presentation/widgets/nearby_spots_panel.dart';
import 'package:spotshare/features/map/presentation/widgets/nearby_spots_sheet.dart';

class MapPage extends StatelessWidget {
  const MapPage({this.notice, super.key});

  // Message posé sur la carte par une autre feature (spots en attente de publication), fourni par le routeur.
  final Widget? notice;

  @override
  Widget build(BuildContext context) {
    return StatusBarStyle.forBackground(
      context.appTheme.colors.mapLand,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: LayoutBuilder(
          builder: (context, constraints) {
            if (WindowSize.fromWidth(constraints.maxWidth) ==
                WindowSize.expanded) {
              return Row(
                children: [
                  const NearbySpotsPanel(),
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const MapCanvas(),
                        MapOverlays(notice: notice),
                        const MapNavigationBar(),
                      ],
                    ),
                  ),
                ],
              );
            }
            return Stack(
              fit: StackFit.expand,
              children: [
                MapCanvas(
                  bottomInset:
                      constraints.maxHeight * NearbySpotsSheet.restingSize,
                ),
                MapOverlays(notice: notice),
                const NearbySpotsSheet(),
                const MapNavigationBar(),
              ],
            );
          },
        ),
      ),
    );
  }
}
