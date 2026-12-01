import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/i18n/strings.g.dart';

class PhotoReorderHint extends StatelessWidget {
  const PhotoReorderHint({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    final t = context.t.spotEditor.photos;
    final theme = context.appTheme;
    final muted = theme.colors.foregroundMuted;
    return Row(
      spacing: theme.spacing.spacingXs,
      children: [
        if (count > 1) ...[
          Icon(
            Icons.pan_tool_outlined,
            size: theme.spacing.spacingM,
            color: muted,
          ),
          Text(
            t.reorderHint,
            style: theme.textStyles.b3.copyWith(color: muted),
          ),
        ],
        const Spacer(),
        Text(
          t.counter(count: count, max: Spot.maxMedia),
          style: theme.textStyles.b3.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
