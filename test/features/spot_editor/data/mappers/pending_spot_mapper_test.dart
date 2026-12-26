import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot_editor/data/mappers/pending_spot_mapper.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft.dart';

import '../../../../helpers/spot_draft_fixtures.dart';

const _photosRoot = '/documents/pending_spots';

// La photo est déjà dans le dossier du spot, comme après LocalPendingSpotRepository.add.
const _kept = [LocalPhoto('$_photosRoot/p1/photo_0.jpg')];

PendingSpot _roundTrip(PendingSpot spot) =>
    spot.toRow().toEntity(photosRoot: _photosRoot);

void main() {
  test('un spot en attente ressort de sa ligne à l\'identique', () {
    final spot = buildPending(
      draft: buildDraft(
        category: SpotCategory.streetArt,
        address: '',
        media: _kept,
      ),
      status: PendingSpotStatus.failed,
    );

    expect(_roundTrip(spot), spot);
  });

  test('les photos suivent le dossier de l\'app quand il change de place', () {
    final row = buildPending(draft: buildDraft(media: _kept)).toRow();

    expect(row.photoNames, ['photo_0.jpg']);
    expect(row.toEntity(photosRoot: '/ailleurs').draft.media, const [
      LocalPhoto('/ailleurs/p1/photo_0.jpg'),
    ]);
  });

  test('un statut inconnu est relu comme « en attente »', () {
    final row = buildPending().toRow().copyWith(status: 'futur-statut');

    expect(
      row.toEntity(photosRoot: _photosRoot).status,
      PendingSpotStatus.waiting,
    );
  });

  test('un spot pas encore placé garde une position absente', () {
    final placed = buildUnplacedPending();
    final unplaced = placed.copyWith(
      draft: placed.draft.copyWith(media: _kept),
    );

    final restored = _roundTrip(unplaced);

    expect(restored, unplaced);
    expect(restored.draft.location, isNull);
  });

  test('refuse d\'écrire un spot sans catégorie', () {
    final incomplete = buildPending(draft: const SpotDraft(title: 'Café'));

    expect(incomplete.toRow, throwsStateError);
  });
}
