import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_action_button.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Bulle et nombre d'avis : ouvre la liste des avis (commentaires) par-dessus le feed.
class FeedReviewsAction extends StatelessWidget {
  const FeedReviewsAction({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    return FeedActionButton(
      tooltip: context.t.feed.actions.reviews,
      label: '${spot.ratingCount}',
      icon: const Icon(Icons.chat_bubble_rounded),
      onPressed: () {
        HapticFeedback.selectionClick();
        context.push(AppRoutes.spotReviews(spot.id));
      },
    );
  }
}
