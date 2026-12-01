import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotSectionTabs extends StatelessWidget {
  const SpotSectionTabs({
    super.key,
    required this.current,
    required this.onSelected,
  });

  final int current;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final t = context.t.spot.sections;
    final labels = [t.overview, t.place, t.reviews];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(theme.radius.full),
        boxShadow: theme.shadows.float,
      ),
      child: Padding(
        padding: EdgeInsets.all(theme.spacing.spacing2xs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: theme.spacing.spacing2xs,
          children: [
            for (final (i, label) in labels.indexed)
              Semantics(
                button: true,
                selected: i == current,
                child: Material(
                  color: i == current ? colors.action : colors.surface,
                  shape: const StadiumBorder(),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () => onSelected(i),
                    child: Container(
                      height:
                          theme.spacing.spacing3xl - theme.spacing.spacing2xs,
                      alignment: Alignment.center,
                      padding: EdgeInsets.symmetric(
                        horizontal: theme.spacing.spacingM,
                      ),
                      child: Text(
                        label,
                        style: theme.textStyles.l1.copyWith(
                          color: i == current
                              ? colors.onAction
                              : colors.foregroundMuted,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
