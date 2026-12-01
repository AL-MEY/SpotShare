import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/rating.dart';
import 'package:spotshare/features/spot/domain/entities/rating_distribution.dart';
import 'package:spotshare/i18n/strings.g.dart';

class RatingBars extends StatelessWidget {
  const RatingBars({super.key, required this.distribution});

  final RatingDistribution distribution;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final style = theme.textStyles.b3.copyWith(color: colors.foregroundMuted);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: theme.spacing.spacing2xs,
      children: [
        for (var stars = Rating.max; stars >= Rating.min; stars--)
          Semantics(
            label: context.t.spot.reviews.distribution(
              stars: stars,
              n: distribution.countOf(stars),
            ),
            excludeSemantics: true,
            child: Row(
              spacing: theme.spacing.spacingXs,
              children: [
                SizedBox(
                  width: theme.spacing.spacingXs,
                  child: Text('$stars', style: style),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(theme.radius.full),
                    child: LinearProgressIndicator(
                      value: distribution.shareOf(stars),
                      minHeight:
                          theme.spacing.spacing2xs + theme.spacing.spacing3xs,
                      color: colors.accent,
                      backgroundColor: colors.border,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
