import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotDetailBackdrop extends StatelessWidget {
  const SpotDetailBackdrop({super.key});

  void _close(BuildContext context) {
    AppHaptics.selection();
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: context.t.spot.backToMap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _close(context),
      ),
    );
  }
}
