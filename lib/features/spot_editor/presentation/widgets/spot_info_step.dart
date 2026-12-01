import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/editor_step_title.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_category_selector.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_description_field.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_title_field.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotInfoStep extends StatelessWidget {
  const SpotInfoStep({
    required this.spotId,
    required this.titleController,
    required this.descriptionController,
    super.key,
  });

  final String? spotId;
  final TextEditingController titleController;
  final TextEditingController descriptionController;

  @override
  Widget build(BuildContext context) {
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
        spacing: theme.spacing.spacingM,
        children: [
          EditorStepTitle(title: context.t.spotEditor.info.title),
          SpotTitleField(controller: titleController),
          SpotCategorySelector(spotId: spotId),
          SpotDescriptionField(controller: descriptionController),
        ],
      ),
    );
  }
}
