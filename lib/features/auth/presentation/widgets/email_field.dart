import 'package:flutter/material.dart';
import 'package:spotshare/core/widgets/app_text_field.dart';
import 'package:spotshare/i18n/strings.g.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

class EmailField extends StatelessWidget {
  const EmailField({required this.controller, super.key});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final t = context.t.auth;
    return AppTextField(
      label: t.email,
      controller: controller,
      leadingIcon: Icons.mail_outline,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.email],
      autocorrect: false,
      validator: (value) =>
          _emailPattern.hasMatch(value?.trim() ?? '') ? null : t.invalidEmail,
    );
  }
}
