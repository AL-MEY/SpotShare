import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Un onglet du feed : texte blanc, souligné quand il est choisi, estompé sinon.
class FeedTabLabel extends StatelessWidget {
  const FeedTabLabel({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  // Cible tactile de 48 dp au moins, même si le texte est plus petit.
  static const _minTapSize = 48.0;

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final color = selected
        ? colors.onMedia
        : colors.onMedia.withValues(alpha: theme.opacity.disabledContent);
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: _minTapSize,
            minWidth: _minTapSize,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            spacing: theme.spacing.spacing2xs,
            children: [
              AnimatedDefaultTextStyle(
                duration: Durations.short4,
                style: theme.textStyles.h3.copyWith(color: color),
                child: Text(label),
              ),
              AnimatedContainer(
                duration: Durations.short4,
                curve: Curves.easeOutCubic,
                width: selected ? theme.spacing.spacingL : 0,
                height: theme.stroke.strokeL,
                decoration: BoxDecoration(
                  color: colors.onMedia,
                  borderRadius: BorderRadius.circular(theme.radius.full),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
