import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

class SpotPlaceRow extends StatelessWidget {
  const SpotPlaceRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final subtitle = this.subtitle;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: theme.spacing.spacing4xl + theme.spacing.spacing2xs,
      ),
      child: Row(
        spacing: theme.spacing.spacingS,
        children: [
          Container(
            width: theme.spacing.spacing3xl,
            height: theme.spacing.spacing3xl,
            decoration: BoxDecoration(
              color: colors.border,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: theme.spacing.spacingM,
              color: colors.foreground,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textStyles.l1),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: theme.textStyles.b3.copyWith(
                      color: colors.foregroundMuted,
                    ),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
