import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot_editor/data/mappers/pending_spot_mapper.dart';
import 'package:spotshare/features/spot_editor/data/models/pending_spot_dto.dart';
import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft.dart';

import '../../../../helpers/spot_draft_fixtures.dart';

// Passe par le texte JSON, comme le fichier de la file.
PendingSpot _roundTrip(PendingSpot spot) {
  final json = jsonEncode(spot.toDto().toJson());
  final decoded = jsonDecode(json) as Map<String, dynamic>;
  return PendingSpotDto.fromJson(decoded).toEntity();
}

void main() {
  test('un spot en attente ressort du JSON à l\'identique', () {
    final spot = buildPending(
      draft: buildDraft(category: SpotCategory.streetArt, address: ''),
      status: PendingSpotStatus.failed,
    );

    expect(_roundTrip(spot), spot);
  });

  test('une position aux coordonnées entières reste lisible', () {
    final dto = PendingSpotDto.fromJson({
      ...buildPending().toDto().toJson(),
      'latitude': 48,
      'longitude': 2,
    });

    expect(dto.toEntity().draft.location?.latitude, 48.0);
  });

  test('un statut inconnu est relu comme « en attente »', () {
    final dto = PendingSpotDto.fromJson({
      ...buildPending().toDto().toJson(),
      'status': 'futur-statut',
    });

    expect(dto.toEntity().status, PendingSpotStatus.waiting);
  });

  test('un spot pas encore placé garde une position absente', () {
    final unplaced = buildUnplacedPending();

    final restored = _roundTrip(unplaced);

    expect(restored, unplaced);
    expect(restored.draft.location, isNull);
  });

  test('refuse d\'écrire un spot sans catégorie', () {
    final incomplete = buildPending(draft: const SpotDraft(title: 'Café'));

    expect(incomplete.toDto, throwsStateError);
  });
}
