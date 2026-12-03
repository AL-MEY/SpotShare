import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/domain/entities/map_marker.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Groupe de spots : le toucher zoome dessus jusqu'à les séparer.
class ClusterPin extends ConsumerWidget {
  const ClusterPin({super.key, required this.cluster});

  static const size = Size.square(48);
  static const _zoomStep = 1.5;

  final ClusterMarker cluster;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final count = cluster.spots.length;
    return Semantics(
      button: true,
      label: context.t.map.cluster(n: count),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          ref
              .read(mapCameraProvider)
              ?.moveTo(
                cluster.position,
                zoom: ref.read(mapZoomProvider) + _zoomStep,
              );
        },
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
