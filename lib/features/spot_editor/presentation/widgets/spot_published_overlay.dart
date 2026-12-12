import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/i18n/strings.g.dart';

Future<void> showSpotPublished(BuildContext context) {
  AppHaptics.success();
  return showGeneralDialog<void>(
    context: context,
    barrierColor: context.appTheme.colors.scrim,
    pageBuilder: (_, _, _) => const SpotPublishedOverlay(),
    transitionBuilder: (_, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}

class SpotPublishedOverlay extends StatefulWidget {
  const SpotPublishedOverlay({super.key});

  static const visibleFor = Duration(milliseconds: 1100);
  static const _badgeSize = 96.0;

  @override
  State<SpotPublishedOverlay> createState() => _SpotPublishedOverlayState();
}

class _SpotPublishedOverlayState extends State<SpotPublishedOverlay>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: SpotPublishedOverlay.visibleFor,
  );
  late final _pop = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.45, curve: Curves.elasticOut),
  );
  late final _fade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.1, 0.35, curve: Curves.easeOut),
  );

  @override
  void initState() {
    super.initState();
    _controller.forward().whenComplete(() {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  void dispose() {
    _pop.dispose();
    _fade.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Material(
      type: MaterialType.transparency,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: theme.spacing.spacingM,
          children: [
            ScaleTransition(
              scale: _pop,
              child: SizedBox.square(
                dimension: SpotPublishedOverlay._badgeSize,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colors.action,
                    shape: BoxShape.circle,
                    boxShadow: theme.shadows.float,
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: SpotPublishedOverlay._badgeSize / 2,
                    color: theme.colors.onAction,
                  ),
                ),
              ),
            ),
            FadeTransition(
              opacity: _fade,
              child: Text(
                context.t.spotEditor.published,
                style: theme.textStyles.h2.copyWith(
                  color: theme.colors.onMedia,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
