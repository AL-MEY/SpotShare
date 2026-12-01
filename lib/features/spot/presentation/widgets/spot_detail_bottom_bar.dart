import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/widgets/favorite_button.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_go_button.dart';

class SpotDetailBottomBar extends StatelessWidget {
  const SpotDetailBottomBar({super.key, required this.spot});

  static const maxWidth = 560.0;

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: maxWidth),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: theme.spacing.spacingL),
        child: Row(
          spacing: theme.spacing.spacingS,
          children: [
            FavoriteButton(spotId: spot.id),
            Expanded(child: SpotGoButton(spot: spot)),
          ],
        ),
      ),
    );
  }
}
