import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Pastille d'information posée sur un écran : une icône et un texte court, touchable si [onTap] est donné.
class NoticePill extends StatelessWidget {
  const NoticePill({
    super.key,
    required this.icon,
    required this.label,
    this.isError = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isError;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final color = isError ? theme.colors.error : theme.colors.foreground;
    return Material(
      // surface et non background : en sombre, la pastille se confondrait avec le fond de la page.
      color: theme.colors.surface,
      shape: const StadiumBorder(),
      shadowColor: theme.colors.scrim,
      elevation: theme.spacing.spacing3xs,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: AppHaptics.withTap(onTap),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: theme.spacing.spacingM,
            vertical: theme.spacing.spacingS,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: theme.spacing.spacingXs,
            children: [
              Icon(icon, size: theme.spacing.spacingL, color: color),
              Flexible(
                child: Text(
                  label,
                  style: theme.textStyles.l1.copyWith(color: color),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
