import 'package:flutter/material.dart';
import 'package:spotshare/core/router/spot_media_transition.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_media.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_video_player.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_video_poster.dart';
import 'package:spotshare/features/spot/presentation/widgets/zoomable_photo.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotMediaPager extends StatefulWidget {
  const SpotMediaPager({
    super.key,
    required this.spot,
    required this.initialIndex,
  });

  final Spot spot;
  final int initialIndex;

  @override
  State<SpotMediaPager> createState() => _SpotMediaPagerState();
}

class _SpotMediaPagerState extends State<SpotMediaPager> {
  late final int _initial = widget.initialIndex.clamp(
    0,
    widget.spot.media.length - 1,
  );
  late final PageController _controller = PageController(initialPage: _initial);
  late int _current = _initial;
  // Photo zoomée : le pager est bloqué, le glissement déplace la photo.
  bool _zoomed = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final media = widget.spot.media;
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _controller,
          physics: _zoomed ? const NeverScrollableScrollPhysics() : null,
          itemCount: media.length,
          onPageChanged: (i) => setState(() => _current = i),
          itemBuilder: (context, i) => Hero(
            tag: spotMediaHeroTag(widget.spot.id, i),
            // Une vidéo vole sous forme d'affiche : ni icône play, ni spinner en vol.
            flightShuttleBuilder: switch (media[i]) {
              final SpotVideo video => (_, _, _, _, _) => SpotVideoPoster(
                video: video,
              ),
              SpotPhoto() => null,
            },
            child: switch (media[i]) {
              SpotPhoto(:final url) => ZoomablePhoto(
                url: url,
                onZoomChanged: (zoomed) => setState(() => _zoomed = zoomed),
              ),
              final SpotVideo video => SpotVideoPlayer(
                video: video,
                isActive: i == _current,
              ),
            },
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: theme.spacing.spacingL,
          child: SafeArea(
            child: Center(
              child: Text(
                context.t.spot.media.position(
                  current: _current + 1,
                  total: media.length,
                ),
                style: theme.textStyles.b2.copyWith(
                  color: theme.colors.onInverse,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
