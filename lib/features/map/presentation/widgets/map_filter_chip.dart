import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:spotshare/core/theme/app_theme.dart';

class MapFilterChip extends StatelessWidget {
  const MapFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  static const height = 44.0;

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final shape = StadiumBorder(
      side: BorderSide(
        color: selected ? colors.action : colors.border,
        width: theme.stroke.strokeS,
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      child: DecoratedBox(
        decoration: ShapeDecoration(shape: shape, shadows: theme.shadows.float),
        child: Material(
          color: selected ? colors.action : colors.surface,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            child: SizedBox(
              height: height,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: theme.spacing.spacingM,
                ),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    label,
                    style: theme.textStyles.l1.copyWith(
                      color: selected ? colors.onAction : colors.foreground,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
