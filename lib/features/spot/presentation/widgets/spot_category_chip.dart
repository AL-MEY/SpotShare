import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/spot_category_ui.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotCategoryChip extends StatelessWidget {
  const SpotCategoryChip({super.key, required this.category});

  final SpotCategory category;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.surfaceMuted,
        borderRadius: BorderRadius.circular(theme.radius.full),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacing.spacingS,
          vertical: theme.spacing.spacing2xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              category.icon,
              size: theme.spacing.spacingM,
              color: theme.colors.foreground,
            ),
            SizedBox(width: theme.spacing.spacing2xs),
            Text(
              category.label(context.t),
              style: theme.textStyles.l1.copyWith(
                color: theme.colors.foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
