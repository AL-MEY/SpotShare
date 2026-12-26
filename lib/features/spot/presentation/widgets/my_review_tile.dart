import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/rating_stars.dart';
import 'package:spotshare/features/spot/domain/entities/spot_review.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_author_row.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_body.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_navigation.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_replies.dart';
import 'package:spotshare/i18n/strings.g.dart';

class MyReviewTile extends ConsumerWidget {
  const MyReviewTile({super.key, required this.spotId, required this.review});

  final String spotId;
  final SpotReview review;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    return Container(
      padding: EdgeInsets.all(theme.spacing.spacingS),
      decoration: BoxDecoration(
        border: Border.all(
          color: theme.colors.action,
          width: theme.stroke.strokeM,
        ),
        borderRadius: BorderRadius.circular(theme.radius.rM),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: theme.spacing.spacingXs,
        children: [
          ReviewAuthorRow(
            authorId: review.authorId,
            date: review.updatedAt,
            isMine: true,
            avatarSize: theme.spacing.spacing3xl - theme.spacing.spacing2xs,
            dateLeading: RatingStars(
              value: review.rating.value.toDouble(),
              size: theme.spacing.spacingS,
            ),
            trailing: AppButton(
              size: AppButtonSize.small,
              label: context.t.spot.reviews.edit,
              variant: AppButtonVariant.muted,
              onPressed: () => openReviewComposer(context, ref, spotId),
            ),
          ),
          ReviewBody(spotId: spotId, review: review),
          ReviewReplies(
            reviewKey: (spotId: spotId, reviewId: review.authorId),
            review: review,
          ),
        ],
      ),
    );
  }
}
