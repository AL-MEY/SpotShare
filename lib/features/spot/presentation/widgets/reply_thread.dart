import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_message.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/reply_composer.dart';
import 'package:spotshare/features/spot/presentation/widgets/reply_tile.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ReplyThread extends ConsumerWidget {
  const ReplyThread({
    super.key,
    required this.reviewKey,
    required this.replyCount,
    required this.canReply,
  });

  final ReviewKey reviewKey;
  final int replyCount;
  final bool canReply;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final limit = ref.watch(repliesLimitProvider(reviewKey));
    final state = ref.watch(repliesProvider(reviewKey));
    // Pendant un rechargement, on garde les réponses déjà affichées.
    final replies = state.value;
    // L'avis a des réponses mais aucune n'est sur l'appareil : le fil resterait vide sans raison.
    final notLoaded =
        !ref.watch(isOnlineNowProvider) &&
        replyCount > 0 &&
        (replies?.isEmpty ?? false);
    return Padding(
      padding: EdgeInsets.only(
        left: theme.spacing.spacingXl + theme.spacing.spacingS,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (replies == null)
            _RepliesStatus(error: state.error)
          else ...[
            if (notLoaded)
              Padding(
                padding: EdgeInsets.only(bottom: theme.spacing.spacingS),
                child: Text(
                  context.t.spot.reviews.offline.repliesNotLoaded,
                  style: theme.textStyles.b2,
                ),
              ),
            for (final reply in replies)
              ReplyTile(
                key: ValueKey(reply.id),
                reviewKey: reviewKey,
                reply: reply,
              ),
            if (replies.length >= limit)
              AppButton(
                label: context.t.spot.reviews.showMoreReplies,
                variant: AppButtonVariant.text,
                size: AppButtonSize.small,
                onPressed: ref
                    .read(repliesLimitProvider(reviewKey).notifier)
                    .showMore,
              ),
          ],
          if (canReply) ReplyComposer(reviewKey: reviewKey),
        ],
      ),
    );
  }
}

// Fil sans réponses connues : en chargement, ou en erreur.
class _RepliesStatus extends StatelessWidget {
  const _RepliesStatus({required this.error});

  final Object? error;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final error = this.error;
    if (error == null) {
      return Padding(
        padding: EdgeInsets.all(theme.spacing.spacingS),
        child: SizedBox.square(
          dimension: theme.spacing.spacingL,
          child: const CircularProgressIndicator(),
        ),
      );
    }
    return Text(
      asFailure(error).message(context.t),
      style: theme.textStyles.b2,
    );
  }
}
