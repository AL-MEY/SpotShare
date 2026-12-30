import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/error_bottom_sheet.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/domain/entities/rating.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_review.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/delete_my_review_button.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_composer_bottom_bar.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_draft_photos.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_highlight_picker.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_rating_picker.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_spot_recap.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_text_field.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ReviewComposerForm extends ConsumerStatefulWidget {
  const ReviewComposerForm({super.key, required this.spot, this.initial});

  final Spot spot;
  final SpotReview? initial;

  @override
  ConsumerState<ReviewComposerForm> createState() => _ReviewComposerFormState();
}

class _ReviewComposerFormState extends ConsumerState<ReviewComposerForm> {
  late final _controller = TextEditingController(text: widget.initial?.text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _publish(String userId) {
    final spotId = widget.spot.id;
    final draft = ref.read(reviewDraftProvider(spotId));
    if (!draft.hasRating) return;
    final text = _controller.text.trim();
    final initial = widget.initial;
    if (initial != null && draft.matches(initial, text)) {
      _close(false);
      return;
    }
    ref
        .read(saveReviewControllerProvider.notifier)
        .submit(
          () => ref.read(saveReviewProvider)(
            spotId: spotId,
            userId: userId,
            rating: Rating(draft.rating),
            text: text,
            isNew: initial == null,
            highlights: draft.highlights,
            photos: draft.photos,
          ),
        );
  }

  void _onDone(
    bool published,
    AsyncValue<void>? previous,
    AsyncValue<void> next,
  ) {
    if (next case AsyncError(:final Failure error)) {
      showErrorBottomSheet(context, error);
    } else if (next is AsyncData && (previous?.isLoading ?? false)) {
      _close(published);
    }
  }

  void _close(bool published) => context.canPop()
      ? context.pop(published)
      : context.go(AppRoutes.spotReviews(widget.spot.id));

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final spot = widget.spot;
    final userId = ref.watch(currentUserIdProvider);
    final t = context.t.spot.reviews.offline;
    final online = ref.watch(isOnlineNowProvider);
    final photosBlocked =
        !online &&
        ref.watch(reviewDraftProvider(spot.id).select((d) => d.hasNewPhotos));
    ref.listen(saveReviewControllerProvider, (p, n) => _onDone(true, p, n));
    ref.listen(deleteReviewControllerProvider, (p, n) => _onDone(false, p, n));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(theme.spacing.spacingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: theme.spacing.spacingL,
              children: [
                ReviewSpotRecap(spot: spot),
                ReviewRatingPicker(spotId: spot.id),
                ReviewHighlightPicker(spot: spot),
                ReviewTextField(controller: _controller),
                ReviewDraftPhotos(spotId: spot.id),
                if (!online)
                  Text(
                    photosBlocked ? t.photosBlocked : t.reviewLater,
                    style: theme.textStyles.b2,
                  ),
                if (widget.initial != null && userId != null)
                  DeleteMyReviewButton(spotId: spot.id, userId: userId),
              ],
            ),
          ),
        ),
        ReviewComposerBottomBar(
          spotId: spot.id,
          isUpdate: widget.initial != null,
          onPublish: userId == null || photosBlocked
              ? null
              : () => _publish(userId),
        ),
      ],
    );
  }
}
