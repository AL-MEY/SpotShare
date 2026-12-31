import 'package:flutter/material.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/app_dialog.dart';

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
    builder: (dialogContext) => AppDialog(
      title: title,
      message: message,
      actions: [
        AppButton(
          label: confirmLabel,
          variant: AppButtonVariant.dangerFilled,
          onPressed: () => Navigator.pop(dialogContext, true),
        ),
        AppButton(
          label: cancelLabel,
          variant: AppButtonVariant.muted,
          onPressed: () => Navigator.pop(dialogContext, false),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
