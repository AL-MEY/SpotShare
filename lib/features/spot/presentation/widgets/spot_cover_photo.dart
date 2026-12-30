import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/router/spot_media_transition.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_media_count_badge.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_media_thumbnail.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotCoverPhoto extends ConsumerWidget {
  const SpotCoverPhoto({super.key, required this.spot});

  static const height = 150.0;

  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final radius = BorderRadius.circular(theme.radius.rM);
    final media = spot.media;
    if (media.isEmpty) {
      return Container(
        height: height,
        decoration: BoxDecoration(
          color: theme.colors.surfaceMuted,
          borderRadius: radius,
        ),
        child: Icon(
          Icons.image_not_supported_outlined,
          size: theme.spacing.spacing3xl,
          color: theme.colors.foregroundMuted,
        ),
      );
    }
    final count =
        ref.watch(
          spotGalleryProvider(spot.id).select((g) => g.value?.length),
        ) ??
        media.length;
    return Semantics(
      button: true,
      label: context.t.spot.overview.openPhotos,
      child: GestureDetector(
        onTap: AppHaptics.withTap(
          () => context.push(AppRoutes.spotMedia(spot.id, 0)),
        ),
        child: SizedBox(
          height: height,
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(
              fit: StackFit.expand,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) => Hero(
                    tag: spotMediaHeroTag(spot.id, 0),
                    child: SpotMediaThumbnail(
                      media: media.first,
                      width: constraints.maxWidth,
                    ),
                  ),
                ),
                Positioned(
                  left: theme.spacing.spacingXs,
                  bottom: theme.spacing.spacingXs,
                  child: SpotMediaCountBadge(count: count),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
