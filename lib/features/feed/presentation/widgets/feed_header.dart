import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/location_picker.dart';
import 'package:spotshare/core/widgets/offline_banner.dart';
import 'package:spotshare/features/feed/domain/entities/feed_tab.dart';
import 'package:spotshare/features/feed/presentation/providers/feed_providers.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_category_chips.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_tab_switch.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_zone_chip.dart';

// Haut du feed : onglets, filtres de catégorie et, sur « À proximité », la zone choisie.
class FeedHeader extends ConsumerWidget {
  const FeedHeader({super.key, required this.locationPicker});

  final LocationPickerBuilder locationPicker;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.appTheme.spacing;
    final online = ref.watch(isOnlineNowProvider);
    final nearby = ref.watch(
      feedTabProvider.select((tab) => tab == FeedTab.nearby),
    );
    return Padding(
      padding: EdgeInsets.only(top: spacing.spacingS),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: spacing.spacingS,
        children: [
          const FeedTabSwitch(),
          const FeedCategoryChips(),
          if (!online) const OfflineBanner(),
          AnimatedSwitcher(
            duration: Durations.medium2,
            child: nearby
                ? FeedZoneChip(locationPicker: locationPicker)
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
