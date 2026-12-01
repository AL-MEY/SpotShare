import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre/maplibre.dart';
import 'package:spotshare/features/map/domain/entities/map_marker.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/map/presentation/widgets/cluster_pin.dart';
import 'package:spotshare/features/map/presentation/widgets/spot_pin.dart';
import 'package:spotshare/features/map/presentation/widgets/user_location_dot.dart';
import 'package:spotshare/features/map/presentation/widgets/user_location_halo.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

// Seule partie de la carte reconstruite quand les spots, la sélection ou la position changent.
class SpotMarkersLayer extends ConsumerWidget {
  const SpotMarkersLayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedId = ref.watch(selectedSpotIdProvider);
    final userPosition = ref.watch(userPositionProvider).value;
    // Du nord au sud : un marqueur plus proche de la caméra recouvre ceux derrière lui.
    final markers = [...ref.watch(mapMarkersProvider)]
      ..sort((a, b) => b.position.latitude.compareTo(a.position.latitude));
    return WidgetLayer(
      allowInteraction: true,
      markers: [
        if (userPosition != null) ...[
          Marker(
            point: _point(userPosition),
            size: UserLocationHalo.size,
            flat: true,
            child: const UserLocationHalo(),
          ),
          Marker(
            point: _point(userPosition),
            size: UserLocationDot.size,
            child: const UserLocationDot(),
          ),
        ],
        for (final marker in markers)
          switch (marker) {
            SpotMarker(:final spot) => Marker(
              point: _point(marker.position),
              size: spot.id == selectedId ? SpotPin.selectedSize : SpotPin.size,
              alignment: Alignment.bottomCenter,
              child: SpotPin(spot: spot, selected: spot.id == selectedId),
            ),
            ClusterMarker() => Marker(
              point: _point(marker.position),
              size: ClusterPin.size,
              child: ClusterPin(cluster: marker),
            ),
          },
      ],
    );
  }

  Geographic _point(GeoPosition position) =>
      Geographic(lon: position.longitude, lat: position.latitude);
}
