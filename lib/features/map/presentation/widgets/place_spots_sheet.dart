import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_text_field.dart';
import 'package:spotshare/features/map/domain/entities/map_marker.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/map/presentation/widgets/map_message.dart';
import 'package:spotshare/features/map/presentation/widgets/place_spot_tile.dart';
import 'package:spotshare/features/map/presentation/widgets/place_spots_sort_switch.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Ouvre la liste des spots d'un même endroit. Renvoie le spot choisi, ou null si
// la liste est fermée sans choix : c'est l'appelant qui ouvre la fiche, une fois
// la feuille refermée.
Future<Spot?> showPlaceSpotsSheet(
  BuildContext context,
  ClusterMarker cluster,
) => showModalBottomSheet<Spot>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  backgroundColor: context.appTheme.colors.surface,
  builder: (_) => PlaceSpotsSheet(cluster: cluster),
);

// Les spots d'un groupe que zoomer ne séparerait pas (même adresse par exemple) :
// tri « Plus récents » / « Plus aimés », recherche au-delà de quelques spots.
class PlaceSpotsSheet extends ConsumerWidget {
  const PlaceSpotsSheet({super.key, required this.cluster});

  // À partir de ce nombre de spots, la liste propose une recherche.
  static const searchThreshold = 5;

  // La feuille ne monte pas au-delà de cette part de l'écran.
  static const _maxHeightFactor = 0.75;

  final ClusterMarker cluster;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final theme = context.appTheme;
    final spacing = theme.spacing;
    final spots = ref.watch(placeSpotsProvider(cluster));
    final total = cluster.spots.length;
    final screen = MediaQuery.sizeOf(context).height;
    return Padding(
      // Le clavier de la recherche pousse la feuille vers le haut.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: screen * _maxHeightFactor),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: spacing.spacingL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: spacing.spacingM,
                  children: [
                    Text(
                      t.map.place.title(n: total),
                      style: theme.textStyles.h3,
                    ),
                    const PlaceSpotsSortSwitch(),
                    if (total >= searchThreshold)
                      AppTextField(
                        label: t.map.place.search,
                        leadingIcon: Icons.search,
                        textInputAction: TextInputAction.search,
                        onChanged: ref
                            .read(placeSpotsQueryProvider.notifier)
                            .update,
                      ),
                  ],
                ),
              ),
              SizedBox(height: spacing.spacingM),
              Flexible(
                child: spots.isEmpty
                    ? MapMessage(icon: Icons.search_off, message: t.map.noMatch)
                    : ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.fromLTRB(
                          spacing.spacingL,
                          0,
                          spacing.spacingL,
                          spacing.spacingL,
                        ),
                        itemCount: spots.length,
                        separatorBuilder: (_, _) =>
                            SizedBox(height: spacing.spacingS),
                        itemBuilder: (_, index) => PlaceSpotTile(
                          key: ValueKey(spots[index].id),
                          spot: spots[index],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
