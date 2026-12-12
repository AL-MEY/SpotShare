import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/widgets/app_segmented_control.dart';
import 'package:spotshare/features/map/domain/entities/place_spots_sort.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

// « Plus récents » / « Plus aimés » : ordre de la liste des spots d'un même endroit.
class PlaceSpotsSortSwitch extends ConsumerWidget {
  const PlaceSpotsSortSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.map.place;
    final sort = ref.watch(placeSpotsSortProvider);
    return Semantics(
      container: true,
      label: t.sort,
      child: AppSegmentedControl(
        segments: [
          ButtonSegment(
            value: PlaceSpotsSort.recent,
            label: Text(t.sortRecent),
            icon: const Icon(Icons.schedule_rounded),
          ),
          ButtonSegment(
            value: PlaceSpotsSort.mostLiked,
            label: Text(t.sortLiked),
            icon: const Icon(Icons.favorite_rounded),
          ),
        ],
        selected: sort,
        onChanged: (value) =>
            ref.read(placeSpotsSortProvider.notifier).select(value),
      ),
    );
  }
}
