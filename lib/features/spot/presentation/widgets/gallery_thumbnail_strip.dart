import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_gallery_item.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_media_thumbnail.dart';
import 'package:spotshare/i18n/strings.g.dart';

class GalleryThumbnailStrip extends StatelessWidget {
  const GalleryThumbnailStrip({
    super.key,
    required this.items,
    required this.current,
    required this.onSelected,
  });

  static const size = 52.0;
  static const _dimmedOpacity = 0.6;

  final List<SpotGalleryItem> items;
  final int current;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final t = context.t.spot.media;
    return SizedBox(
      height: size,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: theme.spacing.spacingL),
        itemCount: items.length,
        separatorBuilder: (_, _) => SizedBox(width: theme.spacing.spacingXs),
        itemBuilder: (context, i) => Semantics(
          button: true,
          selected: i == current,
          label: t.thumbnail(n: i + 1),
          child: GestureDetector(
            onTap: () => onSelected(i),
            child: Opacity(
              opacity: i == current ? 1 : _dimmedOpacity,
              child: Container(
                width: size,
                clipBehavior: Clip.antiAlias,
                foregroundDecoration: i == current
                    ? BoxDecoration(
                        border: Border.all(
                          color: theme.colors.onMedia,
                          width: theme.stroke.strokeM,
                        ),
                        borderRadius: BorderRadius.circular(theme.radius.rS),
                      )
                    : null,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(theme.radius.rS),
                ),
                child: ExcludeSemantics(
                  child: SpotMediaThumbnail(media: items[i].media, width: size),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
