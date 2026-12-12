import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/map/presentation/widgets/spot_card.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

class SpotCarousel extends ConsumerStatefulWidget {
  const SpotCarousel({super.key, required this.spots});

  final List<Spot> spots;

  @override
  ConsumerState<SpotCarousel> createState() => _SpotCarouselState();
}

class _SpotCarouselState extends ConsumerState<SpotCarousel> {
  PageController? _controller;
  bool _dragged = false;

  PageController _controllerFor(double viewportWidth, double gap) {
    final fraction = math.min(1.0, (SpotCard.width + gap) / viewportWidth);
    final old = _controller;
    if (old != null && old.viewportFraction == fraction) return old;
    final controller = PageController(
      viewportFraction: fraction,
      initialPage: _selectedIndex() ?? 0,
    );
    _controller = controller;
    if (old != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
    return controller;
  }

  @override
  void didUpdateWidget(SpotCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.spots, widget.spots)) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _showSelected(animate: false),
      );
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  int? _selectedIndex() {
    final selectedId = ref.read(selectedSpotIdProvider);
    final index = widget.spots.indexWhere((spot) => spot.id == selectedId);
    return index < 0 ? null : index;
  }

  void _showSelected({required bool animate}) {
    final controller = _controller;
    final index = _selectedIndex();
    if (!mounted || controller == null || !controller.hasClients) return;
    if (index == null || controller.page?.round() == index) return;
    if (animate) {
      controller.animateToPage(
        index,
        duration: Durations.medium4,
        curve: Curves.easeOutCubic,
      );
    } else {
      controller.jumpToPage(index);
    }
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification is ScrollStartNotification) {
      _dragged = notification.dragDetails != null;
    } else if (notification is ScrollEndNotification && _dragged) {
      _dragged = false;
      _selectCurrentPage();
    }
    return false;
  }

  void _selectCurrentPage() {
    final page = _controller?.page?.round();
    if (page == null || page >= widget.spots.length) return;
    final spot = widget.spots[page];
    if (ref.read(selectedSpotIdProvider) == spot.id) return;
    AppHaptics.selection();
    ref.read(selectedSpotIdProvider.notifier).select(spot.id);
    ref.read(mapCameraProvider)?.moveTo(spot.location);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(selectedSpotIdProvider, (_, _) => _showSelected(animate: true));
    final spacing = context.appTheme.spacing;
    return SizedBox(
      height: SpotCard.height,
      child: Padding(
        padding: EdgeInsets.only(left: spacing.spacingL - spacing.spacingS),
        child: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: LayoutBuilder(
            builder: (context, constraints) => PageView.builder(
              controller: _controllerFor(
                constraints.maxWidth,
                spacing.spacingS,
              ),
              padEnds: false,
              clipBehavior: Clip.none,
              itemCount: widget.spots.length,
              itemBuilder: (context, index) {
                final spot = widget.spots[index];
                return Padding(
                  padding: EdgeInsets.only(left: spacing.spacingS),
                  child: SpotCard(key: ValueKey(spot.id), spot: spot),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
