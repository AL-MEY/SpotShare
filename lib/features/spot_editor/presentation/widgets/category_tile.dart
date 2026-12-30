import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/spot_category_ui.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/i18n/strings.g.dart';

class CategoryTile extends StatelessWidget {
  const CategoryTile({
    required this.category,
    required this.selected,
    required this.onTap,
    super.key,
  });

  static const height = 72.0;

  final SpotCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final content = selected ? colors.onAction : colors.foreground;
    final borderRadius = BorderRadius.circular(theme.radius.rM);
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: selected ? colors.action : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: BorderSide(
            color: selected ? colors.action : colors.border,
            width: theme.stroke.strokeS,
          ),
        ),
        child: InkWell(
          borderRadius: borderRadius,
          onTap: AppHaptics.withSelection(onTap),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: theme.spacing.spacing2xs,
            children: [
              Icon(category.icon, color: content),
              Text(
                category.label(context.t),
                textAlign: TextAlign.center,
                style: theme.textStyles.b3.copyWith(
                  color: content,
                  fontWeight: selected ? FontWeight.w600 : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
