import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/providers/image_picker_provider.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/add_media_tile.dart';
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

  Future<void> addFrom(WidgetTester tester, String source) async {
    await tester.tap(find.byType(AddMediaTile));
    await tester.pumpAndSettle();
    await tester.tap(find.text(source));
    await tester.pumpAndSettle();
  }

  testWidgets('ajoute la photo prise avec l\'appareil', (tester) async {
    whenOnePicked(ImageSource.camera, XFile('/tmp/a.jpg'));
    final container = await pump(tester);

    await addFrom(tester, 'Prendre une photo');

    expect(find.byType(DraftMediaTile), findsOneWidget);
    expect(find.text('1 sur 10'), findsOneWidget);
    expect(container.read(spotDraftProvider(null)).media, const [
      LocalPhoto('/tmp/a.jpg'),
    ]);
  });

  testWidgets('ajoute plusieurs photos de la galerie, réduites à 1600 px', (
    tester,
  ) async {
    whenManyPicked([XFile('/tmp/a.jpg'), XFile('/tmp/b.jpg')]);
    await pump(tester);

    await addFrom(tester, 'Choisir dans la galerie');

    expect(find.byType(DraftMediaTile), findsNWidgets(2));
    verify(
      () => picker.pickMultiImage(
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: any(named: 'imageQuality'),
        limit: Spot.maxMedia,
      ),
    ).called(1);
  });

  testWidgets('ne change rien quand l\'utilisateur annule', (tester) async {
    whenOnePicked(ImageSource.camera, null);
    await pump(tester);

    await addFrom(tester, 'Prendre une photo');

    expect(find.byType(DraftMediaTile), findsNothing);
    expect(find.byType(AddMediaTile), findsOneWidget);
  });

  testWidgets('retire la photo demandée', (tester) async {
    whenManyPicked([XFile('/tmp/a.jpg'), XFile('/tmp/b.jpg')]);
    final container = await pump(tester);
    await addFrom(tester, 'Choisir dans la galerie');

    await tester.tap(find.byTooltip('Retirer la photo 1'));
    await tester.pump();

    expect(container.read(spotDraftProvider(null)).media, const [
      LocalPhoto('/tmp/b.jpg'),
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

    await addFrom(tester, 'Choisir dans la galerie');

    expect(find.byType(DraftMediaTile), findsNWidgets(Spot.maxMedia));
    expect(find.byType(AddMediaTile), findsNothing);
    expect(find.text('10 sur 10'), findsOneWidget);
  });

  testWidgets('en édition, montre les photos déjà en ligne', (tester) async {
    final spots = FakeSpotRepository(spot: buildSpot(authorId: 'uid'));

    await pump(tester, spots: spots);

    expect(find.byType(DraftMediaTile), findsNWidgets(2));
    expect(find.text('2 sur 10'), findsOneWidget);
  });
}
