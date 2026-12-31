import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_menu_option.dart';

class AppMenuRow extends StatelessWidget {
  const AppMenuRow({required this.option, required this.selected, super.key});

  final AppMenuOption<Object?> option;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final color = switch (option) {
      AppMenuOption(enabled: false) => colors.foregroundMuted,
      AppMenuOption(isDanger: true) => colors.error,
      _ => colors.foreground,
    };
    return Semantics(
      selected: selected,
      child: Row(
        spacing: theme.spacing.spacingS,
        children: [
          if (option.icon case final icon?)
            Icon(icon, size: theme.spacing.spacingL, color: color),
          Expanded(
            child: Text(
              option.label,
              style: theme.textStyles.l1.copyWith(color: color),
            ),
          ),
          if (selected)
            Icon(
              Icons.check_rounded,
              size: theme.spacing.spacingL,
              color: color,
            ),
        ],
      ),
    );
  }
}
