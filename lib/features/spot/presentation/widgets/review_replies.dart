import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/domain/entities/spot_review.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/reply_thread.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Boutons Répondre / Voir les réponses d'un avis et son fil, déplié localement.
class ReviewReplies extends ConsumerStatefulWidget {
  const ReviewReplies({
    super.key,
    required this.reviewKey,
    required this.review,
  });

  final ReviewKey reviewKey;
  final SpotReview review;

  @override
  ConsumerState<ReviewReplies> createState() => _ReviewRepliesState();
}

class _ReviewRepliesState extends ConsumerState<ReviewReplies> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final t = context.t.spot.reviews;
    final signedIn = ref.watch(currentUserIdProvider) != null;
    final canReply = widget.review.hasText && signedIn;
    final replyCount = widget.review.replyCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(
            left: theme.spacing.spacingXl + theme.spacing.spacingS,
          ),
          child: Wrap(
            children: [
              if (canReply)
                AppButton(
                  label: t.reply,
                  variant: AppButtonVariant.text,
                  size: AppButtonSize.small,
                  onPressed: () => setState(() => _expanded = true),
                ),
              if (replyCount > 0 || _expanded)
                AppButton(
                  label: _expanded
                      ? t.hideReplies
                      : t.showReplies(n: replyCount),
                  variant: AppButtonVariant.text,
                  size: AppButtonSize.small,
                  onPressed: () => setState(() => _expanded = !_expanded),
                ),
            ],
          ),
        ),
        if (_expanded)
          ReplyThread(
            reviewKey: widget.reviewKey,
            replyCount: replyCount,
            canReply: canReply,
          ),
      ],
    );
  }
}
