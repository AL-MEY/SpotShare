import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/image_source_sheet.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/add_media_tile.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/draft_media_tile.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/reorderable_media_tile.dart';

class DraftMediaGrid extends ConsumerWidget {
  const DraftMediaGrid({required this.spotId, super.key});

  static const coverHeight = 204.0;
  static const columns = 3;

  final String? spotId;

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (_) => const ImageSourceSheet(),
    );
    if (source == null || !context.mounted) return;
    await ref.read(spotDraftProvider(spotId).notifier).pickPhotos(source);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final media = ref.watch(
      spotDraftProvider(spotId).select((draft) => draft.media),
    );
    final canAdd = media.length < Spot.maxMedia;
    if (media.isEmpty) {
      return SizedBox(
        height: coverHeight,
        child: AddMediaTile(
          radius: theme.radius.rM,
          onTap: () => _pick(context, ref),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: theme.spacing.spacingXs,
      children: [
        SizedBox(
          height: coverHeight,
          child: ReorderableMediaTile(
            key: ValueKey(media.first),
            spotId: spotId,
            index: 0,
            media: media.first,
            count: media.length,
          ),
        ),
        GridView(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisExtent: DraftMediaTile.size,
            mainAxisSpacing: theme.spacing.spacingXs,
            crossAxisSpacing: theme.spacing.spacingXs,
          ),
          children: [
            for (final (index, item) in media.indexed.skip(1))
              ReorderableMediaTile(
                key: ValueKey(item),
                spotId: spotId,
                index: index,
                media: item,
                count: media.length,
              ),
            if (canAdd)
              AddMediaTile(
                radius: theme.radius.rS,
                onTap: () => _pick(context, ref),
              ),
          ],
        ),
      ],
    );
  }
}
