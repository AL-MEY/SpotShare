import 'package:flutter/material.dart';
import 'package:spotshare/core/widgets/app_text_field.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft_rules.dart';
import 'package:spotshare/features/spot_editor/presentation/spot_draft_issue_text.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotDescriptionField extends StatelessWidget {
  const SpotDescriptionField({required this.controller, super.key});

  static const _minLines = 3;
  static const _maxLines = 8;

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return AppTextField(
      label: t.spotEditor.description,
      hint: t.spotEditor.descriptionHint,
      controller: controller,
      minLines: _minLines,
      maxLines: _maxLines,
      maxLength: Spot.descriptionMaxLength,
      textCapitalization: TextCapitalization.sentences,
      validator: (value) => SpotDraftRules.description(value ?? '')?.message(t),
    );
  }
}
