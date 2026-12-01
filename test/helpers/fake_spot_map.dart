import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/features/map/domain/entities/map_marker.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/map/presentation/widgets/cluster_pin.dart';
import 'package:spotshare/features/map/presentation/widgets/spot_pin.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

// Remplace la carte MapLibre (moteur natif absent sous flutter test) : mêmes marqueurs, posés dans un Wrap.
class FakeSpotMap extends ConsumerWidget {
  const FakeSpotMap({super.key, required this.center});

  final GeoPosition center;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedId = ref.watch(selectedSpotIdProvider);
    return Center(
      child: Wrap(
        children: [
          for (final marker in ref.watch(mapMarkersProvider))
            switch (marker) {
              SpotMarker(:final spot) => SpotPin(
                spot: spot,
                selected: spot.id == selectedId,
              ),
              ClusterMarker() => SizedBox.fromSize(
                size: ClusterPin.size,
                child: ClusterPin(cluster: marker),
              ),
            },
        ],
      ),
    );
  }
}

class FakeMapCamera implements MapCamera {
  final moves = <({GeoPosition target, double? zoom, MapFraming framing})>[];
  final tilts = <bool>[];

  @override
  void moveTo(
    GeoPosition target, {
    double? zoom,
    MapFraming framing = MapFraming.visibleArea,
  }) => moves.add((target: target, zoom: zoom, framing: framing));

  @override
  void setTilted({required bool tilted}) => tilts.add(tilted);
}
