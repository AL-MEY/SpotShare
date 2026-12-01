import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/spot_category_ui.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_media_thumbnail.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ReviewSpotRecap extends StatelessWidget {
  const ReviewSpotRecap({super.key, required this.spot});

  static const _thumbnailSize = 48.0;

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final t = context.t;
    final cover = spot.media.firstOrNull;
    return Container(
      padding: EdgeInsets.all(theme.spacing.spacingXs),
      decoration: BoxDecoration(
        color: colors.border,
        borderRadius: BorderRadius.circular(theme.radius.rM),
      ),
      child: Row(
        spacing: theme.spacing.spacingS,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(theme.radius.rS),
            child: SizedBox.square(
              dimension: _thumbnailSize,
              child: cover == null
                  ? ColoredBox(color: colors.surfaceMuted)
                  : SpotMediaThumbnail(media: cover, width: _thumbnailSize),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  spot.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textStyles.l1,
                ),
                Text(
                  [spot.category.label(t), spot.address].join(t.spot.separator),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textStyles.b3.copyWith(
                    color: colors.foregroundMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
