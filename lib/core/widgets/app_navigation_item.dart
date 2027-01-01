import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_navigation_destination.dart';

// Icône seule, libellé en tooltip ; sélectionnée, elle est posée sur un rond clair.
class AppNavigationItem extends StatelessWidget {
  const AppNavigationItem({
    required this.destination,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final AppNavigationDestination destination;
  final bool selected;
  final VoidCallback onTap;

  static const _size = 44.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final color = selected ? colors.onNavBarSelected : colors.onNavBar;
    final border = CircleBorder(
      side: destination.isPrimary
          ? BorderSide(color: colors.onNavBar, width: theme.stroke.strokeM)
          : BorderSide.none,
    );
    final button = Material(
      color: selected ? colors.navBarSelected : Colors.transparent,
      shape: border,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          AppHaptics.selection();
          onTap();
        },
        child: SizedBox.square(
          dimension: _size,
          child: Icon(
            destination.icon,
            color: color,
            size: theme.spacing.spacingL,
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      excludeSemantics: true,
      child: Tooltip(
        message: destination.label,
        excludeFromSemantics: true,
        child: button,
      ),
    );
  }
}
