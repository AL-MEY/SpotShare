import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot_editor/presentation/editor_step.dart';
import 'package:spotshare/i18n/strings.g.dart';

class EditorStepDot extends StatelessWidget {
  const EditorStepDot({
    required this.step,
    required this.current,
    required this.onTap,
    super.key,
  });

  static const circleSize = 28.0;
  static const width = 56.0;

  final EditorStep step;
  final EditorStep current;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final theme = context.appTheme;
    final colors = theme.colors;
    final isCurrent = step == current;
    final isDone = step.index < current.index;
    final isFilled = isCurrent || isDone;
    final number = '${step.index + 1}';
    return Semantics(
      button: onTap != null,
      selected: isCurrent,
      label: t.spotEditor.steps.step(
        n: step.index + 1,
        total: EditorStep.values.length,
        name: step.label(t),
      ),
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(theme.radius.rXs),
          child: SizedBox(
            width: width,
            child: Column(
              spacing: theme.spacing.spacingXs,
              children: [
                Container(
                  width: circleSize,
                  height: circleSize,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isFilled ? colors.action : null,
                    border: isFilled
                        ? null
                        : Border.all(
                            color: colors.border,
                            width: theme.stroke.strokeS,
                          ),
                    boxShadow: isCurrent
                        ? [
                            BoxShadow(
                              color: colors.border,
                              spreadRadius: theme.spacing.spacing2xs,
                            ),
                          ]
                        : null,
                  ),
                  child: isDone
                      ? Icon(
                          Icons.check,
                          size: theme.spacing.spacingM,
                          color: colors.onAction,
                        )
                      : Text(
                          number,
                          style: theme.textStyles.l1.copyWith(
                            color: isCurrent
                                ? colors.onAction
                                : colors.foregroundMuted,
                          ),
                        ),
                ),
                Text(
                  step.label(t),
                  style: theme.textStyles.b3.copyWith(
                    color: isFilled
                        ? colors.foreground
                        : colors.foregroundMuted,
                    fontWeight: isCurrent ? FontWeight.w600 : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
