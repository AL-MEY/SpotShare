import 'package:flutter/material.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_message.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/app_message.dart';
import 'package:spotshare/core/widgets/app_top_bar.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Le spot à modifier est introuvable, n'est pas le nôtre, ou n'a pas pu être chargé.
class SpotEditorUnavailable extends StatelessWidget {
  const SpotEditorUnavailable({
    required this.failure,
    this.title,
    this.onRetry,
    super.key,
  });

  final Failure failure;
  // Titre de la barre ; par défaut celui de l'édition.
  final String? title;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final onRetry = this.onRetry;
    return Scaffold(
      appBar: AppTopBar(title: title ?? t.spotEditor.editTitle),
      body: SafeArea(
        child: AppMessage(
          icon: Icons.error_outline,
          title: failure.title(t),
          message: failure.message(t),
          actions: [
            if (onRetry != null)
              AppButton(label: t.errors.retry, onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
