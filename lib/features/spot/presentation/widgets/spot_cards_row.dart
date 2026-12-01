import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_cards_carousel.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_overview_card.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_place_card.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_reviews_card.dart';

class SpotCardsRow extends StatelessWidget {
  const SpotCardsRow({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final gap = theme.spacing.spacingS;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: 3 * SpotCardsCarousel.cardWidth + 2 * gap,
        maxHeight: SpotCardsCarousel.cardHeight,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: theme.spacing.spacingL),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: [
            Expanded(child: SpotOverviewCard(spot: spot)),
            Expanded(child: SpotPlaceCard(spot: spot)),
            Expanded(child: SpotReviewsCard(spot: spot)),
          ],
        ),
      ),
    );
  }
}
