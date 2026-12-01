import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_gallery_item.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/author_avatar.dart';
import 'package:spotshare/features/spot/presentation/widgets/author_header.dart';
import 'package:spotshare/features/spot/presentation/widgets/relative_time.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_pill_button.dart';
import 'package:spotshare/i18n/strings.g.dart';

class GalleryAuthorRow extends ConsumerWidget {
  const GalleryAuthorRow({
    super.key,
    required this.spotId,
    required this.item,
    required this.fromReviews,
  });

  final String spotId;
  final SpotGalleryItem item;
  final bool fromReviews;

  void _openReview(BuildContext context) => fromReviews
      ? context.pop()
      : context.pushReplacement(AppRoutes.spotReviews(spotId));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final t = context.t;
    final author = ref.watch(spotAuthorProvider(item.authorId)).value;
    final name = authorNameOf(author);
    final review = item.review;
    final source = review == null
        ? t.spot.media.spotPhoto
        : t.spot.media.inReview(
            time: formatRelativeTime(review.createdAt, DateTime.now(), t),
          );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.spacingL),
      child: Row(
        spacing: theme.spacing.spacingS,
        children: [
          AuthorAvatar(
            avatarUrl: author?.avatarUrl,
            size: theme.spacing.spacing2xl,
            name: name,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isEmpty
                      ? t.spot.unknownAuthor
                      : t.spot.media.photoBy(name: name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textStyles.l1.copyWith(color: colors.onMedia),
                ),
                Text(
                  source,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textStyles.b3.copyWith(color: colors.onMedia),
                ),
              ],
            ),
          ),
          if (review != null)
            SpotPillButton(
              label: t.spot.media.seeReview,
              variant: SpotPillVariant.onMedia,
              small: true,
              onPressed: () => _openReview(context),
            ),
        ],
      ),
    );
  }
}
