import 'package:flutter/material.dart';
import 'package:spotshare/core/layout/breakpoints.dart';
import 'package:spotshare/features/map/presentation/widgets/map_canvas.dart';
import 'package:spotshare/features/map/presentation/widgets/map_overlays.dart';
import 'package:spotshare/features/map/presentation/widgets/nearby_spots_panel.dart';
import 'package:spotshare/features/map/presentation/widgets/nearby_spots_sheet.dart';

// Accueil : la carte des spots autour de soi. Panneau en bas sur téléphone, colonne à gauche sur écran large.
class MapPage extends StatelessWidget {
  const MapPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (WindowSize.fromWidth(constraints.maxWidth) ==
              WindowSize.expanded) {
            return const Row(
              children: [
                NearbySpotsPanel(),
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [MapCanvas(), MapOverlays()],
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
              const MapOverlays(),
              const NearbySpotsSheet(),
            ],
          );
        },
      ),
    );
  }
}
