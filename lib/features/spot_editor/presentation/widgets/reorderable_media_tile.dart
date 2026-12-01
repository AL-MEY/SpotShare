import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/draft_media_tile.dart';

class ReorderableMediaTile extends ConsumerWidget {
  const ReorderableMediaTile({
    required this.spotId,
    required this.index,
    required this.media,
    required this.count,
    super.key,
  });

  final String? spotId;
  final int index;
  final DraftMedia media;
  final int count;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final draft = ref.read(spotDraftProvider(spotId).notifier);
    final isCover = index == 0;
    final radius = BorderRadius.circular(
      isCover ? theme.radius.rM : theme.radius.rS,
    );
    final tile = DraftMediaTile(
      media: media,
      position: index + 1,
      isCover: isCover,
      borderRadius: radius,
      onRemove: () => draft.removeMedia(media),
      onTap: media is LocalPhoto
          ? () => context.push(AppRoutes.spotAnnotate(spotId, index))
          : null,
      onMoveEarlier: index > 0 ? () => draft.movePhoto(index, index - 1) : null,
      onMoveLater: index < count - 1
          ? () => draft.movePhoto(index, index + 1)
          : null,
    );
    return DragTarget<int>(
      onWillAcceptWithDetails: (details) => details.data != index,
      onAcceptWithDetails: (details) => draft.movePhoto(details.data, index),
      builder: (context, candidates, _) => LongPressDraggable<int>(
        data: index,
        feedback: Material(
          type: MaterialType.transparency,
          child: SizedBox.square(dimension: DraftMediaTile.size, child: tile),
        ),
        childWhenDragging: Opacity(
          opacity: theme.opacity.disabledContent,
          child: tile,
        ),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: candidates.isEmpty
                ? null
                : Border.all(
                    color: theme.colors.action,
                    width: theme.stroke.strokeM,
                  ),
          ),
          child: tile,
        ),
      ),
    );
  }
}
