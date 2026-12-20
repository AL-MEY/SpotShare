import 'package:flutter/material.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/share_link_button.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_back_button.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotDetailTopBar extends StatelessWidget {
  const SpotDetailTopBar({super.key, this.spot, this.actions});

  final Spot? spot;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final spot = this.spot;
    final actions = this.actions;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.spacingM,
        vertical: theme.spacing.spacingXs,
      ),
      child: Row(
        spacing: theme.spacing.spacingXs,
        children: [
          const SpotBackButton(),
          const Spacer(),
          if (spot != null)
            ShareLinkButton(
              path: AppRoutes.spotDetail(spot.id),
              message: (url) =>
                  context.t.share.spot(title: spot.title, url: url),
            ),
          if (actions != null)
            DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colors.surface,
                shape: BoxShape.circle,
              ),
              child: actions,
            ),
        ],
      ),
    );
  }
}
