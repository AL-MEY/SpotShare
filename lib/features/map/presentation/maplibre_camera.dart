import 'package:flutter/widgets.dart';
import 'package:maplibre/maplibre.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

class MapLibreCamera implements MapCamera {
  const MapLibreCamera(this._controller, {this.padding = EdgeInsets.zero});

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
}
