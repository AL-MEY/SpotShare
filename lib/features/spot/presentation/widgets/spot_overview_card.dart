import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_card.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_cover_photo.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_overview_meta.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_rating_line.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_tags.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Résumé du spot : la description est coupée à 3 lignes. Un tap sur le texte ouvre
// le post en plein écran (comme dans le feed), où tout se lit ; la photo ouvre la galerie.
class SpotOverviewCard extends StatelessWidget {
  const SpotOverviewCard({super.key, required this.spot});

  static const _descriptionLines = 3;

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final spacing = theme.spacing;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.spacingS,
        children: [
          SpotCoverPhoto(spot: spot),
          Expanded(
            child: Semantics(
              button: true,
              hint: context.t.spot.openPost,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: AppHaptics.withTap(
                  () => context.push(
                    AppRoutes.spotPost(spot.id, fromDetail: true),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: spacing.spacingXs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: spacing.spacingXs,
                    children: [
                      SpotOverviewMeta(spot: spot),
                      Text(spot.title, style: theme.textStyles.h2),
                      SpotRatingLine(spotId: spot.id, authorId: spot.authorId),
                      if (spot.description.trim().isNotEmpty)
                        Text(
                          spot.description,
                          style: theme.textStyles.b1,
                          maxLines: _descriptionLines,
                          overflow: TextOverflow.ellipsis,
                        ),
                      if (spot.tags.isNotEmpty) SpotTags(tags: spot.tags),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
