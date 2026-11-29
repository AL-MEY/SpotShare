import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/reply_composer.dart';
import 'package:spotshare/features/spot/presentation/widgets/reply_tile.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ReplyThread extends ConsumerWidget {
  const ReplyThread({
    super.key,
    required this.reviewKey,
    required this.canReply,
  });

  final ReviewKey reviewKey;
  final bool canReply;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final limit = ref.watch(repliesLimitProvider(reviewKey));
    // Pendant un rechargement, on garde les réponses déjà affichées.
    final replies = ref.watch(repliesProvider(reviewKey)).value ?? const [];
    return Padding(
      padding: EdgeInsets.only(
        left: theme.spacing.spacingXl + theme.spacing.spacingS,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final reply in replies)
            ReplyTile(
              key: ValueKey(reply.id),
              reviewKey: reviewKey,
              reply: reply,
            ),
          if (replies.length >= limit)
            TextButton(
              onPressed: ref
                  .read(repliesLimitProvider(reviewKey).notifier)
                  .showMore,
              child: Text(context.t.spot.reviews.showMoreReplies),
            ),
          if (canReply) ReplyComposer(reviewKey: reviewKey),
        ],
      ),
    );
  }
}
