import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/providers/submit_controller.dart';
import 'package:spotshare/features/spot_editor/presentation/annotation_renderer.dart';
import 'package:spotshare/features/spot_editor/presentation/annotation_stroke.dart';

// La photo décodée : sa taille donne les proportions du canevas, et elle sert de fond à l'export.
final annotationPhotoProvider = FutureProvider.autoDispose
    .family<ui.Image, String>((ref, path) async {
      final photo = await loadPhoto(path);
      ref.onDispose(photo.dispose);
      return photo;
    }, retry: (_, _) => null);

typedef AnnotatedPhotoSaver = Future<String> Function(
  ui.Image photo,
  List<AnnotationStroke> strokes, {
  required String originalPath,
});

// Surchargé dans les tests : l'encodage PNG a besoin du moteur graphique réel.
final annotatedPhotoSaverProvider = Provider<AnnotatedPhotoSaver>(
  (ref) => saveAnnotatedPhoto,
);

final annotationColorProvider =
    NotifierProvider.autoDispose<AnnotationColor, ui.Color>(
      AnnotationColor.new,
    );

class AnnotationColor extends Notifier<ui.Color> {
  @override
  ui.Color build() => annotationColors.first;

  void select(ui.Color color) => state = color;
}

final annotationStrokesProvider =
    NotifierProvider.autoDispose<AnnotationStrokes, List<AnnotationStroke>>(
      AnnotationStrokes.new,
    );

// Les traits dessinés, du plus ancien au plus récent.
class AnnotationStrokes extends Notifier<List<AnnotationStroke>> {
  @override
  List<AnnotationStroke> build() => const [];

  // Le doigt se pose : un nouveau trait commence, dans la couleur choisie.
  void start(ui.Offset point) {
    final color = ref.read(annotationColorProvider);
    state = [
      ...state,
      AnnotationStroke(points: [point], color: color),
    ];
  }

  // Le doigt glisse : le trait en cours s'allonge.
  void extend(ui.Offset point) {
    if (state.isEmpty) return;
    state = [...state.take(state.length - 1), state.last.extendedTo(point)];
  }

  void undo() {
    if (state.isEmpty) return;
    state = [...state.take(state.length - 1)];
  }

  void clear() => state = const [];
}

final annotationSaveControllerProvider =
    AsyncNotifierProvider.autoDispose<SubmitController, void>(
      SubmitController.new,
    );
