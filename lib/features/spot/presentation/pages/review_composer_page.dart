import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_message.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/status_bar_style.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_composer_form.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_composer_header.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_detail_dismissible.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_sheet.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ReviewComposerPage extends ConsumerWidget {
  const ReviewComposerPage({super.key, required this.spotId});

  final String spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final spot = ref.watch(spotContentProvider(spotId));
    final myReview = ref.watch(myReviewProvider(spotId));
    final error = spot.error ?? myReview.error;
    final value = spot.value;
    final Widget content = switch (error) {
      final Object error => Padding(
        padding: EdgeInsets.all(theme.spacing.spacingL),
        child: Text(
          asFailure(error).message(context.t),
          style: theme.textStyles.b1,
        ),
      ),
      null when value == null || !myReview.hasValue => const Center(
        child: CircularProgressIndicator(),
      ),
      null => ReviewComposerForm(spot: value, initial: myReview.value),
    };
    return StatusBarStyle.light(
      child: Scaffold(
        backgroundColor: theme.colors.scrim,
        body: SpotDetailDismissible(
          // Sans rebond : il décollerait la feuille du bas de l'écran.
          returnCurve: Curves.easeOutCubic,
          child: SpotSheet(
            topGap: theme.spacing.spacingM,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ReviewComposerHeader(spotId: spotId),
                Expanded(child: content),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
