import 'dart:async';

import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft.dart';
import 'package:spotshare/features/spot_editor/domain/repositories/spot_editor_repository.dart';

typedef SavedSpot = ({String spotId, SpotDraft draft, String authorId});

class FakeSpotEditorRepository implements SpotEditorRepository {
  // Id renvoyé par newSpotId().
  String nextId = 'new-spot';
  Failure? failure;
  // Si non nul, chaque écriture l'attend avant d'être journalisée.
  Completer<void>? gate;
  final created = <SavedSpot>[];
  final updated = <SavedSpot>[];
  final deleted = <String>[];

  // Échecs réservés à certains spots (par id), pour tester une file dont un seul élément est refusé.
  final failingSpots = <String, Failure>{};

  Future<void> _beforeWrite([String? spotId]) async {
    final failure = this.failure ?? failingSpots[spotId];
    if (failure != null) throw failure;
    await gate?.future;
  }

  // Ids considérés comme déjà publiés.
  final existing = <String>{};

  @override
  String newSpotId() => nextId;

  @override
  Future<bool> spotExists(String spotId) async {
    final failure = this.failure;
    if (failure != null) throw failure;
    return existing.contains(spotId);
  }

  @override
  Future<void> createSpot(
    String spotId,
    SpotDraft draft, {
    required String authorId,
  }) async {
    await _beforeWrite(spotId);
    created.add((spotId: spotId, draft: draft, authorId: authorId));
  }

  @override
  Future<void> updateSpot(
    String spotId,
    SpotDraft draft, {
    required String authorId,
  }) async {
    await _beforeWrite();
    updated.add((spotId: spotId, draft: draft, authorId: authorId));
  }

  @override
  Future<void> deleteSpot(String spotId) async {
    await _beforeWrite();
    deleted.add(spotId);
  }
}
