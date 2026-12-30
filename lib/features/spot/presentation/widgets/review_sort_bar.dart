import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/review_query.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ReviewSortBar extends ConsumerWidget {
  const ReviewSortBar({super.key, required this.spotId});

  final String spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = context.t.spot;
    final query = ref.watch(reviewQueryProvider(spotId));
    final count = ref.watch(
      spotProvider(spotId).select((s) {
        final distribution = s.value?.ratingDistribution;
        if (distribution == null) return 0;
        return query.filter.ratings.fold(
          0,
          (sum, stars) => sum + distribution.countOf(stars),
        );
      }),
    );
    final labels = {
      ReviewSort.recent: t.reviews.sort.recent,
      ReviewSort.best: t.reviews.sort.best,
    };
    return Row(
      children: [
        Expanded(
          child: Text(
            t.ratingCount(n: count),
            style: theme.textStyles.b2.copyWith(
              color: theme.colors.foregroundMuted,
            ),
          ),
        ),
        PopupMenuButton<ReviewSort>(
          tooltip: t.reviews.sort.label,
          initialValue: query.sort,
          onOpened: AppHaptics.tap,
          onSelected: (sort) {
            AppHaptics.selection();
            ref.read(reviewQueryProvider(spotId).notifier).setSort(sort);
          },
          itemBuilder: (_) => [
            for (final MapEntry(key: sort, value: label) in labels.entries)
              PopupMenuItem(value: sort, child: Text(label)),
          ],
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: theme.spacing.spacingXs),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: theme.spacing.spacing2xs,
              children: [
                Text(labels[query.sort]!, style: theme.textStyles.l1),
                Icon(Icons.expand_more_rounded, size: theme.spacing.spacingL),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
