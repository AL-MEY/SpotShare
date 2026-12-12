import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/format/distance_label.dart';
import 'package:spotshare/features/feed/domain/entities/feed_zone.dart';
import 'package:spotshare/features/feed/presentation/providers/feed_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Rayon de la zone, par crans (500 m … 20 km). Le feed n'est rechargé qu'au lâcher du curseur.
class FeedRadiusSlider extends ConsumerStatefulWidget {
  const FeedRadiusSlider({super.key});

  @override
  ConsumerState<FeedRadiusSlider> createState() => _FeedRadiusSliderState();
}

class _FeedRadiusSliderState extends ConsumerState<FeedRadiusSlider> {
  // Cran affiché pendant le glissement (état visuel local) ; null = celui de la zone.
  int? _dragIndex;

  static const _radii = FeedZone.radiiInMeters;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final radius = ref.watch(
      feedZoneProvider.select((zone) => zone.radiusInMeters),
    );
    final index =
        _dragIndex ?? _radii.indexOf(radius).clamp(0, _radii.length - 1);
    final label = distanceLabel(t, _radii[index]);
    return Slider(
      value: index.toDouble(),
      max: (_radii.length - 1).toDouble(),
      divisions: _radii.length - 1,
      label: label,
      semanticFormatterCallback: (_) => label,
      onChanged: (value) {
        if (value.round() != index) AppHaptics.selection();
        setState(() => _dragIndex = value.round());
      },
      onChangeEnd: (value) {
        ref.read(feedZoneProvider.notifier).setRadius(_radii[value.round()]);
        setState(() => _dragIndex = null);
      },
    );
  }
}
