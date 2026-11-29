import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/spot_media.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/draft_media_image.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/media_tile_button.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Vignette d'un média du brouillon, avec ses actions : retirer, et annoter si [onAnnotate] est fourni.
class DraftMediaTile extends StatelessWidget {
  const DraftMediaTile({
    required this.media,
    required this.position,
    required this.onRemove,
    this.onAnnotate,
    super.key,
  });

  static const size = 104.0;

  final DraftMedia media;
  // Rang affiché (à partir de 1), pour distinguer les boutons au lecteur d'écran.
  final int position;
  final VoidCallback onRemove;
  final VoidCallback? onAnnotate;

  bool get _isVideo => switch (media) {
    ExistingMedia(media: SpotVideo()) => true,
    _ => false,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.t.spotEditor.photos;
    final theme = context.appTheme;
    final onAnnotate = this.onAnnotate;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return SizedBox.square(
      dimension: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(theme.radius.rM),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(
              color: theme.colors.surfaceMuted,
              child: DraftMediaImage(
                media: media,
                decodeWidth: (size * dpr).round(),
              ),
            ),
            if (_isVideo)
              Center(
                child: Icon(
                  Icons.play_circle_outline,
                  color: theme.colors.onMedia,
                  semanticLabel: t.video,
                ),
              ),
            Align(
              alignment: Alignment.topRight,
              child: MediaTileButton(
                icon: Icons.close,
                tooltip: t.remove(n: position),
                onPressed: onRemove,
              ),
            ),
            if (onAnnotate != null)
              Align(
                alignment: Alignment.bottomLeft,
                child: MediaTileButton(
                  icon: Icons.draw_outlined,
                  tooltip: t.annotate(n: position),
                  onPressed: onAnnotate,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
