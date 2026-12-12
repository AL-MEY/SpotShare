import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/features/feed/presentation/providers/feed_providers.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_heart_burst.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';

// Double-tap sur les médias : le spot passe en favori et un cœur apparaît sous le doigt.
// Comme sur Instagram, le double-tap ajoute seulement : il ne retire jamais un favori.
class FeedDoubleTapLike extends ConsumerStatefulWidget {
  const FeedDoubleTapLike({
    super.key,
    required this.spotId,
    required this.child,
  });

  final String spotId;
  final Widget child;

  @override
  ConsumerState<FeedDoubleTapLike> createState() => _FeedDoubleTapLikeState();
}

class _FeedDoubleTapLikeState extends ConsumerState<FeedDoubleTapLike> {
  // Position du dernier double-tap et numéro du cœur : un nouveau cœur relance l'animation.
  Offset? _tapPosition;
  int _burst = 0;

  void _onDoubleTap() {
    if (!ref.read(isOnlineNowProvider)) return;
    AppHaptics.success();
    setState(() => _burst++);
    final alreadyFavorite =
        ref.read(isFavoriteProvider(widget.spotId)).value ?? false;
    if (!alreadyFavorite) {
      submitFavorite(
        ref,
        controller: feedFavoriteControllerProvider,
        spotId: widget.spotId,
        favorite: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Garde le flux du favori ouvert : sa valeur est connue au moment du double-tap.
    ref.watch(isFavoriteProvider(widget.spotId));
    final position = _tapPosition;
    return GestureDetector(
      onDoubleTapDown: (details) => _tapPosition = details.localPosition,
      onDoubleTap: _onDoubleTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (position != null && _burst > 0)
            FeedHeartBurst(key: ValueKey(_burst), center: position),
        ],
      ),
    );
  }
}
