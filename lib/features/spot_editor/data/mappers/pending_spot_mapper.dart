import 'package:spotshare/core/database/app_database.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft.dart';

extension PendingSpotRowMapper on PendingSpotRow {
  GeoPosition? get _location => switch ((latitude, longitude)) {
    (final latitude?, final longitude?) => GeoPosition(
      latitude: latitude,
      longitude: longitude,
    ),
    _ => null,
  };

  // [photosRoot] : dossier qui contient un dossier de photos par spot.
  PendingSpot toEntity({required String photosRoot}) => PendingSpot(
    spotId: spotId,
    authorId: authorId,
    queuedAt: DateTime.fromMillisecondsSinceEpoch(queuedAtMillis),
    // Valeur inconnue (écrite par une version plus récente) : on retentera plutôt que de perdre le spot.
    status: PendingSpotStatus.values.firstWhere(
      (s) => s.name == status,
      orElse: () => PendingSpotStatus.waiting,
    ),
    draft: SpotDraft(
      title: title,
      description: description,
      category: SpotCategory.values.firstWhere(
        (c) => c.name == category,
        orElse: () => SpotCategory.other,
      ),
      address: address,
      location: _location,
      media: [
        for (final name in photoNames) LocalPhoto('$photosRoot/$spotId/$name'),
      ],
      tags: tags,
    ),
  );
}

extension PendingSpotMapper on PendingSpot {
  // Un spot en file a toujours une catégorie : QueueSpot l'a vérifié avant. Sa position, elle, peut encore manquer.
  PendingSpotRow toRow() {
    final category = draft.category;
    if (category == null) throw StateError('spot en attente sans catégorie');
    return PendingSpotRow(
      spotId: spotId,
      authorId: authorId,
      queuedAtMillis: queuedAt.millisecondsSinceEpoch,
      status: status.name,
      title: draft.title,
      description: draft.description,
      category: category.name,
      address: draft.address,
      latitude: draft.location?.latitude,
      longitude: draft.location?.longitude,
      photoNames: [
        for (final media in draft.media)
          if (media case LocalPhoto(:final path)) path.split('/').last,
      ],
      tags: draft.tags,
    );
  }
}
