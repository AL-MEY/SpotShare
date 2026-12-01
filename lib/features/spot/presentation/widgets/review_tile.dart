import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/rating_stars.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_author_row.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_body.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_replies.dart';

class ReviewTile extends ConsumerWidget {
  const ReviewTile({super.key, required this.spotId, required this.reviewId});

  final String spotId;
  final String reviewId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final key = (spotId: spotId, reviewId: reviewId);
    final review = ref.watch(reviewProvider(key));
    if (review == null) return const SizedBox.shrink();
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: theme.colors.border)),
      ),
      child: Padding(
        padding: EdgeInsets.only(top: theme.spacing.spacingS),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: theme.spacing.spacingXs,
          children: [
            ReviewAuthorRow(
              authorId: review.authorId,
              date: review.createdAt,
              edited: review.isEdited,
              avatarSize: theme.spacing.spacing3xl - theme.spacing.spacing2xs,
              trailing: RatingStars(
                value: review.rating.value.toDouble(),
                size: theme.spacing.spacingM,
              ),
            ),
            ReviewBody(spotId: spotId, review: review),
            ReviewReplies(reviewKey: key, review: review),
          ],
        ),
      ),
    );
  }
}
