import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/add_review_photo_button.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ReviewComposerBottomBar extends ConsumerWidget {
  const ReviewComposerBottomBar({
    super.key,
    required this.spotId,
    required this.isUpdate,
    required this.onPublish,
  });

  final String spotId;
  final bool isUpdate;
  final VoidCallback? onPublish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = context.t.spot.composer;
    final hasRating = ref.watch(
      reviewDraftProvider(spotId).select((d) => d.hasRating),
    );
    final sending = ref.watch(saveReviewControllerProvider).isLoading;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.surface,
        border: Border(top: BorderSide(color: theme.colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            theme.spacing.spacingL,
            theme.spacing.spacingS,
            theme.spacing.spacingL,
            theme.spacing.spacingM,
          ),
          child: Row(
            spacing: theme.spacing.spacingS,
            children: [
              AddReviewPhotoButton(spotId: spotId),
              Expanded(
                child: AppButton(
                  label: isUpdate ? t.update : t.publish,
                  isLoading: sending,
                  onPressed: hasRating ? onPublish : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
