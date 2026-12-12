import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/i18n/strings.g.dart';

class CoverBadge extends StatelessWidget {
  const CoverBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.mediaLabel,
        borderRadius: BorderRadius.circular(theme.radius.full),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacing.spacingS,
          vertical: theme.spacing.spacing2xs,
        ),
        child: Text(
          context.t.spotEditor.photos.cover,
          style: theme.textStyles.b3.copyWith(
            color: theme.colors.onMedia,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
