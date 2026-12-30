import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_gallery_item.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ReviewPhotoStrip extends ConsumerWidget {
  const ReviewPhotoStrip({
    super.key,
    required this.spotId,
    required this.authorId,
    required this.photos,
  });

  static const size = 72.0;

  final String spotId;
  final String authorId;
  final List<String> photos;

  void _open(BuildContext context, WidgetRef ref, String url) {
    final gallery = ref.read(spotGalleryProvider(spotId)).value ?? const [];
    final index = galleryIndexOf(gallery, authorId: authorId, url: url);
    context.push(AppRoutes.spotMedia(spotId, index, fromReviews: true));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(spotGalleryProvider(spotId).select((g) => g.hasValue));
    final theme = context.appTheme;
    final colors = theme.colors;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final placeholder = ColoredBox(color: colors.surfaceMuted);
    return Wrap(
      spacing: theme.spacing.spacingXs,
      runSpacing: theme.spacing.spacingXs,
      children: [
        for (final (i, url) in photos.indexed)
          Semantics(
            button: true,
            label: context.t.spot.reviews.openPhoto(n: i + 1),
            child: GestureDetector(
              onTap: AppHaptics.withTap(() => _open(context, ref, url)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(theme.radius.rS),
                child: SizedBox.square(
                  dimension: size,
                  child: CachedNetworkImage(
                    imageUrl: url,
                    fit: BoxFit.cover,
                    memCacheWidth: (size * dpr).round(),
                    placeholder: (_, _) => placeholder,
                    errorWidget: (_, _, _) => placeholder,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
