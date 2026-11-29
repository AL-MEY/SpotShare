import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot_editor/presentation/annotation_renderer.dart';
import 'package:spotshare/features/spot_editor/presentation/annotation_stroke.dart';

const _white = ui.Color(0xFFFFFFFF);
const _red = ui.Color(0xFFE53935);

// Une « photo » unie, fabriquée sans fichier.
Future<ui.Image> _plainPhoto(int width, int height) {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(
    ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    ui.Paint()..color = _white,
  );
  return recorder.endRecording().toImage(width, height);
}

Future<ui.Color> _pixel(ui.Image image, int x, int y) async {
  final data = (await image.toByteData())!;
  final offset = (y * image.width + x) * 4;
  return ui.Color.fromARGB(
    data.getUint8(offset + 3),
    data.getUint8(offset),
    data.getUint8(offset + 1),
    data.getUint8(offset + 2),
  );
}

void main() {
  testWidgets('garde la taille de la photo et dessine le trait dessus', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final photo = await _plainPhoto(200, 100);
      const stroke = AnnotationStroke(
        points: [ui.Offset(0.1, 0.5), ui.Offset(0.9, 0.5)],
        color: _red,
      );

      final annotated = await renderAnnotatedImage(photo, const [stroke]);

      expect(annotated.width, 200);
      expect(annotated.height, 100);
      expect(await _pixel(annotated, 100, 50), _red);
      expect(await _pixel(annotated, 100, 10), _white);
    });
  });

  testWidgets('un simple appui laisse un point', (tester) async {
    await tester.runAsync(() async {
      // Image large : le point fait 12 px, son centre n'est pas adouci par l'anticrénelage.
      final photo = await _plainPhoto(1000, 500);
      const dot = AnnotationStroke(points: [ui.Offset(0.5, 0.5)], color: _red);

      final annotated = await renderAnnotatedImage(photo, const [dot]);

      expect(await _pixel(annotated, 500, 250), _red);
      expect(await _pixel(annotated, 500, 200), _white);
    });
  });

  testWidgets('sans trait, la photo est inchangée', (tester) async {
    await tester.runAsync(() async {
      final photo = await _plainPhoto(200, 100);

      final annotated = await renderAnnotatedImage(photo, const []);

      expect(await _pixel(annotated, 100, 50), _white);
    });
  });
}
