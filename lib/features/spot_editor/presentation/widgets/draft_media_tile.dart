import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/spot_media.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/cover_badge.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/draft_media_image.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/media_tile_button.dart';
import 'package:spotshare/i18n/strings.g.dart';

class DraftMediaTile extends StatelessWidget {
  const DraftMediaTile({
    required this.media,
    required this.position,
    required this.borderRadius,
    required this.onRemove,
    this.isCover = false,
    this.onTap,
    this.onMoveEarlier,
    this.onMoveLater,
    super.key,
  });

  static const size = 104.0;

  final DraftMedia media;
  final int position;
  final BorderRadius borderRadius;
  final bool isCover;
  final VoidCallback onRemove;
  final VoidCallback? onTap;
  final VoidCallback? onMoveEarlier;
  final VoidCallback? onMoveLater;

  bool get _isVideo => switch (media) {
    ExistingMedia(media: SpotVideo()) => true,
    _ => false,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.t.spotEditor.photos;
    final theme = context.appTheme;
    final displayWidth = isCover ? MediaQuery.sizeOf(context).width : size;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Semantics(
      container: true,
      customSemanticsActions: {
        CustomSemanticsAction(label: t.moveEarlier(n: position)):
            ?onMoveEarlier,
        CustomSemanticsAction(label: t.moveLater(n: position)): ?onMoveLater,
      },
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(
              color: theme.colors.surfaceMuted,
              child: DraftMediaImage(
                media: media,
                decodeWidth: (displayWidth * dpr).round(),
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
            if (isCover)
              Positioned(
                left: theme.spacing.spacingS,
                bottom: theme.spacing.spacingS,
                child: const CoverBadge(),
              ),
            Semantics(
              container: true,
              button: onTap != null,
              label: onTap == null ? null : t.annotate(n: position),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: AppHaptics.withTap(onTap)),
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
          ],
        ),
      ),
    );
  }
}
