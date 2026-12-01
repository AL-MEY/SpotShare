import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:spotshare/core/router/spot_media_transition.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/spot_category_ui.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

class SpotCardThumbnail extends StatelessWidget {
  const SpotCardThumbnail({super.key, required this.spot});

  static const size = 96.0;

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final coverUrl = spot.coverImageUrl;
    final placeholder = ColoredBox(
      color: theme.colors.surfaceMuted,
      child: Icon(spot.category.icon, color: theme.colors.foreground),
    );
    return Hero(
      tag: spotMediaHeroTag(spot.id, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(theme.radius.rS),
        child: SizedBox.square(
          dimension: size,
          child: coverUrl == null
              ? placeholder
              : CachedNetworkImage(
                  imageUrl: coverUrl,
                  fit: BoxFit.cover,
                  memCacheWidth:
                      (spotListThumbnailSize *
                              MediaQuery.devicePixelRatioOf(context))
                          .round(),
                  placeholder: (_, _) => placeholder,
                  errorWidget: (_, _, _) => placeholder,
                ),
        ),
      ),
    );
  }
}
