import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_message.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/rating_stars.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_author_row.dart';
import 'package:spotshare/i18n/strings.g.dart';

class LatestReviewPreview extends ConsumerWidget {
  const LatestReviewPreview({
    super.key,
    required this.spotId,
    required this.spotAuthorId,
  });

  final String spotId;
  final String spotAuthorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = context.t;
    final state = ref.watch(latestReviewProvider(spotId));
    final ownSpot = ref.watch(currentUserIdProvider) == spotAuthorId;
    final style = theme.textStyles.b2;
    return switch (state) {
      AsyncData(value: final review?) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: theme.spacing.spacing2xs,
        children: [
          ReviewAuthorRow(
            authorId: review.authorId,
            date: review.createdAt,
            avatarSize: theme.spacing.spacingXl + theme.spacing.spacing2xs,
            trailing: RatingStars(
              value: review.rating.value.toDouble(),
              size: theme.spacing.spacingS,
            ),
          ),
          if (review.hasText)
            Text(
              review.text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
        ],
      ),
      AsyncData() => Text(
        ownSpot ? t.spot.reviews.noneForAuthor : t.spot.reviews.none,
        style: style,
      ),
      AsyncError(:final error) => Text(
        asFailure(error).message(t),
        style: style,
      ),
      _ => const SizedBox.shrink(),
    };
  }
}
