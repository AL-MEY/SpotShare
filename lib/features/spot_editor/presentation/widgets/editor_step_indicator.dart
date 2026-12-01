import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot_editor/presentation/editor_step.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/editor_step_dot.dart';
import 'package:spotshare/i18n/strings.g.dart';

class EditorStepIndicator extends StatelessWidget {
  const EditorStepIndicator({
    required this.current,
    required this.reached,
    required this.onSelected,
    super.key,
  });

  final EditorStep current;
  final EditorStep reached;
  final ValueChanged<EditorStep> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final lineTop = EditorStepDot.circleSize / 2 - theme.stroke.strokeM / 2;
    return Semantics(
      container: true,
      label: context.t.spotEditor.steps.label,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          theme.spacing.spacingS,
          theme.spacing.spacingS,
          theme.spacing.spacingS,
          0,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final step in EditorStep.values) ...[
              if (!step.isFirst)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: lineTop),
                    child: SizedBox(
                      height: theme.stroke.strokeM,
                      child: ColoredBox(
                        color: step.index <= current.index
                            ? theme.colors.action
                            : theme.colors.border,
                      ),
                    ),
                  ),
                ),
              EditorStepDot(
                step: step,
                current: current,
                onTap: step != current && step.index <= reached.index
                    ? () => onSelected(step)
                    : null,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
