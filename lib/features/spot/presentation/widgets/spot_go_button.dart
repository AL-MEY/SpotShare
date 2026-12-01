import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/external_map_urls.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_distance_providers.dart';
import 'package:spotshare/features/spot/presentation/travel_estimate.dart';
import 'package:spotshare/features/spot/presentation/widgets/open_external_url.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotGoButton extends ConsumerWidget {
  const SpotGoButton({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.spot;
    final distance = ref.watch(spotDistanceProvider(spot.id));
    final label = distance == null
        ? t.go
        : t.goWithTime(n: travelMinutes(distance, TravelMode.walking));
    return FilledButton.icon(
      onPressed: () => openExternalUrl(
        context,
        ref,
        directionsUrl(spot.location, apple: usesAppleMaps(context)),
      ),
      icon: const Icon(Icons.near_me_rounded),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}
