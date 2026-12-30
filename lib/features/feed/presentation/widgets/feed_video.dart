import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/providers/video_player_provider.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/feed/presentation/providers/feed_providers.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_photo.dart';
import 'package:spotshare/features/spot/domain/entities/spot_media.dart';
import 'package:spotshare/i18n/strings.g.dart';
import 'package:video_player/video_player.dart';

// Vidéo du feed : lecture automatique, en boucle, sans le son par défaut (comme Instagram).
//
// Le lecteur est créé dès que la carte est construite. Le PageView garde la carte
// suivante construite (allowImplicitScrolling) : sa vidéo est donc déjà chargée quand
// on y arrive, et elle est libérée dès que la carte sort de cette fenêtre.
//
// Elle ne joue que si tout est vrai : sa carte et son média sont affichés ([active]),
// aucune page ne recouvre le feed (fiche, réglage de zone) et l'app est au premier plan.
class FeedVideo extends ConsumerStatefulWidget {
  const FeedVideo({super.key, required this.video, required this.active});

  final SpotVideo video;
  final bool active;

  @override
  ConsumerState<FeedVideo> createState() => _FeedVideoState();
}

class _FeedVideoState extends ConsumerState<FeedVideo> {
  late final VideoPlayerController _controller = ref.read(
    videoControllerFactoryProvider,
  )(Uri.parse(widget.video.url));
  late final AppLifecycleListener _lifecycle;

  // États visuels du lecteur, locaux à ce widget.
  bool _failed = false;
  bool _pausedByUser = false;
  bool _appVisible = true;
  bool _routeIsCurrent = true;

  bool get _shouldPlay =>
      widget.active && _routeIsCurrent && _appVisible && !_pausedByUser;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        _appVisible = state == AppLifecycleState.resumed;
        _sync();
      },
    );
    _controller.addListener(_onValue);
    _controller
        .initialize()
        .then((_) async {
          if (!mounted) return;
          await _controller.setLooping(true);
          await _controller.setVolume(ref.read(feedMutedProvider) ? 0 : 1);
          if (!mounted) return;
          setState(() {});
          _sync();
        })
        .catchError((Object _) {
          if (mounted) setState(() => _failed = true);
        });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Une fiche ouverte par-dessus le feed met la vidéo en pause.
    _routeIsCurrent = ModalRoute.isCurrentOf(context) ?? true;
    _sync();
  }

  @override
  void didUpdateWidget(FeedVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active == widget.active) return;
    // En revenant sur la vidéo, la lecture reprend même si on l'avait mise en pause.
    if (!widget.active) _pausedByUser = false;
    _sync();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _controller
      ..removeListener(_onValue)
      ..dispose();
    super.dispose();
  }

  void _onValue() {
    if (_controller.value.hasError && !_failed && mounted) {
      setState(() => _failed = true);
    }
  }

  void _sync() {
    if (!_controller.value.isInitialized) return;
    _shouldPlay ? _controller.play() : _controller.pause();
  }

  void _togglePause() {
    setState(() => _pausedByUser = !_pausedByUser);
    _sync();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      feedMutedProvider,
      (_, muted) => _controller.setVolume(muted ? 0 : 1),
    );
    final theme = context.appTheme;
    final colors = theme.colors;
    final t = context.t.feed.video;
    final poster = FeedPhoto(url: widget.video.thumbnailUrl);
    if (_failed) {
      return Stack(
        fit: StackFit.expand,
        children: [
          poster,
          Center(
            child: Text(
              t.error,
              style: theme.textStyles.b2.copyWith(color: colors.onMedia),
            ),
          ),
        ],
      );
    }
    final value = _controller.value;
    if (!value.isInitialized) return poster;
    return Semantics(
      button: true,
      label: _pausedByUser ? t.play : t.pause,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: AppHaptics.withTap(_togglePause),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Recadrée pour remplir l'écran, comme les photos.
            FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox.fromSize(
                size: value.size,
                child: VideoPlayer(_controller),
              ),
            ),
            AnimatedOpacity(
              opacity: _pausedByUser ? 1 : 0,
              duration: Durations.short4,
              child: Center(
                child: Icon(
                  Icons.play_arrow_rounded,
                  size: theme.spacing.spacing4xl,
                  color: colors.onMedia,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
