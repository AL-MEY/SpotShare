import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Bouton rond translucide de la colonne d'actions, avec un petit libellé dessous (compteur, note).
class FeedActionButton extends StatelessWidget {
  const FeedActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.label,
    this.iconColor,
  });

  static const size = 48.0;

  final Widget icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final String? label;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final label = this.label;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: theme.spacing.spacing3xs,
      children: [
        IconButton(
          tooltip: tooltip,
          onPressed: onPressed == null
              ? null
              : () {
                  AppHaptics.tap();
                  onPressed!();
                },
          icon: icon,
          iconSize: theme.spacing.spacingXl,
          style: IconButton.styleFrom(
            fixedSize: const Size.square(size),
            backgroundColor: colors.mediaButton,
            disabledBackgroundColor: colors.mediaButton,
            foregroundColor: iconColor ?? colors.onMedia,
            disabledForegroundColor: colors.onMedia.withValues(
              alpha: theme.opacity.disabledContent,
            ),
          ),
        ),
        if (label != null)
          ExcludeSemantics(
            child: Text(
              label,
              style: theme.textStyles.l1.copyWith(color: colors.onMedia),
            ),
          ),
      ],
    );
  }
}
