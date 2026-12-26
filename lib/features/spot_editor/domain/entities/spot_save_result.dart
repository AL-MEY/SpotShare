// Ce qu'est devenu un spot après l'envoi du formulaire.
sealed class SpotSaveResult {
  const SpotSaveResult(this.spotId);

  final String spotId;
}

// Enregistré sur le serveur.
final class SpotSaved extends SpotSaveResult {
  const SpotSaved(super.spotId);
}

// Gardé sur l'appareil : le réseau n'a pas répondu.
final class SpotQueued extends SpotSaveResult {
  const SpotQueued(super.spotId);
}
