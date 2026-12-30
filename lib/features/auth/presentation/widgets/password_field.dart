import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/widgets/app_text_field.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Sert à la connexion comme à la création : seule la présence est vérifiée ici, PasswordPolicy s'applique à la création.
class PasswordField extends StatefulWidget {
  const PasswordField({
    required this.controller,
    this.onSubmitted,
    this.isNew = false,
    super.key,
  });

  final TextEditingController controller;
  final VoidCallback? onSubmitted;

  // Mot de passe à créer : le trousseau du téléphone propose d'en générer un.
  final bool isNew;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  var _obscured = true;

  @override
  Widget build(BuildContext context) {
    final t = context.t.auth;
    return AppTextField(
      label: t.password,
      hint: t.passwordHint,
      controller: widget.controller,
      obscureText: _obscured,
      suffix: IconButton(
        tooltip: _obscured ? t.showPassword : t.hidePassword,
        icon: Icon(
          _obscured ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        ),
        onPressed: AppHaptics.withTap(
          () => setState(() => _obscured = !_obscured),
        ),
      ),
      textInputAction: TextInputAction.done,
      autofillHints: [
        if (widget.isNew) AutofillHints.newPassword else AutofillHints.password,
      ],
      onFieldSubmitted: (_) => widget.onSubmitted?.call(),
      validator: (value) => (value ?? '').isEmpty ? t.passwordRequired : null,
    );
  }
}
