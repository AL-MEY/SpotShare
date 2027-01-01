import 'package:flutter/material.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_message.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Fil sans réponses connues : en chargement, ou en erreur.
class RepliesStatus extends StatelessWidget {
  const RepliesStatus({super.key, required this.error});

  final Object? error;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final error = this.error;
    if (error == null) {
      return Padding(
        padding: EdgeInsets.all(theme.spacing.spacingS),
        child: SizedBox.square(
          dimension: theme.spacing.spacingL,
          child: const CircularProgressIndicator(),
        ),
      );
    }
    return Text(
      asFailure(error).message(context.t),
      style: theme.textStyles.b2,
    );
  }
}
