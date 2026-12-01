import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/review_query.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_choice_chip.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ReviewFilterChips extends ConsumerWidget {
  const ReviewFilterChips({super.key, required this.spotId});

  final String spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = context.t.spot.reviews.filters;
    final current = ref.watch(
      reviewQueryProvider(spotId).select((q) => q.filter),
    );
    final labels = {
      ReviewFilter.all: t.all,
      ReviewFilter.fiveStars: t.fiveStars,
      ReviewFilter.fourStars: t.fourStars,
      ReviewFilter.threeOrLess: t.threeOrLess,
    };
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: theme.spacing.spacingXs,
        children: [
          for (final MapEntry(key: filter, value: label) in labels.entries)
            SpotChoiceChip(
              label: label,
              selected: filter == current,
              onTap: () => ref
                  .read(reviewQueryProvider(spotId).notifier)
                  .setFilter(filter),
            ),
        ],
      ),
    );
  }
}
