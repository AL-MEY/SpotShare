import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/photo_source_button.dart';
import 'package:spotshare/i18n/strings.g.dart';

class PhotoSourceButtons extends ConsumerWidget {
  const PhotoSourceButtons({required this.spotId, super.key});

  final String? spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.spotEditor.photos;
    final canAdd = ref.watch(
      spotDraftProvider(spotId)
          .select((draft) => draft.media.length < Spot.maxMedia),
    );
    final draft = ref.read(spotDraftProvider(spotId).notifier);
    return Row(
      spacing: context.appTheme.spacing.spacingS,
      children: [
        Expanded(
          child: PhotoSourceButton(
            icon: Icons.photo_camera_outlined,
            label: t.camera,
            onPressed: canAdd
                ? () => draft.pickPhotos(ImageSource.camera)
                : null,
          ),
        ),
        Expanded(
          child: PhotoSourceButton(
            icon: Icons.photo_library_outlined,
            label: t.gallery,
            onPressed: canAdd
                ? () => draft.pickPhotos(ImageSource.gallery)
                : null,
          ),
        ),
      ],
    );
  }
}
