import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Carte de spot décorative posée sur l'illustration de l'accueil.
class WelcomeSpotCard extends StatelessWidget {
  const WelcomeSpotCard({
    required this.icon,
    required this.name,
    required this.reviews,
    super.key,
  });

  final IconData icon;
  final String name;
  final String reviews;

  static const _iconSize = 40.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(
        theme.spacing.spacing2xs + theme.spacing.spacing3xs,
        theme.spacing.spacing2xs + theme.spacing.spacing3xs,
        theme.spacing.spacingM,
        theme.spacing.spacing2xs + theme.spacing.spacing3xs,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(theme.radius.full),
        boxShadow: theme.shadows.float,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: theme.spacing.spacingS,
        children: [
          Container(
            width: _iconSize,
            height: _iconSize,
            decoration: BoxDecoration(
              color: colors.accent,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: theme.spacing.spacingL,
              color: colors.onAccent,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(name, style: theme.textStyles.l1),
              Row(
                spacing: theme.spacing.spacing2xs,
                children: [
                  Icon(
                    Icons.star,
                    size: theme.spacing.spacingS,
                    color: colors.accent,
                  ),
                  Text(
                    reviews,
                    style: theme.textStyles.b3.copyWith(
                      color: colors.foregroundMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
