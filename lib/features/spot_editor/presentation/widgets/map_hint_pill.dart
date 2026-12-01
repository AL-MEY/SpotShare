import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/i18n/strings.g.dart';

class MapHintPill extends StatelessWidget {
  const MapHintPill({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.surface,
          borderRadius: BorderRadius.circular(theme.radius.full),
          boxShadow: theme.shadows.float,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: theme.spacing.spacingS,
            vertical: theme.spacing.spacingXs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: theme.spacing.spacingXs,
            children: [
              Icon(Icons.pan_tool_outlined, size: theme.spacing.spacingM),
              Flexible(
                child: Text(
                  context.t.spotEditor.location.mapHint,
                  style: theme.textStyles.b3.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
