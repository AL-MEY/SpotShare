import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/providers/image_picker_provider.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_media.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/add_media_tile.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/cover_badge.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/draft_media_tile.dart';

import '../../../../helpers/fake_spot_repository.dart';
import '../../../../helpers/pump_editor.dart';
import '../../../../helpers/spot_fixtures.dart';

class _MockImagePicker extends Mock implements ImagePicker {}

void main() {
  late _MockImagePicker picker;

  setUp(() => picker = _MockImagePicker());

  Future<ProviderContainer> pump(
    WidgetTester tester, {
    FakeSpotRepository? spots,
  }) => pumpEditor(
    tester,
    spotId: spots == null ? null : spotId,
    spots: spots,
    overrides: [imagePickerProvider.overrideWithValue(picker)],
  );

  void whenOnePicked(ImageSource source, XFile? file) => when(
    () => picker.pickImage(
      source: source,
      maxWidth: any(named: 'maxWidth'),
      maxHeight: any(named: 'maxHeight'),
      imageQuality: any(named: 'imageQuality'),
    ),
  ).thenAnswer((_) async => file);

  void whenManyPicked(List<XFile> files) => when(
    () => picker.pickMultiImage(
      maxWidth: any(named: 'maxWidth'),
      maxHeight: any(named: 'maxHeight'),
      imageQuality: any(named: 'imageQuality'),
      limit: any(named: 'limit'),
    ),
  ).thenAnswer((_) async => files);

  List<DraftMedia> media(ProviderContainer container) =>
      container.read(spotDraftProvider(null)).media;

  Future<void> tapButton(WidgetTester tester, String label) async {
    await tapVisible(tester, find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('ajoute la photo prise avec l\'appareil, en couverture', (
    tester,
  ) async {
    whenOnePicked(ImageSource.camera, XFile('/tmp/a.jpg'));
    final container = await pump(tester);

    await tapButton(tester, 'Appareil');

    expect(find.byType(DraftMediaTile), findsOneWidget);
    expect(find.byType(CoverBadge), findsOneWidget);
    expect(find.text('1 / 10'), findsOneWidget);
    expect(media(container), const [LocalPhoto('/tmp/a.jpg')]);
  });

  testWidgets('ajoute plusieurs photos de la galerie, réduites à 1600 px', (
    tester,
  ) async {
    whenManyPicked([XFile('/tmp/a.jpg'), XFile('/tmp/b.jpg')]);
    await pump(tester);

    await tapButton(tester, 'Galerie');

    expect(find.byType(DraftMediaTile), findsNWidgets(2));
    expect(find.text('Maintiens pour réordonner'), findsOneWidget);
    verify(
      () => picker.pickMultiImage(
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: any(named: 'imageQuality'),
        limit: Spot.maxMedia,
      ),
    ).called(1);
  });

  testWidgets('la case Ajouter propose l\'appareil ou la galerie', (
    tester,
  ) async {
    whenOnePicked(ImageSource.camera, XFile('/tmp/a.jpg'));
    await pump(tester);

    await tapVisible(tester, find.byType(AddMediaTile));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Prendre une photo'));
    await tester.pumpAndSettle();

    expect(find.byType(DraftMediaTile), findsOneWidget);
  });

  testWidgets('ne change rien quand l\'utilisateur annule', (tester) async {
    whenOnePicked(ImageSource.camera, null);
    await pump(tester);

    await tapButton(tester, 'Appareil');

    expect(find.byType(DraftMediaTile), findsNothing);
    expect(find.byType(AddMediaTile), findsOneWidget);
  });

  testWidgets('retire la photo demandée', (tester) async {
    whenManyPicked([XFile('/tmp/a.jpg'), XFile('/tmp/b.jpg')]);
    final container = await pump(tester);
    await tapButton(tester, 'Galerie');

    await tapVisible(tester, find.byTooltip('Retirer la photo 1'));
    await tester.pump();

    expect(media(container), const [LocalPhoto('/tmp/b.jpg')]);
  });

  testWidgets('un appui long puis un glisser change l\'ordre des photos', (
    tester,
  ) async {
    final container = await pump(tester);
    container.read(spotDraftProvider(null).notifier).addPhotos([
      '/tmp/a.jpg',
      '/tmp/b.jpg',
    ]);
    await tester.pump();
    final second = find.byType(DraftMediaTile).at(1);
    await tester.ensureVisible(second);
    await tester.pumpAndSettle();

    final gesture = await tester.startGesture(tester.getCenter(second));
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
    await gesture.moveTo(tester.getCenter(find.byType(DraftMediaTile).first));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(media(container), const [
      LocalPhoto('/tmp/b.jpg'),
      LocalPhoto('/tmp/a.jpg'),
    ]);
  });

  testWidgets('avec une seule place restante, choisit une seule image', (
    tester,
  ) async {
    whenOnePicked(ImageSource.gallery, XFile('/tmp/last.jpg'));
    final container = await pump(tester);
    container.read(spotDraftProvider(null).notifier).addPhotos([
      for (var i = 0; i < Spot.maxMedia - 1; i++) '/tmp/$i.jpg',
    ]);
    await tester.pump();

    await tapButton(tester, 'Galerie');

    expect(media(container), hasLength(Spot.maxMedia));
    expect(find.byType(AddMediaTile), findsNothing);
    expect(find.text('10 / 10'), findsOneWidget);
  });

  testWidgets('en édition, montre les médias déjà en ligne, vidéo comprise', (
    tester,
  ) async {
    final spots = FakeSpotRepository(
      spot: buildSpot(
        authorId: 'uid',
        media: const [
          SpotPhoto(url: 'https://example.com/photo1.jpg'),
          SpotVideo(
            url: 'https://example.com/video.mp4',
            thumbnailUrl: 'https://example.com/poster.jpg',
            duration: Duration(seconds: 12),
          ),
        ],
      ),
    );

    await pump(tester, spots: spots);

    expect(find.byType(DraftMediaTile), findsNWidgets(2));
    expect(find.byIcon(Icons.play_circle_outline), findsOneWidget);
    expect(find.text('2 / 10'), findsOneWidget);
  });
}
