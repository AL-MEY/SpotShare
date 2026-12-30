import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/spot_category_ui.dart';
import 'package:spotshare/features/profile/presentation/widgets/profile_spot_grid.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

// Vignette d'un spot : sa première photo (ou l'aperçu de sa vidéo), son titre en bas.
class ProfileSpotTile extends StatelessWidget {
  const ProfileSpotTile({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final url = spot.coverImageUrl;
    final placeholder = ColoredBox(
      color: colors.surfaceMuted,
      child: Icon(spot.category.icon, color: colors.foregroundMuted),
    );
    // Une colonne de grille : pas besoin de décoder l'image en pleine taille.
    final decodeWidth =
        (MediaQuery.sizeOf(context).width /
                ProfileSpotGrid.columns *
                MediaQuery.devicePixelRatioOf(context))
            .round();
    return Semantics(
      button: true,
      label: spot.title,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(theme.radius.rS),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (url == null)
              placeholder
            else
              CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                memCacheWidth: decodeWidth,
                placeholder: (_, _) => placeholder,
                errorWidget: (_, _, _) => placeholder,
              ),
            // Toute la largeur de la vignette : le dégradé garde le titre lisible sur la photo.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [colors.scrim.withValues(alpha: 0), colors.scrim],
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.all(theme.spacing.spacingXs),
                  child: Text(
                    spot.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textStyles.b3.copyWith(color: colors.onMedia),
                  ),
                ),
              ),
            ),
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                // go et non push : la fiche est transparente, faite pour se poser
                // sur la carte. Sur le profil, les deux pages se chevaucheraient.
                onTap: AppHaptics.withTap(
                  () => context.go(AppRoutes.spotDetail(spot.id), extra: spot),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
