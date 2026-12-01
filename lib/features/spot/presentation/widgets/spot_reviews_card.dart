import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/latest_review_preview.dart';
import 'package:spotshare/features/spot/presentation/widgets/rating_overview.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_card.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_reviews_card_actions.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotReviewsCard extends ConsumerWidget {
  const SpotReviewsCard({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final hasReviews = ref.watch(
      spotProvider(spot.id).select((s) => (s.value?.ratingCount ?? 0) > 0),
    );
    return SpotCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: theme.spacing.spacingS,
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                theme.spacing.spacingXs,
                theme.spacing.spacingXs,
                theme.spacing.spacingXs,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: theme.spacing.spacingS,
                children: [
                  Text(
                    context.t.spot.sections.reviews,
                    style: theme.textStyles.h2,
                  ),
                  if (hasReviews) ...[
                    RatingOverview(spotId: spot.id),
                    Divider(
                      height: theme.stroke.strokeS,
                      color: theme.colors.border,
                    ),
                  ],
                  LatestReviewPreview(
                    spotId: spot.id,
                    spotAuthorId: spot.authorId,
                  ),
                ],
              ),
            ),
          ),
          SpotReviewsCardActions(spotId: spot.id, spotAuthorId: spot.authorId),
        ],
      ),
    );
  }
}
