import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/external_map_urls.dart';
import 'package:spotshare/features/spot/presentation/widgets/open_external_url.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_address_row.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_card.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_pill_button.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_travel_rows.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotPlaceCard extends ConsumerWidget {
  const SpotPlaceCard({super.key, required this.spot});

  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = context.t.spot.place;
    final padding = EdgeInsets.symmetric(horizontal: theme.spacing.spacingXs);
    return SpotCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: theme.spacing.spacingS,
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: padding.copyWith(top: theme.spacing.spacingXs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: theme.spacing.spacingXs,
                children: [
                  Text(t.title, style: theme.textStyles.h2),
                  SpotAddressRow(address: spot.address),
                  SpotTravelRows(spotId: spot.id),
                ],
              ),
            ),
          ),
          Padding(
            padding: padding,
            child: SpotPillButton(
              label: t.openInMaps,
              onPressed: () => openExternalUrl(
                context,
                ref,
                placeUrl(
                  spot.location,
                  label: spot.title,
                  apple: usesAppleMaps(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
