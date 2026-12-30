import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/widgets/radius_slider.dart';
import 'package:spotshare/features/feed/domain/entities/feed_zone.dart';
import 'package:spotshare/features/feed/presentation/providers/feed_providers.dart';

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
    final radius = ref.watch(
      feedZoneProvider.select((zone) => zone.radiusInMeters),
    );
    final index =
        _dragIndex ?? _radii.indexOf(radius).clamp(0, _radii.length - 1);
    return RadiusSlider(
      radiiInMeters: _radii,
      index: index,
      onChanged: (value) => setState(() => _dragIndex = value),
      onChangeEnd: (value) {
        ref.read(feedZoneProvider.notifier).setRadius(_radii[value]);
        setState(() => _dragIndex = null);
      },
    );
  }
}
