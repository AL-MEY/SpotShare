import 'package:flutter/material.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Vrai si l'utilisateur confirme qu'il abandonne ses modifications.
Future<bool> showDiscardDraftDialog(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => const DiscardDraftDialog(),
  );
  return confirmed ?? false;
}

class DiscardDraftDialog extends StatelessWidget {
  const DiscardDraftDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t.spotEditor.discard;
    return AlertDialog(
      title: Text(t.title),
      content: Text(t.message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(t.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(t.confirm),
        ),
      ],
    );
  }
}
