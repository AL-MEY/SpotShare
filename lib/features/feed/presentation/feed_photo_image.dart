import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';

// Largeur de décodage d'une photo du feed : celle de l'écran, en pixels physiques.
// Pas de photo 4K gardée en mémoire pour rien.
int feedPhotoDecodeWidth(BuildContext context) =>
    (MediaQuery.sizeOf(context).width * MediaQuery.devicePixelRatioOf(context))
        .round();

// Télécharge une photo du feed (cache disque de cached_network_image) et la décode
// en mémoire, à la même taille que FeedPhoto : quand la carte s'affiche, l'image est prête.
// La clé doit être exactement celle que construit CachedNetworkImage avec memCacheWidth
// (un ResizeImage autour du CachedNetworkImageProvider), sinon le cache ne la retrouve pas.
// Un échec est ignoré : FeedPhoto réessaiera et affichera son erreur.
void precacheFeedPhoto(BuildContext context, String url) {
  final image = ResizeImage.resizeIfNeeded(
    feedPhotoDecodeWidth(context),
    null,
    CachedNetworkImageProvider(url),
  );
  unawaited(precacheImage(image, context, onError: (_, _) {}));
}
