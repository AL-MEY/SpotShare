import 'package:flutter/services.dart';

// Le seul endroit qui choisit l'intensité d'un retour haptique : une même intention vibre pareil partout.
abstract final class AppHaptics {
  // Bouton touché.
  static void tap() => HapticFeedback.lightImpact();

  // Changement de choix, d'onglet, de page ou de cible.
  static void selection() => HapticFeedback.selectionClick();

  // Action aboutie : publication, enregistrement, j'aime.
  static void success() => HapticFeedback.mediumImpact();

  // Action refusée : formulaire incomplet.
  static void error() => HapticFeedback.heavyImpact();
}
