import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/format/distance_label.dart';
import 'package:spotshare/core/geo/geo_distance.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/feed/presentation/providers/feed_providers.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/i18n/strings.g.dart';

// « · à 350 m », mesuré à vol d'oiseau depuis ma position. Rien si elle est inconnue.
class FeedDistanceLabel extends ConsumerWidget {
  const FeedDistanceLabel({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final position = ref.watch(feedUserPositionProvider).value;
    if (position == null) return const SizedBox.shrink();
    final t = context.t;
    final theme = context.appTheme;
    final meters = distanceInMeters(
      position.latitude,
      position.longitude,
      spot.location.latitude,
      spot.location.longitude,
    );
    return Text(
      '${t.spot.separator}${t.feed.away(distance: distanceLabel(t, meters))}',
      style: theme.textStyles.l1.copyWith(color: theme.colors.onMedia),
    );
  }
}
