import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/domain/entities/map_marker.dart';
import 'package:spotshare/features/map/domain/usecases/choose_cluster_tap.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/map/presentation/widgets/place_spots_sheet.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Groupe de spots : le toucher zoome dessus jusqu'à les séparer. Quand zoomer ne les
// séparerait pas (même endroit, ou déjà au niveau de la rue), il ouvre leur liste.
class ClusterPin extends ConsumerWidget {
  const ClusterPin({super.key, required this.cluster});

  static const size = Size.square(48);
  static const _zoomStep = 1.5;

  final ClusterMarker cluster;

  Future<void> _onTap(BuildContext context, WidgetRef ref) async {
    unawaited(HapticFeedback.selectionClick());
    final nextZoom = ref.read(mapZoomProvider) + _zoomStep;
    switch (ref.read(chooseClusterTapProvider)(cluster, nextZoom: nextZoom)) {
      case ClusterTap.zoomIn:
        ref.read(mapCameraProvider)?.moveTo(cluster.position, zoom: nextZoom);
      case ClusterTap.showList:
        // Lu avant d'attendre : le marqueur peut être reconstruit pendant que la
        // liste est ouverte (un compteur qui change), le routeur, lui, reste.
        final router = GoRouter.of(context);
        final spot = await showPlaceSpotsSheet(context, cluster);
        if (spot == null) return;
        await router.push(AppRoutes.spotDetail(spot.id), extra: spot);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final count = cluster.spots.length;
    return Semantics(
      button: true,
      label: context.t.map.cluster(n: count),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _onTap(context, ref),
        child: Padding(
          padding: EdgeInsets.all(theme.spacing.spacing2xs),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colors.action,
              shape: BoxShape.circle,
              border: Border.all(
                color: theme.colors.background,
                width: theme.stroke.strokeL,
              ),
              boxShadow: theme.shadows.float,
            ),
            child: Center(
              child: ExcludeSemantics(
                child: Text(
                  '$count',
                  style: theme.textStyles.l1.copyWith(
                    color: theme.colors.onAction,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
