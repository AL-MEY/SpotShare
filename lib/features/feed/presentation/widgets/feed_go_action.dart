import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/geo/external_map_urls.dart';
import 'package:spotshare/core/widgets/open_external_url.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_action_button.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/i18n/strings.g.dart';

// « Y aller » : itinéraire à pied dans Plans (iOS) ou Google Maps (Android).
class FeedGoAction extends ConsumerWidget {
  const FeedGoAction({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.feed.actions;
    return FeedActionButton(
      tooltip: t.go,
      label: t.go,
      icon: const Icon(Icons.near_me_rounded),
      onPressed: () {
        HapticFeedback.selectionClick();
        openExternalUrl(
          context,
          ref,
          directionsUrl(spot.location, apple: usesAppleMaps(context)),
        );
      },
    );
  }
}
