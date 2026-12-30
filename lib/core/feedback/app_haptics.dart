import 'package:flutter/services.dart';

// Le seul endroit qui choisit l'intensité d'un retour haptique : une même intention vibre pareil partout.
abstract final class AppHaptics {
  // Bouton, carte ou photo touchés.
  static void tap() => HapticFeedback.lightImpact();

  // Changement de choix, d'onglet, de page ou de cible.
  static void selection() => HapticFeedback.selectionClick();

  // Action aboutie : publication, enregistrement, j'aime.
  static void success() => HapticFeedback.mediumImpact();

  // Action refusée ou échouée : formulaire incomplet, message d'erreur.
  static void error() => HapticFeedback.heavyImpact();

  // Ajoutent la vibration à l'action d'un widget. Une action nulle (bouton désactivé) reste nulle.
  static VoidCallback? withTap(VoidCallback? action) => _with(tap, action);

  static VoidCallback? withSelection(VoidCallback? action) =>
      _with(selection, action);

  static VoidCallback? _with(VoidCallback feedback, VoidCallback? action) {
    if (action == null) return null;
    return () {
      feedback();
      action();
    };
  }
}
