import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_overview_card.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_place_card.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_reviews_card.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_section_tabs.dart';

class SpotCardsCarousel extends StatefulWidget {
  const SpotCardsCarousel({super.key, required this.spot});

  static const cardWidth = 318.0;
  static const cardHeight = 372.0;

  final Spot spot;

  @override
  State<SpotCardsCarousel> createState() => _SpotCardsCarouselState();
}

class _SpotCardsCarouselState extends State<SpotCardsCarousel> {
  PageController? _controller;
  double _fraction = 0;
  int _current = 0;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  PageController _controllerFor(double width, double gap) {
    final cardWidth = math.min(SpotCardsCarousel.cardWidth, width - 4 * gap);
    final fraction = (cardWidth + gap) / width;
    final controller = _controller;
    if (controller != null && fraction == _fraction) return controller;
    _fraction = fraction;
    if (controller != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => controller.dispose());
    }
    return _controller = PageController(
      viewportFraction: fraction,
      initialPage: _current,
    );
  }

  void _select(int index) => _controller?.animateToPage(
    index,
    duration: kThemeAnimationDuration,
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final gap = theme.spacing.spacingS;
    final spot = widget.spot;
    final cards = [
      SpotOverviewCard(spot: spot),
      SpotPlaceCard(spot: spot),
      SpotReviewsCard(spot: spot),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: theme.spacing.spacingM,
      children: [
        Flexible(
          child: SizedBox(
            height: SpotCardsCarousel.cardHeight,
            child: LayoutBuilder(
              builder: (context, constraints) => PageView(
                controller: _controllerFor(constraints.maxWidth, gap),
                clipBehavior: Clip.none,
                onPageChanged: (i) {
                  AppHaptics.selection();
                  setState(() => _current = i);
                },
                children: [
                  for (final card in cards)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: gap / 2),
                      child: card,
                    ),
                ],
              ),
            ),
          ),
        ),
        SpotSectionTabs(current: _current, onSelected: _select),
      ],
    );
  }
}
