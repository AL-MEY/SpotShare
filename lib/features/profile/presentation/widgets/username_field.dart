import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:spotshare/core/widgets/app_text_field.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/profile/presentation/widgets/username_availability.dart';
import 'package:spotshare/i18n/strings.g.dart';

class UsernameField extends StatelessWidget {
  const UsernameField({required this.controller, super.key});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final t = context.t.profile;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppTextField(
          label: t.username,
          hint: t.usernameHint,
          controller: controller,
          prefixText: '@',
          maxLength: UserProfile.usernameMaxLength,
          autocorrect: false,
          autofillHints: const [AutofillHints.username],
          textInputAction: TextInputAction.done,
          inputFormatters: [
            TextInputFormatter.withFunction(
              (_, value) => value.copyWith(text: value.text.toLowerCase()),
            ),
          ],
          validator: (value) =>
              UserProfile.usernamePattern.hasMatch(value ?? '')
              ? null
              : t.usernameInvalid(
                  min: UserProfile.usernameMinLength,
                  max: UserProfile.usernameMaxLength,
                ),
        ),
        ValueListenableBuilder(
          valueListenable: controller,
          builder: (context, value, _) =>
              UsernameAvailability(username: value.text),
        ),
      ],
    );
  }
}
