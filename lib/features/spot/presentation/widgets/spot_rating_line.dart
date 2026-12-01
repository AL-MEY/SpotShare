import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/format/one_decimal.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/rating_stars.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/author_header.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotRatingLine extends ConsumerWidget {
  const SpotRatingLine({
    super.key,
    required this.spotId,
    required this.authorId,
  });

  final String spotId;
  final String authorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = context.t;
    final (average, count) = ref.watch(
      spotProvider(
        spotId,
      ).select((s) => (s.value?.averageRating ?? 0, s.value?.ratingCount ?? 0)),
    );
    final authorState = ref.watch(spotAuthorProvider(authorId));
    final name = authorNameOf(authorState.value);
    final author = switch (name) {
      _ when name.isNotEmpty => t.spot.by(name: name),
      _ when isAuthorPending(authorState) => null,
      _ => t.spot.unknownAuthor,
    };
    final muted = theme.textStyles.b2.copyWith(
      color: theme.colors.foregroundMuted,
    );
    final details = [
      if (count == 0) t.spot.noRating else t.spot.ratingCount(n: count),
      ?author,
    ].join(t.spot.separator);
    return Row(
      spacing: theme.spacing.spacingXs,
      children: [
        if (count > 0) ...[
          RatingStars(value: average, size: theme.spacing.spacingM),
          Text(formatOneDecimal(t, average), style: theme.textStyles.l1),
        ],
        Expanded(
          child: Text(
            count > 0 ? '${t.spot.separator}$details' : details,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: muted,
          ),
        ),
      ],
    );
  }
}
