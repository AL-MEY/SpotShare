import 'package:flutter/widgets.dart';
import 'package:maplibre/maplibre.dart';
import 'package:spotshare/features/map/presentation/map_style.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

class MapLibreCamera implements MapCamera {
  const MapLibreCamera(
    this._controller, {
    this.padding = EdgeInsets.zero,
    this.viewportHeight,
  });

  static const tiltedPitch = 50.0;
  static const tiltedBearing = -20.0;

  static const topFraming = 0.22;

  final MapController _controller;

  final EdgeInsets padding;

  final double? viewportHeight;

  @override
  void moveTo(
    GeoPosition target, {
    double? zoom,
    MapFraming framing = MapFraming.visibleArea,
  }) {
    _controller.animateCamera(
      CameraUpdate.position(
        center: Geographic(lon: target.longitude, lat: target.latitude),
        zoom: zoom,
        padding: _paddingFor(framing),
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

  EdgeInsets _paddingFor(MapFraming framing) {
    final height = viewportHeight;
    if (framing == MapFraming.visibleArea || height == null) return padding;
    return EdgeInsets.only(bottom: height * (1 - 2 * topFraming));
  }

  // Bâtiments extrudés en 3D, simples empreintes en 2D. À rappeler après chaque chargement de style.
  static void showBuildings(StyleController? style, {required bool tilted}) {
    style?.layers[buildings3dLayerId]?.visible = tilted;
    style?.layers[buildingsFlatLayerId]?.visible = !tilted;
  }
}
