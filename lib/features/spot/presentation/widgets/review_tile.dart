import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_body.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_replies.dart';

class ReviewTile extends ConsumerWidget {
  const ReviewTile({super.key, required this.spotId, required this.reviewId});

  final String spotId;
  final String reviewId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = (spotId: spotId, reviewId: reviewId);
    final review = ref.watch(reviewProvider(key));
    // L'avis a disparu du flux : la tuile s'efface, même dépliée.
    if (review == null) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: context.appTheme.spacing.spacingXs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ReviewBody(review: review),
          ReviewReplies(reviewKey: key, review: review),
        ],
      ),
    );
  }
}
