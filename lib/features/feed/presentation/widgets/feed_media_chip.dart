import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Pastille translucide posée sur une photo (filtre de catégorie, zone du flux).
// Choisie : fond blanc et texte noir, pour rester lisible sur n'importe quelle image.
class FeedMediaChip extends StatelessWidget {
  const FeedMediaChip({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.selected = false,
    this.trailingIcon,
    this.tooltip,
  });

  static const height = 44.0;

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool selected;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final foreground = selected ? colors.mediaBackground : colors.onMedia;
    final iconSize = theme.spacing.spacingL;
    final chip = Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.onMedia : colors.mediaButton,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: height,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: theme.spacing.spacingM),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: theme.spacing.spacing2xs,
                children: [
                  if (icon case final icon?)
                    Icon(icon, size: iconSize, color: foreground),
                  Text(
                    label,
                    style: theme.textStyles.l1.copyWith(color: foreground),
                  ),
                  if (trailingIcon case final trailing?)
                    Icon(trailing, size: iconSize, color: foreground),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final tooltip = this.tooltip;
    return tooltip == null ? chip : Tooltip(message: tooltip, child: chip);
  }
}
