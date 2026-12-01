import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre/maplibre.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/location_picker.dart';
import 'package:spotshare/features/map/presentation/map_style.dart';
import 'package:spotshare/features/map/presentation/maplibre_camera.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/map/presentation/widgets/pin_painter.dart';
import 'package:spotshare/features/map/presentation/widgets/spot_pin.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

class LocationPickerMap extends ConsumerStatefulWidget {
  const LocationPickerMap({
    super.key,
    required this.initialCenter,
    required this.controller,
    required this.onMoved,
  });

  final GeoPosition? initialCenter;
  final LocationPickerController controller;
  final ValueChanged<GeoPosition> onMoved;

  @override
  ConsumerState<LocationPickerMap> createState() => _LocationPickerMapState();
}

class _LocationPickerMapState extends ConsumerState<LocationPickerMap> {
  @override
  void dispose() {
    widget.controller.attach(null);
    super.dispose();
  }

  void _onCameraMoveEnd(MapEventCameraMoveEnd event) {
    if (event.reason != CameraChangeReason.gesture) return;
    final center = event.camera.center;
    widget.onMoved(GeoPosition(latitude: center.lat, longitude: center.lon));
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final center = widget.initialCenter ?? ref.watch(mapCenterProvider).value;
    if (center == null) return ColoredBox(color: theme.colors.mapLand);
    final pinLift = (SpotPin.size.height - PinPainter.shadowHeight) / 2;
    return Stack(
      fit: StackFit.expand,
      children: [
        MapLibreMap(
          options: MapOptions(
            style: MapStyle.json(buildMapStyle(theme.colors)),
            initCamera: CameraUpdate.position(
              center: Geographic(lon: center.longitude, lat: center.latitude),
              zoom: initialMapZoom,
            ),
            gestures: const MapGestures(
              secondaryDrag: false,
              twoFingerDrag: false,
            ),
          ),
          onMapCreated: (controller) =>
              widget.controller.attach(MapLibreCamera(controller).moveTo),
          onStyleLoaded: (style) =>
              MapLibreCamera.showBuildings(style, tilted: false),
          onCameraMoveEnd: _onCameraMoveEnd,
          children: [
            SourceAttribution(
              padding: EdgeInsets.only(
                right: theme.spacing.spacingXs,
                bottom: theme.spacing.spacingXs,
              ),
              showMapLibre: false,
              backgroundColor: theme.colors.background,
              iconColor: theme.colors.foreground,
              textStyle: theme.textStyles.b3.copyWith(
                color: theme.colors.foreground,
              ),
            ),
          ],
        ),
        IgnorePointer(
          child: Center(
            child: Transform.translate(
              offset: Offset(0, -pinLift),
              child: CustomPaint(
                size: SpotPin.size,
                painter: PinPainter(
                  fill: theme.colors.accent,
                  outline: theme.colors.background,
                  outlineWidth: theme.stroke.strokeL,
                  shadow: theme.colors.mediaButton,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
