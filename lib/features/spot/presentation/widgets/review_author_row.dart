import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/author_avatar.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/author_header.dart';
import 'package:spotshare/features/spot/presentation/widgets/author_profile_link.dart';
import 'package:spotshare/features/spot/presentation/widgets/relative_time.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ReviewAuthorRow extends ConsumerWidget {
  const ReviewAuthorRow({
    super.key,
    required this.authorId,
    required this.date,
    required this.avatarSize,
    this.edited = false,
    this.isMine = false,
    this.dateLeading,
    this.trailing,
  });

  final String authorId;
  final DateTime date;
  final double avatarSize;
  final bool edited;
  final bool isMine;
  final Widget? dateLeading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = context.t;
    final authorState = ref.watch(spotAuthorProvider(authorId));
    final author = authorState.value;
    final name = authorNameOf(author);
    final displayed = switch (name) {
      _ when isMine => t.spot.reviews.you,
      _ when name.isEmpty && !isAuthorPending(authorState) =>
        t.spot.unknownAuthor,
      _ => name,
    };
    final relative = formatRelativeTime(date, DateTime.now(), t);
    return Row(
      spacing: theme.spacing.spacingXs,
      children: [
        Expanded(
          child: AuthorProfileLink(
            authorId: authorId,
            child: Row(
              spacing: theme.spacing.spacingXs,
              children: [
                AuthorAvatar(
                  avatarUrl: isMine ? null : author?.avatarUrl,
                  size: avatarSize,
                  name: displayed,
                  highlighted: isMine,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayed,
                        style: theme.textStyles.l1,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Row(
                        spacing: theme.spacing.spacing2xs,
                        children: [
                          ?dateLeading,
                          Flexible(
                            child: Text(
                              edited
                                  ? '$relative ${t.spot.reviews.edited}'
                                  : relative,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textStyles.b3.copyWith(
                                color: theme.colors.foregroundMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}
