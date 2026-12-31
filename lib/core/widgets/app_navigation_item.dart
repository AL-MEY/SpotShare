import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_navigation_destination.dart';

// Sélectionné : pilule claire avec le libellé. Sinon : icône seule, libellé en tooltip.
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
    final spacing = theme.spacing;
    final color = selected ? colors.onNavBarSelected : colors.onNavBar;
    final border = destination.isPrimary
        ? CircleBorder(
            side: BorderSide(
              color: colors.onNavBar,
              width: theme.stroke.strokeM,
            ),
          )
        : const StadiumBorder();
    final button = Material(
      color: selected ? colors.navBarSelected : Colors.transparent,
      shape: border,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          AppHaptics.selection();
          onTap();
        },
        child: SizedBox(
          height: _size,
          // Sur un petit écran, l'icône seule accepte d'être plus étroite.
          width: selected ? null : _size,
          child: Padding(
            padding: selected
                ? EdgeInsetsDirectional.only(
                    start: spacing.spacingS,
                    end: spacing.spacingM,
                  )
                : EdgeInsets.zero,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: spacing.spacingXs,
              children: [
                Icon(destination.icon, color: color, size: spacing.spacingL),
                if (selected)
                  Flexible(
                    child: Text(
                      destination.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textStyles.l1.copyWith(color: color),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      excludeSemantics: true,
      child: selected
          ? button
          : Tooltip(
              message: destination.label,
              excludeFromSemantics: true,
              child: button,
            ),
    );
  }
}
