import 'dart:io';
import 'dart:ui' as ui;

import 'package:spotshare/features/spot_editor/presentation/annotation_stroke.dart';

// Dessine les traits sur un canevas de taille [size]. Seul endroit qui sait tracer un trait :
// l'écran (AnnotationPainter) et le fichier final (renderAnnotatedImage) donnent donc le même résultat.
void paintStrokes(
  ui.Canvas canvas,
  ui.Size size,
  List<AnnotationStroke> strokes,
) {
  for (final stroke in strokes) {
    final paint = ui.Paint()
      ..color = stroke.color
      ..style = ui.PaintingStyle.stroke
      ..strokeCap = ui.StrokeCap.round
      ..strokeJoin = ui.StrokeJoin.round
      ..strokeWidth = AnnotationStroke.relativeWidth * size.width;
    final points = [
      for (final p in stroke.points)
        ui.Offset(p.dx * size.width, p.dy * size.height),
    ];
    // Un simple appui laisse un point : drawPoints le dessine, là où un chemin d'un seul point ne trace rien.
    canvas.drawPoints(ui.PointMode.polygon, points, paint);
    canvas.drawPoints(ui.PointMode.points, points, paint);
  }
}

// La photo avec ses traits, à sa taille d'origine.
Future<ui.Image> renderAnnotatedImage(
  ui.Image photo,
  List<AnnotationStroke> strokes,
) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final size = ui.Size(photo.width.toDouble(), photo.height.toDouble());
  canvas.drawImage(photo, ui.Offset.zero, ui.Paint());
  paintStrokes(canvas, size, strokes);
  final picture = recorder.endRecording();
  try {
    return await picture.toImage(photo.width, photo.height);
  } finally {
    picture.dispose();
  }
}

// Enregistre la photo annotée à côté de l'originale et renvoie son chemin. Flutter ne sait encoder que le PNG.
Future<String> saveAnnotatedPhoto(
  ui.Image photo,
  List<AnnotationStroke> strokes, {
  required String originalPath,
}) async {
  final annotated = await renderAnnotatedImage(photo, strokes);
  try {
    final bytes = await annotated.toByteData(format: ui.ImageByteFormat.png);
    final directory = File(originalPath).parent.path;
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final file = File('$directory/annotated_$stamp.png');
    await file.writeAsBytes(bytes!.buffer.asUint8List());
    return file.path;
  } finally {
    annotated.dispose();
  }
}

Future<ui.Image> loadPhoto(String path) async {
  final bytes = await File(path).readAsBytes();
  final codec = await ui.instantiateImageCodec(bytes);
  try {
    return (await codec.getNextFrame()).image;
  } finally {
    codec.dispose();
  }
}
