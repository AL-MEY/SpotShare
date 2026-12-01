import 'package:flutter/material.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_gallery_item.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_media_page.dart';

class SpotMediaPager extends StatefulWidget {
  const SpotMediaPager({
    super.key,
    required this.spotId,
    required this.items,
    required this.controller,
    required this.current,
    required this.onPageChanged,
    required this.onDismiss,
  });

  static const dismissDistance = 120.0;
  static const dismissVelocity = 700.0;

  final String spotId;
  final List<SpotGalleryItem> items;
  final PageController controller;
  final int current;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onDismiss;

  @override
  State<SpotMediaPager> createState() => _SpotMediaPagerState();
}

class _SpotMediaPagerState extends State<SpotMediaPager> {
  bool _zoomed = false;
  double _dragOffset = 0;

  void _onDragEnd(DragEndDetails details) {
    final fast =
        (details.primaryVelocity ?? 0) > SpotMediaPager.dismissVelocity;
    if (_dragOffset > SpotMediaPager.dismissDistance || fast) {
      widget.onDismiss();
    } else {
      setState(() => _dragOffset = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: _zoomed
          ? null
          : (details) => setState(
              () => _dragOffset = (_dragOffset + details.delta.dy).clamp(
                0,
                double.infinity,
              ),
            ),
      onVerticalDragEnd: _zoomed ? null : _onDragEnd,
      child: Transform.translate(
        offset: Offset(0, _dragOffset),
        child: PageView.builder(
          controller: widget.controller,
          physics: _zoomed ? const NeverScrollableScrollPhysics() : null,
          itemCount: widget.items.length,
          onPageChanged: widget.onPageChanged,
          itemBuilder: (context, i) => SpotMediaPage(
            spotId: widget.spotId,
            index: i,
            item: widget.items[i],
            isActive: i == widget.current,
            onZoomChanged: (zoomed) => setState(() => _zoomed = zoomed),
          ),
        ),
      ),
    );
  }
}
