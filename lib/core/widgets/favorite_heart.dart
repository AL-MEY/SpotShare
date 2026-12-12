import 'package:flutter/material.dart';

// Cœur plein ou vide, qui grossit brièvement en changeant d'état.
class FavoriteHeart extends StatelessWidget {
  const FavoriteHeart({
    required this.favorite,
    this.color,
    this.size,
    super.key,
  });

  final bool favorite;
  final Color? color;
  final double? size;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: Durations.medium2,
    switchInCurve: Curves.easeOutBack,
    transitionBuilder: (child, animation) =>
        ScaleTransition(scale: animation, child: child),
    child: Icon(
      favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
      key: ValueKey(favorite),
      size: size,
      color: color,
    ),
  );
}
