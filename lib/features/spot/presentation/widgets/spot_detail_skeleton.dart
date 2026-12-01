import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_card.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_cards_carousel.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_cover_photo.dart';

class SpotDetailSkeleton extends StatelessWidget {
  const SpotDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final spacing = theme.spacing;
    final color = theme.colors.surfaceMuted;
    Widget block(double height, [double? width]) => Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(theme.radius.rXs),
      ),
    );
    return ExcludeSemantics(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: SpotCardsCarousel.cardWidth,
            maxHeight: SpotCardsCarousel.cardHeight,
          ),
          child: SpotCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: spacing.spacingS,
              children: [
                block(SpotCoverPhoto.height),
                block(spacing.spacingS, spacing.spacing4xl * 3),
                block(spacing.spacingXl, spacing.spacing4xl * 4),
                block(spacing.spacingS),
                block(spacing.spacingS),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
