import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot_editor/presentation/annotation_stroke.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/annotation_providers.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(annotationStrokesProvider, (_, _) {});
    container.listen(annotationColorProvider, (_, _) {});
  });

  AnnotationStrokes strokes() =>
      container.read(annotationStrokesProvider.notifier);
  List<AnnotationStroke> state() => container.read(annotationStrokesProvider);

  test('part sans aucun trait, avec la première couleur', () {
    expect(state(), isEmpty);
    expect(container.read(annotationColorProvider), annotationColors.first);
  });

  test('start puis extend construisent un trait point par point', () {
    strokes().start(const Offset(0.1, 0.1));
    strokes().extend(const Offset(0.2, 0.3));

    expect(state().single.points, const [Offset(0.1, 0.1), Offset(0.2, 0.3)]);
  });

  test(
    'un nouveau trait prend la couleur choisie, les anciens gardent la leur',
    () {
      strokes().start(Offset.zero);
      container
          .read(annotationColorProvider.notifier)
          .select(annotationColors[1]);
      strokes().start(const Offset(0.5, 0.5));

      expect(state().first.color, annotationColors.first);
      expect(state().last.color, annotationColors[1]);
    },
  );

  test('extend sans trait commencé ne fait rien', () {
    strokes().extend(const Offset(0.2, 0.3));

    expect(state(), isEmpty);
  });

  test('undo retire le dernier trait seulement', () {
    strokes().start(Offset.zero);
    strokes().start(const Offset(0.5, 0.5));

    strokes().undo();

    expect(state().single.points, const [Offset.zero]);
  });

  test('clear efface tout', () {
    strokes().start(Offset.zero);
    strokes().start(const Offset(0.5, 0.5));

    strokes().clear();

    expect(state(), isEmpty);
  });
}
