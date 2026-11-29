import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/router/spot_media_transition.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/presentation/distance_label.dart';
import 'package:spotshare/features/map/presentation/spot_category_icon.dart';
import 'package:spotshare/features/map/presentation/widgets/spot_rating_label.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Ligne d'un spot proche ; ouvre la fiche avec la transition Hero de la vignette.
class NearbySpotTile extends StatelessWidget {
  const NearbySpotTile({
    super.key,
    required this.spot,
    required this.distanceInMeters,
    required this.selected,
  });

  final Spot spot;
  final double? distanceInMeters;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final theme = context.appTheme;
    final coverUrl = spot.coverImageUrl;
    final distance = distanceInMeters;
    final category = spot.category.label(t);
    final placeholder = ColoredBox(
      color: theme.colors.surfaceMuted,
      child: Icon(spot.category.icon, color: theme.colors.foreground),
    );
    return Material(
      color: theme.colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(theme.radius.rM),
        side: selected
            ? BorderSide(
                color: theme.colors.action,
                width: theme.stroke.strokeM,
              )
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.spotDetail(spot.id), extra: spot),
        child: Padding(
          padding: EdgeInsets.all(theme.spacing.spacingXs),
          child: Row(
            children: [
              Hero(
                tag: spotMediaHeroTag(spot.id, 0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(theme.radius.rS),
                  child: SizedBox.square(
                    dimension: spotListThumbnailSize,
                    child: coverUrl == null
                        ? placeholder
                        : CachedNetworkImage(
                            imageUrl: coverUrl,
                            fit: BoxFit.cover,
                            // Même largeur que previewWidth de la galerie : même clé de cache.
                            memCacheWidth:
                                (spotListThumbnailSize *
                                        MediaQuery.devicePixelRatioOf(context))
                                    .round(),
                            placeholder: (_, _) => placeholder,
                            errorWidget: (_, _, _) => placeholder,
                          ),
                  ),
                ),
              ),
              SizedBox(width: theme.spacing.spacingS),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      spot.title,
                      style: theme.textStyles.h3,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      distance == null
                          ? category
                          : '$category · ${distanceLabel(t, distance)}',
                      style: theme.textStyles.b2.copyWith(
                        color: theme.colors.foregroundMuted,
                      ),
                    ),
                  ],
                ),
              ),
              SpotRatingLabel(spot: spot),
              Icon(Icons.chevron_right, color: theme.colors.foregroundMuted),
            ],
          ),
        ),
      ),
    );
  }
}
