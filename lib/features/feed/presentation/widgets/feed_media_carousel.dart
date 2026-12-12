import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/router/spot_media_transition.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/spot_category_ui.dart';
import 'package:spotshare/features/feed/presentation/feed_layout.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_media_dots.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_photo.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_video.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_media.dart';

// Les médias d'un spot, en carrousel horizontal plein écran.
// [active] : la carte est celle affichée ; seule sa vidéo visible joue.
class FeedMediaCarousel extends StatefulWidget {
  const FeedMediaCarousel({
    super.key,
    required this.spot,
    required this.active,
    this.withNavigationBar = true,
  });

  final Spot spot;
  final bool active;

  // Barre de navigation en bas : les points se posent au-dessus.
  final bool withNavigationBar;

  @override
  State<FeedMediaCarousel> createState() => _FeedMediaCarouselState();
}

class _FeedMediaCarouselState extends State<FeedMediaCarousel> {
  final _controller = PageController();

  // Média affiché : état purement visuel, local au carrousel.
  int _current = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _page(int index, SpotMedia media) {
    final child = switch (media) {
      SpotPhoto(:final url) => FeedPhoto(url: url),
      final SpotVideo video => FeedVideo(
        video: video,
        active: widget.active && index == _current,
      ),
    };
    // Le premier média vole jusqu'à la photo de couverture de la fiche.
    if (index != 0) return child;
    return Hero(tag: spotMediaHeroTag(widget.spot.id, 0), child: child);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final media = widget.spot.media;
    if (media.isEmpty) {
      return Center(
        child: Icon(
          widget.spot.category.icon,
          size: theme.spacing.spacing4xl,
          color: theme.colors.onMedia,
        ),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _controller,
          itemCount: media.length,
          onPageChanged: (index) {
            AppHaptics.selection();
            setState(() => _current = index);
          },
          itemBuilder: (_, index) => _page(index, media[index]),
        ),
        if (media.length > 1)
          Positioned(
            left: 0,
            right: 0,
            bottom: feedBottomInset(
              context,
              withNavigationBar: widget.withNavigationBar,
            ),
            child: FeedMediaDots(count: media.length, current: _current),
          ),
      ],
    );
  }
}
