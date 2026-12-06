import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Cœur qui grossit, rebondit puis s'efface à l'endroit du double-tap. Joué une seule fois.
class FeedHeartBurst extends StatefulWidget {
  const FeedHeartBurst({super.key, required this.center});

  static const size = 96.0;

  final Offset center;

  @override
  State<FeedHeartBurst> createState() => _FeedHeartBurstState();
}

class _FeedHeartBurstState extends State<FeedHeartBurst>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: Durations.extralong2,
  )..forward();

  // Grossit vite avec un rebond, puis s'efface sur la fin.
  late final _scale = TweenSequence([
    TweenSequenceItem(
      tween: Tween(
        begin: 0.2,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeOutBack)),
      weight: 40,
    ),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 60),
  ]).animate(_controller);
  late final _opacity = TweenSequence([
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 60),
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 40),
  ]).animate(_controller);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const half = FeedHeartBurst.size / 2;
    return Positioned(
      left: widget.center.dx - half,
      top: widget.center.dy - half,
      child: IgnorePointer(
        child: FadeTransition(
          opacity: _opacity,
          child: ScaleTransition(
            scale: _scale,
            child: Icon(
              Icons.favorite_rounded,
              size: FeedHeartBurst.size,
              color: context.appTheme.colors.favorite,
            ),
          ),
        ),
      ),
    );
  }
}
