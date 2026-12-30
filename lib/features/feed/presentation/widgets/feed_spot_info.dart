import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_spot_author.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_spot_description.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_spot_headline.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Bas de la carte : auteur, catégorie, distance, titre, note et description.
// Un tap sur l'auteur ouvre son profil.
// Un tap sur le haut appelle [onOpenSpot] ; un tap sur la description la déplie.
class FeedSpotInfo extends StatelessWidget {
  const FeedSpotInfo({super.key, required this.spot, required this.onOpenSpot});

  final Spot spot;
  final VoidCallback onOpenSpot;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: context.appTheme.spacing.spacingXs,
      children: [
        FeedSpotAuthor(authorId: spot.authorId),
        Semantics(
          button: true,
          label: context.t.feed.actions.openSpot(title: spot.title),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: AppHaptics.withTap(onOpenSpot),
            child: FeedSpotHeadline(spot: spot),
          ),
        ),
        if (spot.description.trim().isNotEmpty) FeedSpotDescription(spot: spot),
      ],
    );
  }
}
