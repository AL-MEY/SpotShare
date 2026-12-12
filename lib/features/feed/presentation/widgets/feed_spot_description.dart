import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/feed/presentation/providers/feed_providers.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Description d'un spot sur sa carte : 2 lignes, un tap la déplie en entier (sur place,
// sans ouvrir la fiche), un autre la replie. Un texte très long défile dans sa zone.
class FeedSpotDescription extends ConsumerWidget {
  const FeedSpotDescription({super.key, required this.spot});

  static const _collapsedLines = 2;

  // Part maximale de l'écran prise par le texte déplié.
  static const _maxHeightFactor = 0.4;

  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final theme = context.appTheme;
    final style = theme.textStyles.b2.copyWith(color: theme.colors.onMedia);
    final provider = feedDescriptionExpandedProvider(spot.id);
    final expanded = ref.watch(provider);
    return LayoutBuilder(
      builder: (context, constraints) {
        // Le texte tient en 2 lignes : rien à déplier, pas de tap.
        final painter = TextPainter(
          text: TextSpan(text: spot.description, style: style),
          maxLines: _collapsedLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;
        painter.dispose();
        final text = Text(
          spot.description,
          style: style,
          maxLines: expanded ? null : _collapsedLines,
          overflow: expanded ? null : TextOverflow.ellipsis,
        );
        if (!overflows) return text;
        return Semantics(
          button: true,
          hint: expanded
              ? t.feed.actions.collapseDescription
              : t.feed.actions.expandDescription,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              AppHaptics.selection();
              ref.read(provider.notifier).toggle();
            },
            child: AnimatedSize(
              duration: kThemeAnimationDuration,
              curve: Curves.easeOutCubic,
              alignment: Alignment.bottomLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight:
                      MediaQuery.sizeOf(context).height * _maxHeightFactor,
                ),
                child: SingleChildScrollView(child: text),
              ),
            ),
          ),
        );
      },
    );
  }
}
