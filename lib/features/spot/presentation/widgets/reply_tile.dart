import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/domain/entities/review_reply.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/author_avatar.dart';
import 'package:spotshare/features/spot/presentation/widgets/author_name.dart';
import 'package:spotshare/features/spot/presentation/widgets/delete_reply_dialog.dart';
import 'package:spotshare/features/spot/presentation/widgets/relative_time.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ReplyTile extends ConsumerWidget {
  const ReplyTile({super.key, required this.reviewKey, required this.reply});

  final ReviewKey reviewKey;
  final ReviewReply reply;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = context.t;
    final authorState = ref.watch(spotAuthorProvider(reply.authorId));
    final author = authorState.value;
    final name = authorNameOf(author);
    final isMine = ref.watch(currentUserIdProvider) == reply.authorId;
    final muted = theme.textStyles.b2.copyWith(
      color: theme.colors.foregroundMuted,
    );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: theme.spacing.spacingXs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: theme.spacing.spacingS,
        children: [
          AuthorAvatar(
            avatarUrl: author?.avatarUrl,
            size: theme.spacing.spacingL,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isEmpty && !isAuthorPending(authorState)
                      ? t.spot.unknownAuthor
                      : name,
                  style: theme.textStyles.b2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  formatRelativeTime(
                    reply.createdAt,
                    DateTime.now(),
                    t,
                    TranslationProvider.of(context).locale.languageCode,
                  ),
                  style: muted,
                ),
                SizedBox(height: theme.spacing.spacing2xs),
                Text(reply.text, style: theme.textStyles.b1),
              ],
            ),
          ),
          if (isMine) _DeleteButton(reviewKey: reviewKey, reply: reply),
        ],
      ),
    );
  }
}

class _DeleteButton extends ConsumerWidget {
  const _DeleteButton({required this.reviewKey, required this.reply});

  final ReviewKey reviewKey;
  final ReviewReply reply;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    if (!await showDeleteReplyDialog(context) || !context.mounted) return;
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
    final online = ref.watch(isOnlineProvider).value ?? true;
    return IconButton(
      icon: const Icon(Icons.delete_outline),
      tooltip: context.t.spot.reviews.delete,
      onPressed: online ? () => _delete(context, ref) : null,
    );
  }
}
