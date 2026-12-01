import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

// Image sans fondu : l'aperçu déjà décodé s'affiche, puis la version nette le remplace.
class SpotPreviewImage extends StatelessWidget {
  const SpotPreviewImage({
    super.key,
    required this.url,
    required this.previewWidth,
    required this.fit,
    required this.fallback,
    this.decodeWidth,
  });

  final String url;

  // Largeur (px) de la version déjà en mémoire, servie comme aperçu.
  final int previewWidth;

  // Largeur (px) de la version nette ; null = résolution d'origine.
  final int? decodeWidth;
  final BoxFit fit;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      memCacheWidth: decodeWidth,
      fadeInDuration: Duration.zero,
      fadeOutDuration: Duration.zero,
      placeholderFadeInDuration: Duration.zero,
      placeholder: (_, _) => Image(
        // Même clé de cache que l'image décodée à cette largeur ailleurs : lecture synchrone.
        image: ResizeImage(
          CachedNetworkImageProvider(url),
          width: previewWidth,
        ),
        fit: fit,
        gaplessPlayback: true,
        frameBuilder: (_, child, frame, _) => frame == null ? fallback : child,
        errorBuilder: (_, _, _) => fallback,
      ),
      errorWidget: (_, _, _) => fallback,
    );
  }
}
