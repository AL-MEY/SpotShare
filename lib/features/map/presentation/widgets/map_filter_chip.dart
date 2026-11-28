import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Pastille de filtre flottante : pleine quand elle est sélectionnée.
class MapFilterChip extends StatelessWidget {
  const MapFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  static const _height = 44.0;

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? theme.colors.action : theme.colors.background,
        shape: const StadiumBorder(),
        shadowColor: theme.colors.scrim,
        elevation: theme.spacing.spacing3xs,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: _height,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: theme.spacing.spacingM),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: theme.textStyles.l1.copyWith(
                    color: selected
                        ? theme.colors.onAction
                        : theme.colors.foreground,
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
