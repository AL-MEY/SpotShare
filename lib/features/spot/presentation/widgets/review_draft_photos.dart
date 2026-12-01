import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_draft_photo_tile.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ReviewDraftPhotos extends ConsumerWidget {
  const ReviewDraftPhotos({super.key, required this.spotId});

  final String spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final photos = ref.watch(
      reviewDraftProvider(spotId).select((d) => d.photos),
    );
    if (photos.isEmpty) return const SizedBox.shrink();
    final notifier = ref.read(reviewDraftProvider(spotId).notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: theme.spacing.spacingXs,
      children: [
        Text(context.t.spot.composer.photos, style: theme.textStyles.l1),
        Wrap(
          spacing: theme.spacing.spacingXs,
          runSpacing: theme.spacing.spacingXs,
          children: [
            for (final photo in photos)
              ReviewDraftPhotoTile(
                photo: photo,
                onRemove: () => notifier.removePhoto(photo),
              ),
          ],
        ),
      ],
    );
  }
}
