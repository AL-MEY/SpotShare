import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_preview_details.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_preview_photo.dart';

class SpotPreviewCard extends ConsumerWidget {
  const SpotPreviewCard({
    required this.spotId,
    required this.titleController,
    super.key,
  });

  static const height = 116.0;

  final String? spotId;
  final TextEditingController titleController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final cover = ref.watch(
      spotDraftProvider(spotId).select((draft) => draft.media.firstOrNull),
    );
    return Container(
      height: height,
      padding: EdgeInsets.all(theme.spacing.spacingXs),
      decoration: BoxDecoration(
        color: theme.colors.surface,
        borderRadius: BorderRadius.circular(theme.radius.rM),
        border: Border.all(
          color: theme.colors.action,
          width: theme.stroke.strokeM,
        ),
        boxShadow: theme.shadows.float,
      ),
      child: Row(
        spacing: theme.spacing.spacingS,
        children: [
          SpotPreviewPhoto(media: cover),
          Expanded(
            child: SpotPreviewDetails(
              spotId: spotId,
              titleController: titleController,
            ),
          ),
        ],
      ),
    );
  }
}
