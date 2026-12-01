import 'package:flutter/widgets.dart';

class MapOverlayFade extends StatelessWidget {
  const MapOverlayFade({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final covered = ModalRoute.of(context)?.secondaryAnimation;
    if (covered == null) return child;
    return ListenableBuilder(
      listenable: covered,
      builder: (context, child) =>
          IgnorePointer(ignoring: covered.value > 0, child: child),
      child: FadeTransition(opacity: ReverseAnimation(covered), child: child),
    );
  }
}
