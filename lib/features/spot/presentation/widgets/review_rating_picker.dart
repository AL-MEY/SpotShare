import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/rating.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ReviewRatingPicker extends ConsumerWidget {
  const ReviewRatingPicker({super.key, required this.spotId});

  final String spotId;

  String _label(Translations t, int rating) {
    final labels = t.spot.composer.ratingLabels;
    return switch (rating) {
      1 => labels.poor,
      2 => labels.meh,
      3 => labels.okay,
      4 => labels.good,
      5 => labels.excellent,
      _ => t.spot.composer.ratingHint,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = context.t;
    final rating = ref.watch(
      reviewDraftProvider(spotId).select((d) => d.rating),
    );
    final sending = ref.watch(saveReviewControllerProvider).isLoading;
    final notifier = ref.read(reviewDraftProvider(spotId).notifier);
    return Column(
      spacing: theme.spacing.spacing2xs,
      children: [
        Text(t.spot.composer.ratingQuestion, style: theme.textStyles.l1),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var n = Rating.min; n <= Rating.max; n++)
              IconButton(
                tooltip: t.spot.rateTooltip(n: n),
                isSelected: n <= rating,
                iconSize: theme.spacing.spacing3xl - theme.spacing.spacing2xs,
                color: theme.colors.accent,
                onPressed: sending
                    ? null
                    : () {
                        AppHaptics.selection();
                        notifier.setRating(n);
                      },
                icon: AnimatedScale(
                  scale: n <= rating ? 1 : 0.85,
                  duration: Durations.short4,
                  curve: Curves.easeOutBack,
                  child: Icon(
                    n <= rating
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                  ),
                ),
              ),
          ],
        ),
        Text(
          _label(t, rating),
          style: theme.textStyles.l1.copyWith(
            color: theme.colors.foregroundMuted,
          ),
        ),
      ],
    );
  }
}
