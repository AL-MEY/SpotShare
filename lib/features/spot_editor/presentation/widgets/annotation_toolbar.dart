import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot_editor/presentation/annotation_stroke.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/annotation_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/annotation_color_dot.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Couleurs, annuler, tout effacer.
class AnnotationToolbar extends ConsumerWidget {
  const AnnotationToolbar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.spotEditor.annotation;
    final theme = context.appTheme;
    final selected = ref.watch(annotationColorProvider);
    // select : la barre ne se reconstruit pas à chaque point du trait, seulement quand il y a (ou non) des traits.
    final hasStrokes = ref.watch(
      annotationStrokesProvider.select((strokes) => strokes.isNotEmpty),
    );
    final strokes = ref.read(annotationStrokesProvider.notifier);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.spacingS),
      child: Row(
        children: [
          for (final (index, color) in annotationColors.indexed)
            AnnotationColorDot(
              color: color,
              position: index + 1,
              isSelected: color == selected,
              onTap: () =>
                  ref.read(annotationColorProvider.notifier).select(color),
            ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.undo),
            tooltip: t.undo,
            onPressed: AppHaptics.withTap(hasStrokes ? strokes.undo : null),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: t.clear,
            onPressed: AppHaptics.withTap(hasStrokes ? strokes.clear : null),
          ),
        ],
      ),
    );
  }
}
