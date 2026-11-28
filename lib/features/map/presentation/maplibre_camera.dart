import 'package:flutter/widgets.dart';
import 'package:maplibre/maplibre.dart';
import 'package:spotshare/features/map/presentation/map_style.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

class MapLibreCamera implements MapCamera {
  const MapLibreCamera(this._controller, {this.padding = EdgeInsets.zero});

  static const tiltedPitch = 50.0;
  static const tiltedBearing = -20.0;

  final MapController _controller;
  final EdgeInsets padding;

  @override
  void moveTo(GeoPosition target, {double? zoom}) {
    _controller.animateCamera(
      CameraUpdate.position(
        center: Geographic(lon: target.longitude, lat: target.latitude),
        zoom: zoom,
        padding: padding,
      ),
    );
  }

  @override
  void setTilted({required bool tilted}) {
    showBuildings(_controller.style, tilted: tilted);
    _controller.animateCamera(
      CameraUpdate.position(
        pitch: tilted ? tiltedPitch : 0,
        bearing: tilted ? tiltedBearing : 0,
        padding: padding,
      ),
    );
  }

  // Bâtiments extrudés en 3D, simples empreintes en 2D. À rappeler après chaque chargement de style.
  static void showBuildings(StyleController? style, {required bool tilted}) {
    style?.layers[buildings3dLayerId]?.visible = tilted;
    style?.layers[buildingsFlatLayerId]?.visible = !tilted;
  }
}
