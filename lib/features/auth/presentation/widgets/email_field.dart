import 'package:flutter/material.dart';
import 'package:spotshare/core/widgets/app_text_field.dart';
import 'package:spotshare/i18n/strings.g.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

class EmailField extends StatelessWidget {
  const EmailField({required this.controller, this.onSubmitted, super.key});

  final TextEditingController controller;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final t = context.t.auth;
    final onSubmitted = this.onSubmitted;
    return AppTextField(
      label: t.email,
      hint: t.emailHint,
      controller: controller,
      leadingIcon: Icons.mail_outline,
      keyboardType: TextInputType.emailAddress,
      textInputAction: onSubmitted == null
          ? TextInputAction.next
          : TextInputAction.done,
      onFieldSubmitted: onSubmitted == null ? null : (_) => onSubmitted(),
      autofillHints: const [AutofillHints.email],
      autocorrect: false,
      validator: (value) =>
          _emailPattern.hasMatch(value?.trim() ?? '') ? null : t.invalidEmail,
    );
  }
}
