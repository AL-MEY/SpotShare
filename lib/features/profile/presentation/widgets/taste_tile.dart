import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';

class TasteTile extends StatelessWidget {
  const TasteTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final foreground = selected ? colors.onAction : colors.foreground;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(theme.radius.rM),
      side: BorderSide(
        color: selected ? colors.action : colors.border,
        width: theme.stroke.strokeS,
      ),
    );
    return Semantics(
      button: true,
      toggled: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? colors.action : colors.surface,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: AppHaptics.withSelection(onTap),
          child: Padding(
            padding: EdgeInsets.all(theme.spacing.spacingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(icon, color: foreground),
                    if (selected)
                      CircleAvatar(
                        radius:
                            theme.spacing.spacingS - theme.spacing.spacing3xs,
                        backgroundColor: colors.onAction,
                        child: Icon(
                          Icons.check,
                          size:
                              theme.spacing.spacingS + theme.spacing.spacing2xs,
                          color: colors.action,
                        ),
                      ),
                  ],
                ),
                Text(
                  label,
                  style: theme.textStyles.b1.copyWith(
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: foreground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
