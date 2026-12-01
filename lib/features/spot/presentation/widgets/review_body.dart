import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/spot_review.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_highlight_chips.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_photo_strip.dart';

class ReviewBody extends StatelessWidget {
  const ReviewBody({super.key, required this.spotId, required this.review});

  final String spotId;
  final SpotReview review;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: theme.spacing.spacingXs,
      children: [
        if (review.hasText) Text(review.text, style: theme.textStyles.b2),
        if (review.highlights.isNotEmpty)
          ReviewHighlightChips(highlights: review.highlights),
        if (review.hasPhotos)
          ReviewPhotoStrip(
            spotId: spotId,
            authorId: review.authorId,
            photos: review.photos,
          ),
      ],
    );
  }
}
