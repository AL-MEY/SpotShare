import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/spot_media.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_preview_image.dart';

// Image de la vidéo cadrée comme le lecteur : rien ne saute quand la lecture démarre.
class SpotVideoPoster extends StatelessWidget {
  const SpotVideoPoster({super.key, required this.video});

  final SpotVideo video;

  @override
  Widget build(BuildContext context) {
    final galleryWidth =
        MediaQuery.sizeOf(context).width *
        MediaQuery.devicePixelRatioOf(context);
    return SpotPreviewImage(
      url: video.thumbnailUrl,
      decodeWidth: galleryWidth.round(),
      previewWidth: galleryWidth.round(),
      fit: BoxFit.contain,
      fallback: ColoredBox(color: context.appTheme.colors.inverse),
    );
  }
}
