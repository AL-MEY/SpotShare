import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// surface : sur un fond de page ; floating : posée sur la carte (ombre) ; media : translucide sur une photo.
enum AppChipVariant { surface, floating, media }

// Pastille de filtre ou de choix, avec retour haptique. Sans onTap, elle est désactivée.
class AppChip extends StatelessWidget {
  const AppChip({
    required this.label,
    required this.onTap,
    this.selected = false,
    this.variant = AppChipVariant.surface,
    this.icon,
    this.trailingIcon,
    this.tooltip,
    super.key,
  });

  static const height = 44.0;

  final String label;
  final VoidCallback? onTap;
  final bool selected;
  final AppChipVariant variant;
  final IconData? icon;
  final IconData? trailingIcon;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final onTap = this.onTap;
    final isMedia = variant == AppChipVariant.media;
    final background = switch ((isMedia, selected)) {
      (true, true) => colors.onMedia,
      (true, false) => colors.mediaButton,
      (false, true) => colors.action,
      (false, false) => colors.surface,
    };
    final foreground = switch ((isMedia, selected)) {
      (true, true) => colors.mediaBackground,
      (true, false) => colors.onMedia,
      (false, true) => colors.onAction,
      (false, false) when onTap == null => colors.foregroundMuted,
      (false, false) => colors.foreground,
    };
    final shape = StadiumBorder(
      side: isMedia
          ? BorderSide.none
          : BorderSide(
              color: selected ? colors.action : colors.border,
              width: theme.stroke.strokeS,
            ),
    );
    final iconSize = theme.spacing.spacingL;
    Widget chip = Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      child: Material(
        color: background,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap == null
              ? null
              : () {
                  AppHaptics.selection();
                  onTap();
                },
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
    if (variant == AppChipVariant.floating) {
      chip = DecoratedBox(
        decoration: ShapeDecoration(shape: shape, shadows: theme.shadows.float),
        child: chip,
      );
    }
    final tooltip = this.tooltip;
    return tooltip == null ? chip : Tooltip(message: tooltip, child: chip);
  }
}
