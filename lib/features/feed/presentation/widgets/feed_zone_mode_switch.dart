import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/features/feed/domain/entities/feed_zone.dart';
import 'package:spotshare/features/feed/presentation/providers/feed_providers.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Centre de la zone : ma position, ou un point placé sur la carte.
class FeedZoneModeSwitch extends ConsumerWidget {
  const FeedZoneModeSwitch({super.key});

  void _select(WidgetRef ref, bool chosen) {
    HapticFeedback.selectionClick();
    final zone = ref.read(feedZoneProvider.notifier);
    if (!chosen) return zone.aroundMe();
    // Premier point proposé : ma position si elle est connue, sinon le centre par défaut de la carte.
    final start = ref.read(feedUserPositionProvider).value ?? defaultMapCenter;
    zone.choosePlace(start);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.feed.zone;
    final chosen = ref.watch(
      feedZoneProvider.select((zone) => zone.center is ChosenPlace),
    );
    return SegmentedButton<bool>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: false,
          label: Text(t.aroundMe),
          icon: const Icon(Icons.my_location_rounded),
        ),
        ButtonSegment(
          value: true,
          label: Text(t.chosenPlace),
          icon: const Icon(Icons.place_rounded),
        ),
      ],
      selected: {chosen},
      onSelectionChanged: (selection) => _select(ref, selection.single),
    );
  }
}
