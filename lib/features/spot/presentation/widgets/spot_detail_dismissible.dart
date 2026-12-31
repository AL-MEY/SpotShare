import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';

class SpotDetailDismissible extends StatefulWidget {
  const SpotDetailDismissible({
    super.key,
    required this.child,
    this.returnCurve = Curves.easeOutBack,
  });

  static const distanceToClose = 120.0;
  static const velocityToClose = 700.0;

  final Widget child;
  final Curve returnCurve;

  @override
  State<SpotDetailDismissible> createState() => _SpotDetailDismissibleState();
}

class _SpotDetailDismissibleState extends State<SpotDetailDismissible>
    with SingleTickerProviderStateMixin {
  late final _offset = AnimationController.unbounded(vsync: this);
  bool _closing = false;

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  void _onUpdate(DragUpdateDetails details) {
    if (_closing) return;
    _offset.value = (_offset.value + details.delta.dy).clamp(
      0,
      double.infinity,
    );
  }

  void _onEnd(DragEndDetails details) {
    if (_closing) return;
    final velocity = details.primaryVelocity ?? 0;
    if (_offset.value > SpotDetailDismissible.distanceToClose ||
        velocity > SpotDetailDismissible.velocityToClose) {
      _closing = true;
      AppHaptics.selection();
      context.pop();
      return;
    }
    _offset.animateTo(
      0,
      duration: Durations.medium2,
      curve: widget.returnCurve,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: _onUpdate,
      onVerticalDragEnd: _onEnd,
      child: AnimatedBuilder(
        animation: _offset,
        builder: (context, child) =>
            Transform.translate(offset: Offset(0, _offset.value), child: child),
        child: widget.child,
      ),
    );
  }
}
