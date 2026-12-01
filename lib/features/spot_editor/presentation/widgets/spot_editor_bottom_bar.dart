import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/features/spot_editor/presentation/editor_step.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_editor_submit.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotEditorBottomBar extends StatelessWidget {
  const SpotEditorBottomBar({
    required this.step,
    required this.isEditing,
    required this.onBack,
    required this.onContinue,
    required this.onSubmit,
    super.key,
  });

  static const backWidth = 112.0;

  final EditorStep step;
  final bool isEditing;
  final VoidCallback onBack;
  final VoidCallback onContinue;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final t = context.t.spotEditor;
    final theme = context.appTheme;
    return ColoredBox(
      color: theme.colors.background,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          theme.spacing.spacingL,
          theme.spacing.spacingS,
          theme.spacing.spacingL,
          theme.spacing.spacingL,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: theme.spacing.spacingS,
          children: [
            if (!step.isFirst)
              SizedBox(
                width: backWidth,
                child: AppButton(
                  label: t.back,
                  variant: AppButtonVariant.outlined,
                  onPressed: onBack,
                ),
              ),
            Expanded(
              child: step.isLast
                  ? SpotEditorSubmit(isEditing: isEditing, onSubmit: onSubmit)
                  : FilledButton.icon(
                      onPressed: onContinue,
                      icon: const Icon(Icons.arrow_forward),
                      iconAlignment: IconAlignment.end,
                      label: Text(t.next),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
