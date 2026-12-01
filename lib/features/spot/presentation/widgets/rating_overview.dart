import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/format/one_decimal.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/rating_stars.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/rating_bars.dart';
import 'package:spotshare/i18n/strings.g.dart';

class RatingOverview extends ConsumerWidget {
  const RatingOverview({super.key, required this.spotId});

  final String spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = context.t;
    final (average, count, distribution) = ref.watch(
      spotProvider(spotId).select(
        (s) => (
          s.value?.averageRating ?? 0,
          s.value?.ratingCount ?? 0,
          s.value?.ratingDistribution,
        ),
      ),
    );
    return Row(
      spacing: theme.spacing.spacingM,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: theme.spacing.spacing3xs,
          children: [
            Text(formatOneDecimal(t, average), style: theme.textStyles.h1),
            RatingStars(value: average, size: theme.spacing.spacingM),
            Text(
              t.spot.ratingCount(n: count),
              style: theme.textStyles.b3.copyWith(
                color: theme.colors.foregroundMuted,
              ),
            ),
          ],
        ),
        if (distribution != null)
          Expanded(child: RatingBars(distribution: distribution)),
      ],
    );
  }
}
