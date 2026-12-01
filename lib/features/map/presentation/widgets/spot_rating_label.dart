import 'package:flutter/material.dart';
import 'package:spotshare/core/format/one_decimal.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotRatingLabel extends StatelessWidget {
  const SpotRatingLabel({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final theme = context.appTheme;
    final muted = theme.textStyles.b2.copyWith(
      color: theme.colors.foregroundMuted,
    );
    if (spot.ratingCount == 0) {
      return Text(t.map.noReviews, style: muted, maxLines: 1);
    }
    return Row(
      spacing: theme.spacing.spacing2xs,
      children: [
        Icon(
          Icons.star_rounded,
          size: theme.spacing.spacingM,
          color: theme.colors.accent,
        ),
        Text(
          formatOneDecimal(t, spot.averageRating),
          style: theme.textStyles.b2.copyWith(fontWeight: FontWeight.w600),
        ),
        Flexible(
          child: Text(
            '· ${t.map.reviewCount(n: spot.ratingCount)}',
            style: muted,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
