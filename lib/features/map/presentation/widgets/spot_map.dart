import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre/maplibre.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/presentation/map_style.dart';
import 'package:spotshare/features/map/presentation/maplibre_camera.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/map/presentation/providers/map_zone_providers.dart';
import 'package:spotshare/features/map/presentation/widgets/spot_markers_layer.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

class SpotMap extends ConsumerWidget {
  const SpotMap({super.key, required this.center, this.bottomInset = 0});

  final GeoPosition center;
  final double bottomInset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final padding = EdgeInsets.only(bottom: bottomInset);
    return LayoutBuilder(
      builder: (context, constraints) => MapLibreMap(
        options: MapOptions(
          style: MapStyle.json(buildMapStyle(theme.colors)),
          initCamera: CameraUpdate.position(
            center: Geographic(lon: center.longitude, lat: center.latitude),
            zoom: initialMapZoom,
            pitch: MapLibreCamera.tiltedPitch,
            bearing: MapLibreCamera.tiltedBearing,
            padding: padding,
          ),
        ),
        onMapCreated: (controller) => ref
            .read(mapCameraProvider.notifier)
            .attach(
              MapLibreCamera(
                controller,
                padding: padding,
                viewportHeight: constraints.maxHeight,
              ),
            ),
        // Un changement de thème recharge le style : on y remet la vue choisie.
        onStyleLoaded: (style) => MapLibreCamera.showBuildings(
          style,
          tilted: ref.read(mapTiltedProvider),
        ),
        onCameraMoveEnd: (event) {
          final camera = event.camera;
          final center = GeoPosition(
            latitude: camera.center.lat,
            longitude: camera.center.lon,
          );
          ref.read(mapZoomProvider.notifier).update(camera.zoom);
          ref.read(viewedMapCenterProvider.notifier).follow(center);
          ref
              .read(movedSearchAreaProvider.notifier)
              .follow(center, zoom: camera.zoom);
        },
        onClick: (_) => ref.read(selectedSpotIdProvider.notifier).select(null),
        children: [
          const SpotMarkersLayer(),
          SourceAttribution(
            padding: EdgeInsets.only(
              right: theme.spacing.spacingXs,
              bottom: bottomInset + theme.spacing.spacingXs,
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
    );
  }
}
