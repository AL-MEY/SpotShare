import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_card.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_cover_photo.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_description.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_overview_meta.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_rating_line.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_tags.dart';

class SpotOverviewCard extends StatelessWidget {
  const SpotOverviewCard({super.key, required this.spot});

  static const _collapsedLines = 3;

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final spacing = theme.spacing;
    return SpotCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing.spacingS,
        children: [
          SpotCoverPhoto(spot: spot),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: spacing.spacingXs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: spacing.spacingXs,
                children: [
                  SpotOverviewMeta(spot: spot),
                  Text(spot.title, style: theme.textStyles.h2),
                  SpotRatingLine(spotId: spot.id, authorId: spot.authorId),
                  if (spot.description.trim().isNotEmpty)
                    SpotDescription(
                      text: spot.description,
                      collapsedLines: _collapsedLines,
                    ),
                  if (spot.tags.isNotEmpty) SpotTags(tags: spot.tags),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
