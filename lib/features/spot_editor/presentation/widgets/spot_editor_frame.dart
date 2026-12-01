import 'package:flutter/material.dart';
import 'package:spotshare/features/spot_editor/presentation/editor_step.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/editor_step_indicator.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_editor_bottom_bar.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_editor_header.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotEditorFrame extends StatelessWidget {
  const SpotEditorFrame({
    required this.isEditing,
    required this.step,
    required this.reached,
    required this.onClose,
    required this.onStepSelected,
    required this.onBack,
    required this.onContinue,
    required this.onSubmit,
    required this.body,
    super.key,
  });

  static const maxWidth = 600.0;

  final bool isEditing;
  final EditorStep step;
  final EditorStep reached;
  final VoidCallback onClose;
  final ValueChanged<EditorStep> onStepSelected;
  final VoidCallback onBack;
  final VoidCallback onContinue;
  final VoidCallback onSubmit;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final t = context.t.spotEditor;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxWidth),
        child: Column(
          children: [
            SpotEditorHeader(
              title: isEditing ? t.editTitle : t.createTitle,
              onClose: onClose,
            ),
            EditorStepIndicator(
              current: step,
              reached: reached,
              onSelected: onStepSelected,
            ),
            Expanded(child: body),
            SpotEditorBottomBar(
              step: step,
              isEditing: isEditing,
              onBack: onBack,
              onContinue: onContinue,
              onSubmit: onSubmit,
            ),
          ],
        ),
      ),
    );
  }
}
