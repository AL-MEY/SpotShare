import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/i18n/strings.g.dart';

// L'image d'un média du brouillon : fichier de l'appareil ou image déjà en ligne.
class DraftMediaImage extends StatelessWidget {
  const DraftMediaImage({
    required this.media,
    required this.decodeWidth,
    super.key,
  });

  final DraftMedia media;
  // Largeur de décodage : inutile de garder en mémoire une photo de 1600 px pour une vignette.
  final int decodeWidth;

  @override
  Widget build(BuildContext context) {
    // switch exhaustif sur la classe scellée : un nouveau type de média ne compilerait pas sans son cas.
    return switch (media) {
      LocalPhoto(:final path) => Image.file(
        File(path),
        fit: BoxFit.cover,
        cacheWidth: decodeWidth,
        errorBuilder: (_, _, _) => const _UnreadableMedia(),
      ),
      ExistingMedia(:final media) => CachedNetworkImage(
        imageUrl: media.previewUrl,
        fit: BoxFit.cover,
        memCacheWidth: decodeWidth,
        placeholder: (_, _) => const SizedBox.expand(),
        errorWidget: (_, _, _) => const _UnreadableMedia(),
      ),
    };
  }
}

class _UnreadableMedia extends StatelessWidget {
  const _UnreadableMedia();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Icon(
        Icons.broken_image_outlined,
        color: context.appTheme.colors.foregroundMuted,
        semanticLabel: context.t.spotEditor.photos.unreadable,
      ),
    );
  }
}
