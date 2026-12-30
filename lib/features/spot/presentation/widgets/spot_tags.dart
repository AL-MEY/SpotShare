import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

class SpotTags extends StatelessWidget {
  const SpotTags({super.key, required this.tags});

  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Wrap(
      spacing: theme.spacing.spacingXs,
      runSpacing: theme.spacing.spacingXs,
      children: [
        for (final tag in tags)
          Container(
            constraints: BoxConstraints(minHeight: theme.spacing.spacing2xl),
            padding: EdgeInsets.symmetric(horizontal: theme.spacing.spacingS),
            decoration: BoxDecoration(
              border: Border.all(color: theme.colors.border),
              borderRadius: BorderRadius.circular(theme.radius.full),
            ),
            // widthFactor : la pastille garde la largeur de son texte.
            child: Center(
              widthFactor: 1,
              child: Text('#$tag', style: theme.textStyles.b2),
            ),
          ),
      ],
    );
  }
}
