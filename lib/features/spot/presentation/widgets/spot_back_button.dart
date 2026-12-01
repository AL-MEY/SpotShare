import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/widgets/app_icon_button.dart';

class SpotBackButton extends StatelessWidget {
  const SpotBackButton({
    super.key,
    this.fallbackLocation = AppRoutes.home,
    this.onMedia = false,
    this.closeTooltip,
  });

  final String fallbackLocation;

  // Variante lisible sur une photo.
  final bool onMedia;

  // Si renseigné : icône de fermeture au lieu de la flèche retour.
  final String? closeTooltip;

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(fallbackLocation);

  @override
  Widget build(BuildContext context) {
    final tooltip = closeTooltip;
    return AppIconButton(
      icon: tooltip == null
          ? Icons.arrow_back_ios_new_rounded
          : Icons.close_rounded,
      tooltip: tooltip ?? MaterialLocalizations.of(context).backButtonTooltip,
      onMedia: onMedia,
      onPressed: () => _back(context),
    );
  }
}
