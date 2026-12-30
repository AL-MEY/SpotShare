import 'package:flutter/material.dart';
import 'package:spotshare/core/widgets/app_button.dart';

// Demande de confirmation avant une action qui fait perdre quelque chose (supprimer, abandonner).
// Vrai si l'utilisateur confirme ; le bouton de confirmation est en rouge.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String cancelLabel,
  required String confirmLabel,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        AppButton(
          label: cancelLabel,
          variant: AppButtonVariant.text,
          onPressed: () => Navigator.pop(dialogContext, false),
        ),
        AppButton(
          label: confirmLabel,
          variant: AppButtonVariant.danger,
          onPressed: () => Navigator.pop(dialogContext, true),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
