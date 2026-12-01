import 'package:flutter/material.dart';
import 'package:spotshare/core/layout/breakpoints.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_cards_carousel.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_cards_row.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_detail_bottom_bar.dart';

class SpotDetailView extends StatelessWidget {
  const SpotDetailView({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final expanded =
            WindowSize.fromWidth(constraints.maxWidth) == WindowSize.expanded;
        return Column(
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: theme.spacing.spacingM,
          children: [
            Flexible(
              child: expanded
                  ? SpotCardsRow(spot: spot)
                  : SpotCardsCarousel(spot: spot),
            ),
            SpotDetailBottomBar(spot: spot),
          ],
        );
      },
    );
  }
}
