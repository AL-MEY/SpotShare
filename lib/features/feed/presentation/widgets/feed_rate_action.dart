import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/format/one_decimal.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_action_button.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Étoile et note moyenne : ouvre le formulaire d'avis par-dessus le feed.
class FeedRateAction extends StatelessWidget {
  const FeedRateAction({super.key, required this.spot});

  final Spot spot;

  Future<void> _rate(BuildContext context) async {
    unawaited(HapticFeedback.selectionClick());
    final messenger = ScaffoldMessenger.of(context);
    final message = context.t.spot.reviews.published;
    // Le formulaire renvoie true une fois l'avis publié.
    final published = await context.push<bool>(
      AppRoutes.spotReviewCompose(spot.id),
    );
    if (published ?? false) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return FeedActionButton(
      tooltip: t.feed.actions.rate,
      label: spot.ratingCount == 0
          ? t.feed.actions.rate
          : formatOneDecimal(t, spot.averageRating),
      iconColor: context.appTheme.colors.accent,
      icon: const Icon(Icons.star_rounded),
      onPressed: () => _rate(context),
    );
  }
}
