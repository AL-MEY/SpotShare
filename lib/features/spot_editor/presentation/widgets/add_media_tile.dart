import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot_editor/presentation/dashed_border_painter.dart';
import 'package:spotshare/i18n/strings.g.dart';

class AddMediaTile extends StatelessWidget {
  const AddMediaTile({required this.radius, required this.onTap, super.key});

  final double radius;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.t.spotEditor.photos;
    final theme = context.appTheme;
    final borderRadius = BorderRadius.circular(radius);
    return Semantics(
      button: true,
      label: t.add,
      child: ExcludeSemantics(
        child: CustomPaint(
          foregroundPainter: DashedBorderPainter(
            color: theme.colors.foregroundMuted,
            strokeWidth: theme.stroke.strokeS,
            radius: radius,
            dashLength: theme.spacing.spacing2xs,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: borderRadius,
              onTap: AppHaptics.withTap(onTap),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: theme.spacing.spacing2xs,
                  children: [
                    Icon(Icons.add, color: theme.colors.foreground),
                    Text(t.addShort, style: theme.textStyles.l1),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
