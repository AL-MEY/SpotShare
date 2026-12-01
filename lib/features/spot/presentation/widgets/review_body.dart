import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/rating_stars.dart';
import 'package:spotshare/features/spot/domain/entities/spot_review.dart';
import 'package:spotshare/features/spot/presentation/widgets/author_header.dart';

class ReviewBody extends StatelessWidget {
  const ReviewBody({super.key, required this.review});

  final SpotReview review;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return AuthorHeader(
      authorId: review.authorId,
      date: review.createdAt,
      edited: review.isEdited,
      avatarSize: theme.spacing.spacingXl,
      children: [
        RatingStars(
          value: review.rating.value.toDouble(),
          size: theme.spacing.spacingM,
        ),
        if (review.hasText) ...[
          SizedBox(height: theme.spacing.spacing2xs),
          Text(review.text, style: theme.textStyles.b1),
        ],
      ],
    );
  }
}
