import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/rating_stars.dart';
import 'package:spotshare/features/spot/domain/entities/spot_review.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/author_avatar.dart';
import 'package:spotshare/features/spot/presentation/widgets/author_name.dart';
import 'package:spotshare/features/spot/presentation/widgets/relative_time.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ReviewBody extends ConsumerWidget {
  const ReviewBody({super.key, required this.review});

  final SpotReview review;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = context.t;
    final authorState = ref.watch(spotAuthorProvider(review.authorId));
    final author = authorState.value;
    final name = authorNameOf(author);
    final muted = theme.textStyles.b2.copyWith(
      color: theme.colors.foregroundMuted,
    );
    final date = formatRelativeTime(
      review.createdAt,
      DateTime.now(),
      t,
      TranslationProvider.of(context).locale.languageCode,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: theme.spacing.spacingS,
      children: [
        AuthorAvatar(
          avatarUrl: author?.avatarUrl,
          size: theme.spacing.spacingXl,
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
              RatingStars(
                value: review.rating.value.toDouble(),
                size: theme.spacing.spacingM,
              ),
              Text(
                review.isEdited ? '$date ${t.spot.reviews.edited}' : date,
                style: muted,
              ),
              if (review.hasText) ...[
                SizedBox(height: theme.spacing.spacing2xs),
                Text(review.text, style: theme.textStyles.b1),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
