import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/app_top_bar.dart';
import 'package:spotshare/core/widgets/error_bottom_sheet.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/annotation_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/annotation_canvas.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/annotation_toolbar.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_editor_unavailable.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Dessiner sur la photo n° [index] du brouillon. Ouverte par-dessus le formulaire, dont elle modifie le brouillon.
class PhotoAnnotationPage extends ConsumerWidget {
  const PhotoAnnotationPage({
    required this.spotId,
    required this.index,
    super.key,
  });

  final String? spotId;
  final int index;

  void _save(
    BuildContext context,
    WidgetRef ref,
    LocalPhoto original,
    ui.Image photo,
  ) {
    final save = ref.read(annotatedPhotoSaverProvider);
    final strokes = ref.read(annotationStrokesProvider);
    final draft = ref.read(spotDraftProvider(spotId).notifier);
    ref.read(annotationSaveControllerProvider.notifier).submit(() async {
      try {
        final path = await save(photo, strokes, originalPath: original.path);
        draft.replaceMedia(original, path);
      } catch (e) {
        throw e is Failure ? e : UnknownFailure(e);
      }
      if (context.mounted) context.pop();
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.spotEditor.annotation;
    final theme = context.appTheme;
    final media = ref.watch(
      spotDraftProvider(spotId).select(
        (draft) => index < draft.media.length ? draft.media[index] : null,
      ),
    );
    // Seule une photo de l'appareil s'annote : une photo déjà en ligne n'est pas un fichier local.
    if (media is! LocalPhoto) {
      return SpotEditorUnavailable(
        title: t.title,
        failure: const NotFoundFailure(),
      );
    }
    ref.listen(annotationSaveControllerProvider, (_, next) {
      if (next case AsyncError(:final Failure error)) {
        showErrorBottomSheet(context, error);
      }
    });
    final photo = ref.watch(annotationPhotoProvider(media.path));
    final isSaving = ref.watch(annotationSaveControllerProvider).isLoading;
    final hasStrokes = ref.watch(
      annotationStrokesProvider.select((strokes) => strokes.isNotEmpty),
    );
    final loaded = photo.value;
    return Scaffold(
      appBar: AppTopBar(
        title: t.title,
        actions: [
          AppButton(
            label: t.done,
            variant: AppButtonVariant.text,
            size: AppButtonSize.small,
            onPressed: loaded == null || !hasStrokes || isSaving
                ? null
                : () => _save(context, ref, media, loaded),
          ),
        ],
      ),
      body: SafeArea(
        child: switch (photo) {
          AsyncData(:final value) => Column(
            children: [
              Padding(
                padding: EdgeInsets.all(theme.spacing.spacingXs),
                child: Text(t.hint, style: theme.textStyles.b3),
              ),
              Expanded(
                child: Center(child: AnnotationCanvas(photo: value)),
              ),
              const AnnotationToolbar(),
            ],
          ),
          AsyncError() => Center(
            child: Text(context.t.spotEditor.photos.unreadable),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}
