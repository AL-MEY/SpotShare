import 'package:flutter/material.dart';
import 'package:spotshare/core/widgets/app_text_field.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/i18n/strings.g.dart';

class DisplayNameField extends StatelessWidget {
  const DisplayNameField({required this.controller, super.key});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final t = context.t.profile;
    return AppTextField(
      label: t.displayName,
      hint: t.displayNameHint,
      controller: controller,
      maxLength: UserProfile.displayNameMaxLength,
      textInputAction: TextInputAction.next,
      textCapitalization: TextCapitalization.words,
      autofillHints: const [AutofillHints.nickname],
      validator: (value) => switch (UserProfile.lengthOf(value ?? '')) {
        < UserProfile.displayNameMinLength => t.displayNameTooShort(
          min: UserProfile.displayNameMinLength,
        ),
        > UserProfile.displayNameMaxLength => t.tooLong(
          max: UserProfile.displayNameMaxLength,
        ),
        _ => null,
      },
    );
  }
}
