import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/editor_step_title.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_preview_card.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_tags_field.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/tag_suggestions.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotTagsStep extends StatelessWidget {
  const SpotTagsStep({
    required this.spotId,
    required this.titleController,
    super.key,
  });

  final String? spotId;
  final TextEditingController titleController;

  @override
  Widget build(BuildContext context) {
    final t = context.t.spotEditor.tags;
    final theme = context.appTheme;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        theme.spacing.spacingL,
        0,
        theme.spacing.spacingL,
        theme.spacing.spacingM,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: theme.spacing.spacingS,
        children: [
          EditorStepTitle(title: t.title),
          SpotTagsField(spotId: spotId),
          TagSuggestions(spotId: spotId),
          Padding(
            padding: EdgeInsets.only(top: theme.spacing.spacingXs),
            child: Text(t.preview, style: theme.textStyles.l1),
          ),
          SpotPreviewCard(spotId: spotId, titleController: titleController),
        ],
      ),
    );
  }
}
