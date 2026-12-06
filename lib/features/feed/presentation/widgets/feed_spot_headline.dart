import 'package:flutter/material.dart';
import 'package:spotshare/core/format/one_decimal.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/spot_category_ui.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_distance_label.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Haut des infos d'une carte : catégorie, distance, titre et note.
class FeedSpotHeadline extends StatelessWidget {
  const FeedSpotHeadline({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final theme = context.appTheme;
    final colors = theme.colors;
    final styles = theme.textStyles;
    final onMedia = colors.onMedia;
    final rating = spot.ratingCount == 0
        ? t.spot.noRating
        : '${formatOneDecimal(t, spot.averageRating)}'
              '${t.spot.separator}${t.spot.ratingCount(n: spot.ratingCount)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: theme.spacing.spacingXs,
      children: [
        // Wrap : sur un écran étroit, la distance passe à la ligne au lieu de déborder.
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: theme.spacing.spacing2xs,
          children: [
            Icon(
              spot.category.icon,
              size: theme.spacing.spacingL,
              color: onMedia,
            ),
            Text(
              spot.category.label(t),
              style: styles.l1.copyWith(color: onMedia),
            ),
            FeedDistanceLabel(spot: spot),
          ],
        ),
        Text(
          spot.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: styles.h2.copyWith(color: onMedia),
        ),
        Row(
          spacing: theme.spacing.spacing2xs,
          children: [
            Icon(
              Icons.star_rounded,
              size: theme.spacing.spacingL,
              color: colors.accent,
            ),
            Text(rating, style: styles.b2.copyWith(color: onMedia)),
          ],
        ),
      ],
    );
  }
}
