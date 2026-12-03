import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Champ de formulaire avec son libellé au-dessus. Bordures et remplissage : inputDecorationTheme.
class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.label,
    this.controller,
    this.hint,
    this.leadingIcon,
    this.prefixText,
    this.suffix,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.autocorrect = true,
    this.inputFormatters,
    this.obscureText = false,
    this.maxLength,
    this.minLines,
    this.maxLines = 1,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  // Icône à gauche du texte (e-mail, mot de passe, recherche).
  final IconData? leadingIcon;
  // Texte fixe devant la saisie (« @ » d'un nom d'utilisateur).
  final String? prefixText;
  final Widget? suffix;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final bool autocorrect;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscureText;
  final int? maxLength;
  final int? minLines;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final icon = leadingIcon;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: theme.spacing.spacingXs,
      children: [
        ExcludeSemantics(child: Text(label, style: theme.textStyles.l1)),
        Semantics(
          label: label,
          child: TextFormField(
            controller: controller,
            style: theme.textStyles.b1,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: icon == null
                  ? null
                  : Icon(icon, size: theme.spacing.spacingL),
              prefixText: prefixText,
              suffixIcon: suffix,
            ),
            validator: validator,
            onChanged: onChanged,
            onFieldSubmitted: onFieldSubmitted,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            textCapitalization: textCapitalization,
            autofillHints: autofillHints,
            autocorrect: autocorrect,
            inputFormatters: inputFormatters,
            obscureText: obscureText,
            maxLength: maxLength,
            minLines: minLines,
            maxLines: maxLines,
          ),
        ),
      ],
    );
  }
}
