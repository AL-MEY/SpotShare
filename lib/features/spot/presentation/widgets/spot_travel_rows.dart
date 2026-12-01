import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/features/spot/presentation/distance_format.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_distance_providers.dart';
import 'package:spotshare/features/spot/presentation/travel_estimate.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_place_row.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotTravelRows extends ConsumerWidget {
  const SpotTravelRows({super.key, required this.spotId});

  final String spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final distance = ref.watch(spotDistanceProvider(spotId));
    if (distance == null) return const SizedBox.shrink();
    final t = context.t;
    final place = t.spot.place;
    return Column(
      children: [
        SpotPlaceRow(
          icon: Icons.directions_walk_rounded,
          title: place.walk(n: travelMinutes(distance, TravelMode.walking)),
          subtitle: place.fromYou(distance: formatDistance(t, distance)),
        ),
        SpotPlaceRow(
          icon: Icons.directions_bike_rounded,
          title: place.otherModes(
            bike: travelMinutes(distance, TravelMode.cycling),
            car: travelMinutes(distance, TravelMode.driving),
          ),
          subtitle: place.estimate,
        ),
      ],
    );
  }
}
