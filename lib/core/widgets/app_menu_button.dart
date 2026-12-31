import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_icon_button.dart';
import 'package:spotshare/core/widgets/app_menu_option.dart';
import 'package:spotshare/core/widgets/app_menu_row.dart';

// Bouton qui ouvre un menu : actions d'un spot, choix d'un tri. [selected] coche l'option en cours.
class AppMenuButton<T> extends StatelessWidget {
  const AppMenuButton({
    required this.tooltip,
    required this.options,
    required this.onSelected,
    this.selected,
    this.enabled = true,
    this.icon,
    this.child,
    super.key,
  });

  static const _minWidth = 200.0;

  final String tooltip;
  final List<AppMenuOption<T>> options;
  final ValueChanged<T> onSelected;
  final T? selected;
  final bool enabled;
  // Bouton rond, comme AppIconButton. Sinon : [child].
  final Widget? icon;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final spacing = theme.spacing;
    return PopupMenuButton<T>(
      tooltip: tooltip,
      enabled: enabled,
      icon: icon,
      iconSize: spacing.spacingL,
      style: icon == null ? null : AppIconButton.styleOf(context),
      position: PopupMenuPosition.under,
      offset: Offset(0, spacing.spacingXs),
      color: colors.surface,
      shadowColor: colors.scrim,
      constraints: const BoxConstraints(minWidth: _minWidth),
      menuPadding: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(theme.radius.rL),
        side: BorderSide(color: colors.border),
      ),
      onOpened: AppHaptics.tap,
      onSelected: (value) {
        AppHaptics.selection();
        onSelected(value);
      },
      itemBuilder: (_) => [
        for (final option in options)
          PopupMenuItem(
            value: option.value,
            enabled: option.enabled,
            padding: EdgeInsets.symmetric(horizontal: spacing.spacingM),
            child: AppMenuRow(
              option: option,
              selected: option.value == selected,
            ),
          ),
      ],
      child: child,
    );
  }
}
