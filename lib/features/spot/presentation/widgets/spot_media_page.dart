import 'package:flutter/material.dart';
import 'package:spotshare/core/router/spot_media_transition.dart';
import 'package:spotshare/features/spot/domain/entities/spot_media.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_gallery_item.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_video_player.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_video_poster.dart';
import 'package:spotshare/features/spot/presentation/widgets/zoomable_photo.dart';

class SpotMediaPage extends StatelessWidget {
  const SpotMediaPage({
    super.key,
    required this.spotId,
    required this.index,
    required this.item,
    required this.isActive,
    required this.onZoomChanged,
  });

  final String spotId;
  final int index;
  final SpotGalleryItem item;
  final bool isActive;
  final ValueChanged<bool> onZoomChanged;

  @override
  Widget build(BuildContext context) {
    final media = item.media;
    final child = switch (media) {
      SpotPhoto(:final url) => ZoomablePhoto(
        url: url,
        onZoomChanged: onZoomChanged,
      ),
      final SpotVideo video => SpotVideoPlayer(
        video: video,
        isActive: isActive,
      ),
    };
    if (item.isFromReview) return child;
    return Hero(
      tag: spotMediaHeroTag(spotId, index),
      flightShuttleBuilder: switch (media) {
        final SpotVideo video => (_, _, _, _, _) => SpotVideoPoster(
          video: video,
        ),
        SpotPhoto() => null,
      },
      child: child,
    );
  }
}
