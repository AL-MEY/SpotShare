import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot/domain/entities/spot_media.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';

import '../../../../helpers/fake_spot_repository.dart';
import '../../../../helpers/spot_draft_fixtures.dart';
import '../../../../helpers/spot_fixtures.dart';

void main() {
  late ProviderContainer container;
  late FakeSpotRepository spots;

  setUp(() {
    spots = FakeSpotRepository(spot: buildSpot());
    container = ProviderContainer(
      overrides: [spotRepositoryProvider.overrideWithValue(spots)],
    );
    addTearDown(container.dispose);
    addTearDown(spots.dispose);
    // Un écouteur garde le brouillon en vie, comme le fait l'écran.
    container.listen(spotDraftProvider(null), (_, _) {});
  });

  SpotDraftNotifier notifier() =>
      container.read(spotDraftProvider(null).notifier);
  SpotDraft draft() => container.read(spotDraftProvider(null));

  test('une création part d\'un brouillon vide', () {
    expect(draft(), const SpotDraft());
  });

  test('une édition part du spot à modifier', () async {
    container.listen(spotDraftProvider(spotId), (_, _) {});

    await container.read(editedSpotProvider(spotId).future);

    final edited = container.read(spotDraftProvider(spotId));
    expect(edited.title, 'Café du coin');
    expect(edited.category, SpotCategory.cafe);
    expect(edited.media, const [
      ExistingMedia(SpotPhoto(url: 'https://example.com/photo1.jpg')),
      ExistingMedia(SpotPhoto(url: 'https://example.com/photo2.jpg')),
    ]);
  });

  test('setCategory et setLocation remplissent le brouillon', () {
    notifier().setCategory(SpotCategory.park);
    notifier().setLocation(paris);

    expect(draft().category, SpotCategory.park);
    expect(draft().location, paris);
  });

  test('addPhotos ajoute les photos dans l\'ordre', () {
    notifier().addPhotos(['/a.jpg', '/b.jpg']);

    expect(draft().media, const [LocalPhoto('/a.jpg'), LocalPhoto('/b.jpg')]);
  });

  test('addPhotos ignore les photos au-delà de la limite', () {
    notifier().addPhotos([for (var i = 0; i < 8; i++) '/$i.jpg']);

    notifier().addPhotos(['/8.jpg', '/9.jpg', '/10.jpg']);

    expect(draft().media, hasLength(Spot.maxMedia));
    expect(draft().media.last, const LocalPhoto('/9.jpg'));
  });

  test('removeMedia retire seulement le média demandé', () {
    notifier().addPhotos(['/a.jpg', '/b.jpg']);

    notifier().removeMedia(const LocalPhoto('/a.jpg'));

    expect(draft().media, const [LocalPhoto('/b.jpg')]);
  });

  test('movePhoto déplace une photo, la couverture comprise', () {
    notifier().addPhotos(['/a.jpg', '/b.jpg', '/c.jpg']);

    notifier().movePhoto(2, 0);

    expect(draft().media, const [
      LocalPhoto('/c.jpg'),
      LocalPhoto('/a.jpg'),
      LocalPhoto('/b.jpg'),
    ]);
  });

  test('movePhoto vers la fin décale les photos suivantes', () {
    notifier().addPhotos(['/a.jpg', '/b.jpg', '/c.jpg']);

    notifier().movePhoto(0, 2);

    expect(draft().media, const [
      LocalPhoto('/b.jpg'),
      LocalPhoto('/c.jpg'),
      LocalPhoto('/a.jpg'),
    ]);
  });

  test('movePhoto ignore une position hors de la liste', () {
    notifier().addPhotos(['/a.jpg', '/b.jpg']);

    notifier().movePhoto(0, 5);
    notifier().movePhoto(-1, 0);

    expect(draft().media, const [LocalPhoto('/a.jpg'), LocalPhoto('/b.jpg')]);
  });

  test('replaceMedia met la photo annotée à la place de l\'originale', () {
    notifier().addPhotos(['/a.jpg', '/b.jpg']);

    notifier().replaceMedia(const LocalPhoto('/a.jpg'), '/a_annotated.png');

    expect(draft().media, const [
      LocalPhoto('/a_annotated.png'),
      LocalPhoto('/b.jpg'),
    ]);
  });

  test('addTag normalise le tag', () {
    expect(notifier().addTag('  #Calme '), isTrue);

    expect(draft().tags, ['calme']);
  });

  test('addTag refuse un tag vide ou déjà présent', () {
    notifier().addTag('calme');

    expect(notifier().addTag('#CALME'), isFalse);
    expect(notifier().addTag('   '), isFalse);
    expect(draft().tags, ['calme']);
  });

  test('addTag refuse un onzième tag', () {
    for (var i = 0; i < Spot.maxTags; i++) {
      notifier().addTag('tag$i');
    }

    expect(notifier().addTag('de-trop'), isFalse);
    expect(draft().tags, hasLength(Spot.maxTags));
  });

  test('removeTag retire le tag', () {
    notifier().addTag('calme');
    notifier().addTag('vue');

    notifier().removeTag('calme');

    expect(draft().tags, ['vue']);
  });
}
