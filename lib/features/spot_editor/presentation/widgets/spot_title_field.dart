import 'package:flutter/material.dart';
import 'package:spotshare/core/widgets/app_text_field.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft_rules.dart';
import 'package:spotshare/features/spot_editor/presentation/spot_draft_issue_text.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotTitleField extends StatelessWidget {
  const SpotTitleField({required this.controller, super.key});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return AppTextField(
      label: t.spotEditor.title,
      hint: t.spotEditor.titleHint,
      controller: controller,
      maxLength: Spot.titleMaxLength,
      textInputAction: TextInputAction.next,
      textCapitalization: TextCapitalization.sentences,
      validator: (value) => SpotDraftRules.title(value ?? '')?.message(t),
    );
  }
}
