import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_back_button.dart';

class SpotDetailTopBar extends StatelessWidget {
  const SpotDetailTopBar({super.key, this.actions});

  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final actions = this.actions;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.spacingM,
        vertical: theme.spacing.spacingXs,
      ),
      child: Row(
        children: [
          const SpotBackButton(),
          const Spacer(),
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
