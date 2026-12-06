import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/format/distance_label.dart';
import 'package:spotshare/core/widgets/location_picker.dart';
import 'package:spotshare/features/feed/domain/entities/feed_zone.dart';
import 'package:spotshare/features/feed/presentation/providers/feed_providers.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_media_chip.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_zone_sheet.dart';
import 'package:spotshare/i18n/strings.g.dart';

// « Autour de moi · 2 km » : la zone de l'onglet « À proximité ». Un tap ouvre son réglage.
class FeedZoneChip extends ConsumerWidget {
  const FeedZoneChip({super.key, required this.locationPicker});

  final LocationPickerBuilder locationPicker;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final zone = ref.watch(feedZoneProvider);
    final (place, icon) = switch (zone.center) {
      AroundMe() => (t.feed.zone.aroundMe, Icons.my_location_rounded),
      ChosenPlace() => (t.feed.zone.chosenPlace, Icons.place_rounded),
    };
    return FeedMediaChip(
      icon: icon,
      trailingIcon: Icons.tune_rounded,
      tooltip: t.feed.zone.edit,
      label: t.feed.zone.label(
        place: place,
        radius: distanceLabel(t, zone.radiusInMeters),
      ),
      onTap: () {
        HapticFeedback.selectionClick();
        showFeedZoneSheet(context, locationPicker: locationPicker);
      },
    );
  }
}
