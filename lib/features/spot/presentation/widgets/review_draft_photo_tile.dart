import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/review_photo_draft.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_photo_strip.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ReviewDraftPhotoTile extends StatelessWidget {
  const ReviewDraftPhotoTile({
    super.key,
    required this.photo,
    required this.onRemove,
  });

  final ReviewPhotoDraft photo;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    const size = ReviewPhotoStrip.size;
    final decodeWidth = (size * MediaQuery.devicePixelRatioOf(context)).round();
    final fallback = ColoredBox(color: colors.surfaceMuted);
    return SizedBox.square(
      dimension: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(theme.radius.rS),
            child: switch (photo) {
              NewReviewPhoto(:final path) => Image.file(
                File(path),
                fit: BoxFit.cover,
                cacheWidth: decodeWidth,
                errorBuilder: (_, _, _) => fallback,
              ),
              PublishedReviewPhoto(:final url) => CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                memCacheWidth: decodeWidth,
                placeholder: (_, _) => fallback,
                errorWidget: (_, _, _) => fallback,
              ),
            },
          ),
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              tooltip: context.t.spot.composer.removePhoto,
              onPressed: AppHaptics.withTap(onRemove),
              iconSize: theme.spacing.spacingM,
              style: IconButton.styleFrom(
                backgroundColor: colors.mediaButton,
                foregroundColor: colors.onMedia,
                minimumSize: Size.square(theme.spacing.spacingXl),
                padding: EdgeInsets.zero,
              ),
              icon: const Icon(Icons.close_rounded),
            ),
          ),
        ],
      ),
    );
  }
}
