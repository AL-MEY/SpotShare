import 'package:flutter/material.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_message.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/app_card.dart';
import 'package:spotshare/core/widgets/app_message.dart';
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
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: SpotCardsCarousel.cardWidth,
        ),
        child: AppCard(
          child: AppMessage(
            title: failure.title(t),
            message: failure.message(t),
            actions: [
              if (failure is! NotFoundFailure)
                AppButton(label: t.errors.retry, onPressed: onRetry),
            ],
          ),
        ),
      ),
    );
  }
}
