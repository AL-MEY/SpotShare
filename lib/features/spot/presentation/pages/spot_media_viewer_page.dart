import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/status_bar_style.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_gallery_viewer.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_media_viewer_status.dart';

class SpotMediaViewerPage extends ConsumerWidget {
  const SpotMediaViewerPage({
    super.key,
    required this.spotId,
    required this.initialIndex,
    this.fromReviews = false,
  });

  final String spotId;
  final int initialIndex;
  final bool fromReviews;

  static Color backgroundOf(BuildContext context) =>
      context.appTheme.colors.mediaBackground;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(spotGalleryProvider(spotId));
    return StatusBarStyle.light(
      child: Scaffold(
        backgroundColor: backgroundOf(context),
        body: switch (state) {
          AsyncData(:final value) when value.isNotEmpty => SpotGalleryViewer(
            spotId: spotId,
            items: value,
            initialIndex: initialIndex,
            fromReviews: fromReviews,
          ),
          AsyncData() => SpotMediaViewerStatus(
            spotId: spotId,
            failure: const NotFoundFailure(),
          ),
          AsyncError(:final error) => SpotMediaViewerStatus(
            spotId: spotId,
            failure: asFailure(error),
          ),
          _ => SpotMediaViewerStatus(spotId: spotId, failure: null),
        },
      ),
    );
  }
}
