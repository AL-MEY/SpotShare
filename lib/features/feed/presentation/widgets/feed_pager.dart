import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/error_bottom_sheet.dart';
import 'package:spotshare/core/widgets/location_picker.dart';
import 'package:spotshare/features/feed/presentation/providers/feed_providers.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_empty_message.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_load_error.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_spots_page_view.dart';

// Contenu du feed selon l'état du flux : chargement, erreur, vide ou les spots.
class FeedPager extends ConsumerWidget {
  const FeedPager({super.key, required this.locationPicker});

  final LocationPickerBuilder locationPicker;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Un seul écouteur pour tout le feed : l'erreur d'un favori s'affiche une fois.
    ref.listen(feedFavoriteControllerProvider, (_, next) {
      if (next case AsyncError(:final Failure error)) {
        showErrorBottomSheet(context, error);
      }
    });
    // Un nouveau flux (onglet, filtre, zone) repart de la première carte.
    final source = (
      ref.watch(feedTabProvider),
      ref.watch(feedCategoryProvider),
      ref.watch(feedZoneProvider),
    );
    final ids = ref.watch(feedSpotIdsProvider);
    return AnimatedSwitcher(
      duration: Durations.medium2,
      // Pendant un rechargement (nouvelle zone), l'ancien flux reste affiché.
      child: ids.when(
        skipLoadingOnReload: true,
        data: (spotIds) => spotIds.ids.isEmpty
            ? const FeedEmptyMessage()
            : FeedSpotsPageView(key: ValueKey(source), spotIds: spotIds.ids),
        error: (error, _) => FeedLoadError(
          failure: asFailure(error),
          locationPicker: locationPicker,
        ),
        loading: () => Center(
          child: CircularProgressIndicator(
            color: context.appTheme.colors.onMedia,
          ),
        ),
      ),
    );
  }
}
