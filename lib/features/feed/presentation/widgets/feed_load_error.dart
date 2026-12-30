import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_message.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/app_message.dart';
import 'package:spotshare/core/widgets/location_picker.dart';
import 'package:spotshare/features/feed/domain/entities/feed_tab.dart';
import 'package:spotshare/features/feed/presentation/providers/feed_providers.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_zone_sheet.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Flux en erreur : « Réessayer », et sans position, la possibilité de choisir un point sur la carte.
class FeedLoadError extends ConsumerWidget {
  const FeedLoadError({
    super.key,
    required this.failure,
    required this.locationPicker,
  });

  final Failure failure;
  final LocationPickerBuilder locationPicker;

  void _choosePlace(BuildContext context, WidgetRef ref) {
    ref.read(feedZoneProvider.notifier).choosePlace(defaultMapCenter);
    showFeedZoneSheet(context, locationPicker: locationPicker);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final noPosition = switch (failure) {
      LocationDeniedFailure() || LocationUnavailableFailure() => true,
      _ => false,
    };
    final notLoaded = switch (ref.watch(feedTabProvider)) {
      FeedTab.forYou => t.errors.notLoaded.spots,
      FeedTab.nearby => t.errors.notLoaded.area,
    };
    return AppMessage(
      onMedia: true,
      icon: noPosition ? Icons.location_off_rounded : Icons.cloud_off_rounded,
      title: failure.title(t),
      message: failure.loadMessage(t, notLoaded: notLoaded),
      actions: [
        AppButton(
          label: t.errors.retry,
          variant: noPosition
              ? AppButtonVariant.outlined
              : AppButtonVariant.filled,
          onPressed: () => retryFeed(ref),
        ),
        if (noPosition)
          AppButton(
            label: t.feed.choosePlace,
            onPressed: () => _choosePlace(context, ref),
          ),
      ],
    );
  }
}
