import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Vrai si l'utilisateur confirme la suppression, qui emporte aussi les avis et les photos du spot.
Future<bool> showDeleteSpotDialog(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => const DeleteSpotDialog(),
  );
  return confirmed ?? false;
}

class DeleteSpotDialog extends StatelessWidget {
  const DeleteSpotDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t.spotEditor.deleteDialog;
    return AlertDialog(
      title: Text(t.title),
      content: Text(t.message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(t.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(
            foregroundColor: context.appTheme.colors.error,
          ),
          child: Text(t.confirm),
        ),
      ],
    );
  }
}
