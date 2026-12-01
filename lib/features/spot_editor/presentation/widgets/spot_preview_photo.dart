import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/draft_media_image.dart';

class SpotPreviewPhoto extends StatelessWidget {
  const SpotPreviewPhoto({required this.media, super.key});

  static const size = 96.0;

  final DraftMedia? media;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final media = this.media;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(theme.radius.rS),
      child: SizedBox.square(
        dimension: size,
        child: ColoredBox(
          color: theme.colors.surfaceMuted,
          child: media == null
              ? Icon(Icons.image_outlined, color: theme.colors.foregroundMuted)
              : DraftMediaImage(
                  media: media,
                  decodeWidth: (size * dpr).round(),
                ),
        ),
      ),
    );
  }
}
