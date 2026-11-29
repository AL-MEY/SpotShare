import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/reply_thread.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_body.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ReviewTile extends ConsumerStatefulWidget {
  const ReviewTile({super.key, required this.spotId, required this.reviewId});

  final String spotId;
  final String reviewId;

  @override
  ConsumerState<ReviewTile> createState() => _ReviewTileState();
}

class _ReviewTileState extends ConsumerState<ReviewTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final review = ref.watch(
      reviewProvider((spotId: widget.spotId, reviewId: widget.reviewId)),
    );
    // L'avis a disparu du flux : la tuile s'efface, même dépliée.
    if (review == null) return const SizedBox.shrink();
    final theme = context.appTheme;
    final t = context.t;
    final signedIn = ref.watch(currentUserIdProvider) != null;
    final replyCount = review.replyCount;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: theme.spacing.spacingXs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ReviewBody(review: review),
          Padding(
            padding: EdgeInsets.only(
              left: theme.spacing.spacingXl + theme.spacing.spacingS,
            ),
            child: Wrap(
              children: [
                if (review.hasText && signedIn)
                  TextButton(
                    onPressed: () => setState(() => _expanded = true),
                    child: Text(t.spot.reviews.reply),
                  ),
                if (replyCount > 0 || _expanded)
                  TextButton(
                    onPressed: () => setState(() => _expanded = !_expanded),
                    child: Text(
                      _expanded
                          ? t.spot.reviews.hideReplies
                          : t.spot.reviews.showReplies(n: replyCount),
                    ),
                  ),
              ],
            ),
          ),
          if (_expanded)
            ReplyThread(
              reviewKey: (spotId: widget.spotId, reviewId: widget.reviewId),
              canReply: review.hasText && signedIn,
            ),
        ],
      ),
    );
  }
}
