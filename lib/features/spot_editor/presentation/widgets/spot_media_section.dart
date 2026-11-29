import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/image_source_sheet.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft_rules.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/spot_draft_issue_text.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/add_media_tile.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/draft_media_tile.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/editor_section.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotMediaSection extends ConsumerWidget {
  const SpotMediaSection({required this.spotId, super.key});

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
    final t = context.t;
    final theme = context.appTheme;
    final media = ref.watch(
      spotDraftProvider(spotId).select((draft) => draft.media),
    );
    final showIssue = ref.watch(draftIssuesVisibleProvider(spotId));
    final draft = ref.read(spotDraftProvider(spotId).notifier);
    return EditorSection(
      title: t.spotEditor.sections.photos,
      trailing: t.spotEditor.photos.counter(
        count: media.length,
        max: Spot.maxMedia,
      ),
      error: showIssue ? SpotDraftRules.media(media)?.message(t) : null,
      child: Wrap(
        spacing: theme.spacing.spacingXs,
        runSpacing: theme.spacing.spacingXs,
        children: [
          for (final (index, item) in media.indexed)
            DraftMediaTile(
              // La clé suit le média : retirer une photo ne mélange pas l'état des vignettes voisines.
              key: ValueKey(item),
              media: item,
              position: index + 1,
              onRemove: () => draft.removeMedia(item),
              onAnnotate: item is LocalPhoto
                  ? () => context.push(AppRoutes.spotAnnotate(spotId, index))
                  : null,
            ),
          if (media.length < Spot.maxMedia)
            AddMediaTile(onTap: () => _pick(context, ref)),
        ],
      ),
    );
  }
}
