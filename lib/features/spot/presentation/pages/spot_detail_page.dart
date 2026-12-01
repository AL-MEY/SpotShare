import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/widgets/status_bar_style.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_back_button.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_detail_layout.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_detail_skeleton.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_load_error.dart';

// Fabrique les actions affichées en haut de la fiche (modifier, supprimer…) pour un spot donné.
typedef SpotActionsBuilder = Widget Function(BuildContext context, Spot spot);

class SpotDetailPage extends ConsumerWidget {
  const SpotDetailPage({
    super.key,
    required this.spotId,
    this.initialSpot,
    this.actionsBuilder,
  });

  final String spotId;
  final Spot? initialSpot;
  // Fourni par le routeur : la fiche affiche ces actions sans connaître la feature qui les apporte.
  final SpotActionsBuilder? actionsBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(spotContentProvider(spotId));
    final initial = initialSpot;
    final Widget body = switch (state) {
      AsyncError(:final error) => SpotLoadError(
        failure: asFailure(error),
        onRetry: () => ref.invalidate(spotProvider(spotId)),
      ),
      AsyncData(:final value) => SpotDetailLayout(
        spot: value,
        actions: actionsBuilder?.call(context, value),
      ),
      // Le spot de la liste s'affiche dès la 1re frame : la transition Hero a sa cible.
      _ when initial != null => SpotDetailLayout(
        spot: withoutServerFields(initial),
      ),
      // Lien direct sans spot transmis : squelette.
      _ => const SpotDetailSkeleton(),
    };
    // Photo en haut de la fiche. Sans fiche, l'AppBar impose le style du thème.
    return StatusBarStyle.light(
      child: Scaffold(
        // Retour seulement hors fiche : la fiche a sa propre barre.
        appBar: body is SpotDetailLayout
            ? null
            : AppBar(
                backgroundColor: Colors.transparent,
                leading: const SpotBackButton(),
              ),
        body: AnimatedSwitcher(duration: kThemeAnimationDuration, child: body),
      ),
    );
  }
}
