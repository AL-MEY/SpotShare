import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:spotshare/core/theme/app_theme.dart';

class SpotChoiceChip extends StatelessWidget {
  const SpotChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final enabled = onTap != null;
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: Material(
        color: selected ? colors.action : colors.surface,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? colors.action : colors.border),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: enabled
              ? () {
                  HapticFeedback.selectionClick();
                  onTap?.call();
                }
              : null,
          child: Container(
            height: theme.spacing.spacing3xl,
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(horizontal: theme.spacing.spacingM),
            child: Text(
              label,
              style: (selected ? theme.textStyles.l1 : theme.textStyles.b2)
                  .copyWith(
                    color: selected
                        ? colors.onAction
                        : enabled
                        ? colors.foreground
                        : colors.foregroundMuted,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
