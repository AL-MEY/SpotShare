import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_gallery_item.dart';
import 'package:spotshare/features/spot/presentation/widgets/gallery_author_row.dart';
import 'package:spotshare/features/spot/presentation/widgets/gallery_thumbnail_strip.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_media_pager.dart';
import 'package:spotshare/features/spot/presentation/widgets/viewer_top_bar.dart';

class SpotGalleryViewer extends StatefulWidget {
  const SpotGalleryViewer({
    super.key,
    required this.spotId,
    required this.items,
    required this.initialIndex,
    required this.fromReviews,
  });

  final String spotId;
  final List<SpotGalleryItem> items;
  final int initialIndex;
  final bool fromReviews;

  @override
  State<SpotGalleryViewer> createState() => _SpotGalleryViewerState();
}

class _SpotGalleryViewerState extends State<SpotGalleryViewer> {
  late int _current = widget.initialIndex.clamp(0, widget.items.length - 1);
  late final PageController _controller = PageController(initialPage: _current);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _close() => context.canPop()
      ? context.pop()
      : context.go(AppRoutes.spotDetail(widget.spotId));

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final items = widget.items;
    final current = _current.clamp(0, items.length - 1);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: theme.spacing.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: theme.spacing.spacingM,
          children: [
            ViewerTopBar(
              spotId: widget.spotId,
              current: current,
              total: items.length,
            ),
            Expanded(
              child: SpotMediaPager(
                spotId: widget.spotId,
                items: items,
                controller: _controller,
                current: current,
                onPageChanged: (i) {
                  AppHaptics.selection();
                  setState(() => _current = i);
                },
                onDismiss: _close,
              ),
            ),
            GalleryAuthorRow(
              spotId: widget.spotId,
              item: items[current],
              fromReviews: widget.fromReviews,
            ),
            if (items.length > 1)
              GalleryThumbnailStrip(
                items: items,
                current: current,
                onSelected: _controller.jumpToPage,
              ),
          ],
        ),
      ),
    );
  }
}
