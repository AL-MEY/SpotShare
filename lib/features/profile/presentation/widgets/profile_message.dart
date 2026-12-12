import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/app_message.dart';
import 'package:spotshare/i18n/strings.g.dart';

// À la place de la grille : chargement, liste vide ou erreur avec « Réessayer » (sliver).
class ProfileMessage extends StatelessWidget {
  const ProfileMessage(String this.message, {super.key, this.onRetry});

  const ProfileMessage.loading({super.key}) : message = null, onRetry = null;

  final String? message;

  // Erreur : affiche « Réessayer » sous le message.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final message = this.message;
    final onRetry = this.onRetry;
    return SliverPadding(
      padding: EdgeInsets.all(theme.spacing.spacingXl),
      sliver: SliverToBoxAdapter(
        child: Center(
          child: message == null
              ? const CircularProgressIndicator()
              : AppMessage(
                  message: message,
                  actions: [
                    if (onRetry != null)
                      AppButton(
                        label: context.t.errors.retry,
                        variant: AppButtonVariant.outlined,
                        onPressed: onRetry,
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
