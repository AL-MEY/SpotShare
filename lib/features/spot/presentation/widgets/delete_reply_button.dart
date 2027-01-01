import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/widgets/confirm_dialog.dart';
import 'package:spotshare/features/spot/domain/entities/review_reply.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

class DeleteReplyButton extends ConsumerWidget {
  const DeleteReplyButton({
    super.key,
    required this.reviewKey,
    required this.reply,
  });

  final ReviewKey reviewKey;
  final ReviewReply reply;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final t = context.t.spot.reviews;
    final confirmed = await showConfirmDialog(
      context,
      title: t.deleteReplyTitle,
      message: t.deleteReplyMessage,
      cancelLabel: t.cancel,
      confirmLabel: t.delete,
    );
    if (!confirmed || !context.mounted) return;
    unawaited(
      ref
          .read(deleteReplyControllerProvider.notifier)
          .submit(
            () => ref.read(deleteReplyProvider)(
              spotId: reviewKey.spotId,
              reviewId: reviewKey.reviewId,
              replyId: reply.id,
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      icon: const Icon(Icons.delete_outline),
      tooltip: context.t.spot.reviews.delete,
      onPressed: AppHaptics.withTap(() => _delete(context, ref)),
    );
  }
}
