import 'package:flutter/rendering.dart';
import 'package:spotshare/features/spot_editor/presentation/annotation_renderer.dart';
import 'package:spotshare/features/spot_editor/presentation/annotation_stroke.dart';

// Dessine les traits par-dessus la photo. CustomPainter : Flutter nous donne un canevas, on trace nous-mêmes.
class AnnotationPainter extends CustomPainter {
  const AnnotationPainter(this.strokes);

  final List<AnnotationStroke> strokes;

  @override
  void paint(Canvas canvas, Size size) => paintStrokes(canvas, size, strokes);

  // La liste est recréée à chaque modification : comparer les références suffit.
  @override
  bool shouldRepaint(AnnotationPainter oldDelegate) =>
      !identical(oldDelegate.strokes, strokes);
}
