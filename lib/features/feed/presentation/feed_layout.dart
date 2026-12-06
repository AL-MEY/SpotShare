import 'package:flutter/widgets.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_navigation_bar.dart';

// Hauteur laissée libre en bas d'une carte du feed pour la barre de navigation flottante.
// Les points du carrousel de médias se posent juste au-dessus.
// Sans barre (post ouvert seul, depuis la fiche) : juste la marge du bas.
double feedBottomInset(BuildContext context, {bool withNavigationBar = true}) {
  final spacing = context.appTheme.spacing;
  final bar = withNavigationBar
      ? AppNavigationBar.height + spacing.spacingM
      : 0.0;
  return MediaQuery.paddingOf(context).bottom + spacing.spacingL + bar;
}

// Hauteur d'un point du carrousel de médias.
double feedMediaDotSize(BuildContext context) =>
    context.appTheme.spacing.spacing2xs * 2;

// Bas du titre et des actions : au-dessus de la barre et des points du carrousel.
// Le même pour toutes les cartes, avec ou sans points, pour qu'elles restent alignées.
double feedContentBottom(
  BuildContext context, {
  bool withNavigationBar = true,
}) =>
    feedBottomInset(context, withNavigationBar: withNavigationBar) +
    feedMediaDotSize(context) +
    context.appTheme.spacing.spacingM;
