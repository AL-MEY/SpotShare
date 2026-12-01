import 'package:flutter/material.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_message.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_card.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_cards_carousel.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotLoadError extends StatelessWidget {
  const SpotLoadError({
    super.key,
    required this.failure,
    required this.onRetry,
  });

  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final theme = context.appTheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: SpotCardsCarousel.cardWidth,
        ),
        child: SpotCard(
          child: Padding(
            padding: EdgeInsets.all(theme.spacing.spacingM),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: theme.spacing.spacingS,
              children: [
                Text(failure.title(t), style: theme.textStyles.h3),
                Text(
                  failure.message(t),
                  textAlign: TextAlign.center,
                  style: theme.textStyles.b2.copyWith(
                    color: theme.colors.foregroundMuted,
                  ),
                ),
                AppButton(label: t.errors.retry, onPressed: onRetry),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
