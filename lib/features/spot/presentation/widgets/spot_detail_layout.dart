import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:spotshare/core/layout/breakpoints.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_back_button.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_detail_content.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_gallery.dart';

class SpotDetailLayout extends StatelessWidget {
  const SpotDetailLayout({super.key, required this.spot, this.actions});

  static const _maxGalleryHeight = 320.0;
  static const _galleryHeightFraction = 0.45;

  final Spot spot;
  // Actions affichées en face du bouton retour, s'il y en a.
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = WindowSize.fromWidth(constraints.maxWidth);
        if (size == WindowSize.expanded) {
          return _SideBySide(spot: spot, actions: actions);
        }
        // Hauteur relative à l'écran pour ne pas écraser le contenu en paysage.
        final height = math.min(
          _maxGalleryHeight,
          MediaQuery.sizeOf(context).height * _galleryHeightFraction,
        );
        return _Stacked(spot: spot, galleryHeight: height, actions: actions);
      },
    );
  }
}

class _Stacked extends StatelessWidget {
  const _Stacked({
    required this.spot,
    required this.galleryHeight,
    this.actions,
  });

  final Spot spot;
  final double galleryHeight;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return SafeArea(
      top: false,
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: galleryHeight,
            backgroundColor: theme.colors.inverse,
            // Posée sur la photo : icônes claires quel que soit le thème.
            systemOverlayStyle: SystemUiOverlayStyle.light,
            leading: Padding(
              padding: EdgeInsets.all(theme.spacing.spacingXs),
              child: const SpotBackButton(onMedia: true),
            ),
            actions: [
              if (actions case final actions?)
                Padding(
                  padding: EdgeInsets.all(theme.spacing.spacingXs),
                  child: actions,
                ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: SpotGallery(spot: spot, height: galleryHeight),
            ),
          ),
          SpotDetailContent(spot: spot),
        ],
      ),
    );
  }
}

class _SideBySide extends StatelessWidget {
  const _SideBySide({required this.spot, this.actions});

  final Spot spot;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Row(
      children: [
        Expanded(
          child: ColoredBox(
            color: theme.colors.inverse,
            child: Stack(
              children: [
                LayoutBuilder(
                  builder: (context, constraints) =>
                      SpotGallery(spot: spot, height: constraints.maxHeight),
                ),
                SafeArea(
                  child: Padding(
                    padding: EdgeInsets.all(theme.spacing.spacingXs),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [const SpotBackButton(onMedia: true), ?actions],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: SafeArea(
            left: false,
            child: CustomScrollView(slivers: [SpotDetailContent(spot: spot)]),
          ),
        ),
      ],
    );
  }
}
