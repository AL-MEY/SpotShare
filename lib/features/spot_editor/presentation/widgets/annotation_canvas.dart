import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/annotation_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/annotation_painter.dart';
import 'package:spotshare/i18n/strings.g.dart';

// La photo et la surface de dessin, aux proportions de l'image.
class AnnotationCanvas extends ConsumerWidget {
  const AnnotationCanvas({required this.photo, super.key});

  final ui.Image photo;

  // Position du doigt en proportion de l'image, bornée à ses bords.
  static Offset _normalized(Offset local, Size size) => Offset(
    (local.dx / size.width).clamp(0, 1),
    (local.dy / size.height).clamp(0, 1),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strokes = ref.watch(annotationStrokesProvider);
    final notifier = ref.read(annotationStrokesProvider.notifier);
    return AspectRatio(
      aspectRatio: photo.width / photo.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          return Semantics(
            label: context.t.spotEditor.annotation.canvas,
            image: true,
            child: GestureDetector(
              onPanStart: (details) =>
                  notifier.start(_normalized(details.localPosition, size)),
              onPanUpdate: (details) =>
                  notifier.extend(_normalized(details.localPosition, size)),
              child: CustomPaint(
                foregroundPainter: AnnotationPainter(strokes),
                child: RawImage(image: photo, fit: BoxFit.fill),
              ),
            ),
          );
        },
      ),
    );
  }
}
