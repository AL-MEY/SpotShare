import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/feed/presentation/feed_layout.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Points sous les médias : un par photo ou vidéo, le point courant est allongé.
class FeedMediaDots extends StatelessWidget {
  const FeedMediaDots({super.key, required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final dot = feedMediaDotSize(context);
    return Semantics(
      label: context.t.feed.media.position(n: current + 1, total: count),
      child: ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: theme.spacing.spacing2xs,
          children: [
            for (var i = 0; i < count; i++)
              AnimatedContainer(
                duration: Durations.short4,
                curve: Curves.easeOutCubic,
                width: i == current ? dot * 3 : dot,
                height: dot,
                decoration: BoxDecoration(
                  color: i == current
                      ? colors.onMedia
                      : colors.onMedia.withValues(
                          alpha: theme.opacity.disabledContent,
                        ),
                  borderRadius: BorderRadius.circular(theme.radius.full),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
