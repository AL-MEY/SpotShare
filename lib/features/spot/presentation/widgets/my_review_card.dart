import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_message.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/error_bottom_sheet.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_review.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/confirm_delete_dialog.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_body.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_editor.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_replies.dart';
import 'package:spotshare/i18n/strings.g.dart';

class MyReviewCard extends ConsumerStatefulWidget {
  const MyReviewCard({super.key, required this.spot});

  final Spot spot;

  @override
  ConsumerState<MyReviewCard> createState() => _MyReviewCardState();
}

class _MyReviewCardState extends ConsumerState<MyReviewCard> {
  bool _editing = false;

  Future<void> _delete(String userId) async {
    final t = context.t.spot.reviews;
    final confirmed = await showConfirmDeleteDialog(
      context,
      title: t.deleteTitle,
      message: t.deleteMessage,
    );
    if (!confirmed || !mounted) return;
    unawaited(
      ref
          .read(deleteReviewControllerProvider.notifier)
          .submit(
            () => ref.read(deleteReviewProvider)(
              spotId: widget.spot.id,
              userId: userId,
            ),
          ),
    );
  }

  void _showError(AsyncValue<void>? _, AsyncValue<void> next) {
    final error = next.error;
    if (error is Failure) showErrorBottomSheet(context, error);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t.spot;
    final theme = context.appTheme;
    final userId = ref.watch(currentUserIdProvider);
    // Écouté ici : l'éditeur peut disparaître avant la fin de l'écriture.
    ref.listen(saveReviewControllerProvider, _showError);
    ref.listen(deleteReviewControllerProvider, _showError);
    if (userId == null) return const SizedBox.shrink();
    if (widget.spot.authorId == userId) {
      return Text(t.reviews.ownSpot, style: theme.textStyles.b1);
    }
    final myReview = ref.watch(myReviewProvider(widget.spot.id));
    // Sans état connu, un éditeur « nouveau » écraserait peut-être un avis existant.
    if (!myReview.hasValue) {
      final error = myReview.error;
      if (error == null) return const SizedBox.shrink();
      return Text(
        asFailure(error).message(context.t),
        style: theme.textStyles.b2,
      );
    }
    final review = myReview.value;
    final online = ref.watch(isOnlineNowProvider);
    if (review == null) return ReviewEditor(spotId: widget.spot.id);
    if (_editing) {
      return ReviewEditor(
        spotId: widget.spot.id,
        initial: review,
        onDone: () => setState(() => _editing = false),
      );
    }
    return _ReviewView(
      reviewKey: (spotId: widget.spot.id, reviewId: userId),
      review: review,
      online: online,
      onEdit: online ? () => setState(() => _editing = true) : null,
      onDelete: online ? () => _delete(userId) : null,
    );
  }
}

class _ReviewView extends StatelessWidget {
  const _ReviewView({
    required this.reviewKey,
    required this.review,
    required this.online,
    this.onEdit,
    this.onDelete,
  });

  final ReviewKey reviewKey;
  final SpotReview review;
  final bool online;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final t = context.t.spot;
    final theme = context.appTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: theme.spacing.spacingS,
      children: [
        Text(t.reviews.yourReview, style: theme.textStyles.b1),
        ReviewBody(review: review),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(onPressed: onEdit, child: Text(t.reviews.edit)),
            TextButton(onPressed: onDelete, child: Text(t.reviews.delete)),
          ],
        ),
        if (!online) Text(t.reviews.offlineAction, style: theme.textStyles.b2),
        ReviewReplies(reviewKey: reviewKey, review: review),
      ],
    );
  }
}
