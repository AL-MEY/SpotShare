import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/presentation/widgets/spot_card_details.dart';
import 'package:spotshare/features/map/presentation/widgets/spot_card_thumbnail.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Un spot de la liste d'un même endroit : vignette, catégorie, titre, note, et le
// nombre de favoris (l'ordre « Plus aimés » se comprend d'un coup d'œil).
// Le toucher ferme la liste en renvoyant ce spot.
class PlaceSpotTile extends StatelessWidget {
  const PlaceSpotTile({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final radius = BorderRadius.circular(theme.radius.rM);
    return Material(
      color: colors.surfaceMuted,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: AppHaptics.withTap(() => Navigator.of(context).pop(spot)),
        child: Padding(
          padding: EdgeInsets.all(theme.spacing.spacingXs),
          child: Row(
            spacing: theme.spacing.spacingS,
            children: [
              SpotCardThumbnail(spot: spot),
              Expanded(child: SpotCardDetails(spot: spot)),
              Semantics(
                label: context.t.map.place.favorites(n: spot.favoriteCount),
                child: ExcludeSemantics(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Contour gris : c'est un compteur. Le cœur rouge plein
                      // reste réservé à « mon favori » (fiche, feed).
                      Icon(
                        Icons.favorite_border_rounded,
                        color: colors.foregroundMuted,
                      ),
                      Text(
                        '${spot.favoriteCount}',
                        style: theme.textStyles.b3.copyWith(
                          color: colors.foregroundMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: theme.spacing.spacing2xs),
            ],
          ),
        ),
      ),
    );
  }
}
