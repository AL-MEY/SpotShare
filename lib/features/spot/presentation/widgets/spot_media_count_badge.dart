import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotMediaCountBadge extends StatelessWidget {
  const SpotMediaCountBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.mediaLabel,
        borderRadius: BorderRadius.circular(theme.radius.full),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacing.spacingXs,
          vertical: theme.spacing.spacing2xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: theme.spacing.spacing2xs,
          children: [
            Icon(
              Icons.open_in_full_rounded,
              size: theme.spacing.spacingS,
              color: colors.onMedia,
            ),
            Text(
              context.t.spot.overview.mediaCount(n: count),
              style: theme.textStyles.b3.copyWith(color: colors.onMedia),
            ),
          ],
        ),
      ),
    );
  }
}
