import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/format/one_decimal.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_action_button.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_navigation.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Étoile et note moyenne : ouvre le formulaire d'avis par-dessus le feed.
class FeedRateAction extends ConsumerWidget {
  const FeedRateAction({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    return FeedActionButton(
      tooltip: t.feed.actions.rate,
      label: spot.ratingCount == 0
          ? t.feed.actions.rate
          : formatOneDecimal(t, spot.averageRating),
      iconColor: context.appTheme.colors.accent,
      icon: const Icon(Icons.star_rounded),
      onPressed: () => openReviewComposer(context, ref, spot.id),
    );
  }
}
