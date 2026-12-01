import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/features/spot_editor/presentation/annotation_stroke.dart';
import 'package:spotshare/features/spot_editor/presentation/pages/photo_annotation_page.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/annotation_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/annotation_canvas.dart';

import '../../../../helpers/pump_editor.dart';

void main() {
  // Ce que le faux enregistreur a reçu.
  late List<({List<AnnotationStroke> strokes, String originalPath})> saved;

  setUp(() => saved = []);

  // Ouvre le formulaire avec une photo, puis l'écran d'annotation de cette photo.
  Future<ProviderContainer> pumpAnnotation(WidgetTester tester) async {
    final photo = (await tester.runAsync(
      () => createTestImage(width: 40, height: 20),
    ))!;
    final container = await pumpEditor(
      tester,
      overrides: [
        annotationPhotoProvider.overrideWith((ref, path) => photo),
        annotatedPhotoSaverProvider.overrideWithValue((
          ui.Image photo,
          List<AnnotationStroke> strokes, {
          required String originalPath,
        }) async {
          saved.add((strokes: strokes, originalPath: originalPath));
          return '/tmp/annotated.png';
        }),
      ],
    );
    container.read(spotDraftProvider(null).notifier).addPhotos(['/tmp/a.jpg']);
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Annoter la photo 1'));
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> draw(WidgetTester tester) async {
    await tester.drag(find.byType(AnnotationCanvas), const Offset(60, 20));
    await tester.pump();
  }

  bool isEnabled(WidgetTester tester, String label) =>
      tester.widget<TextButton>(find.widgetWithText(TextButton, label)).enabled;

  testWidgets('ouvre la photo, sans trait, Terminer désactivé', (tester) async {
    final container = await pumpAnnotation(tester);

    expect(find.byType(PhotoAnnotationPage), findsOneWidget);
    expect(find.byType(AnnotationCanvas), findsOneWidget);
    expect(container.read(annotationStrokesProvider), isEmpty);
    expect(isEnabled(tester, 'Terminer'), isFalse);
  });

  testWidgets('un geste sur la photo trace un trait dans ses proportions', (
    tester,
  ) async {
    final container = await pumpAnnotation(tester);

    await draw(tester);

    final stroke = container.read(annotationStrokesProvider).single;
    expect(stroke.points.length, greaterThan(1));
    for (final point in stroke.points) {
      expect(point.dx, inInclusiveRange(0, 1));
      expect(point.dy, inInclusiveRange(0, 1));
    }
    expect(isEnabled(tester, 'Terminer'), isTrue);
  });

  testWidgets('Annuler retire le dernier trait, Tout effacer les retire tous', (
    tester,
  ) async {
    final container = await pumpAnnotation(tester);
    await draw(tester);
    await draw(tester);

    await tester.tap(find.byTooltip('Annuler le dernier trait'));
    await tester.pump();
    expect(container.read(annotationStrokesProvider), hasLength(1));

    await draw(tester);
    await tester.tap(find.byTooltip('Tout effacer'));
    await tester.pump();
    expect(container.read(annotationStrokesProvider), isEmpty);
  });

  testWidgets('la couleur choisie s\'applique au trait suivant', (
    tester,
  ) async {
    final container = await pumpAnnotation(tester);

    await tester.tap(find.bySemanticsLabel('Couleur 2'));
    await tester.pump();
    await draw(tester);

    expect(
      container.read(annotationStrokesProvider).single.color,
      annotationColors[1],
    );
  });

  testWidgets('Terminer remplace la photo par sa version annotée et revient', (
    tester,
  ) async {
    final container = await pumpAnnotation(tester);
    await draw(tester);

    await tester.tap(find.text('Terminer'));
    await tester.pumpAndSettle();

    expect(saved.single.originalPath, '/tmp/a.jpg');
    expect(saved.single.strokes, hasLength(1));
    expect(container.read(spotDraftProvider(null)).media, const [
      LocalPhoto('/tmp/annotated.png'),
    ]);
    expect(find.byType(PhotoAnnotationPage), findsNothing);
  });
}
