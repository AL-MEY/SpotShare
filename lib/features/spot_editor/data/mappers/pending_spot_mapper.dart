import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot_editor/data/models/pending_spot_dto.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft.dart';

extension PendingSpotDtoMapper on PendingSpotDto {
  PendingSpot toEntity() => PendingSpot(
    spotId: spotId,
    authorId: authorId,
    queuedAt: DateTime.fromMillisecondsSinceEpoch(queuedAtMillis),
    // Valeur inconnue (fichier d'une version plus récente) : on retentera plutôt que de perdre le spot.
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
      location: GeoPosition(latitude: latitude, longitude: longitude),
      media: [for (final path in photoPaths) LocalPhoto(path)],
      tags: tags,
    ),
  );
}

extension PendingSpotMapper on PendingSpot {
  // Un spot en file a toujours une catégorie et une position : QueueSpot l'a vérifié avant.
  PendingSpotDto toDto() {
    final category = draft.category;
    final location = draft.location;
    if (category == null || location == null) {
      throw StateError('spot en attente incomplet');
    }
    return PendingSpotDto(
      spotId: spotId,
      authorId: authorId,
      queuedAtMillis: queuedAt.millisecondsSinceEpoch,
      status: status.name,
      title: draft.title,
      description: draft.description,
      category: category.name,
      address: draft.address,
      latitude: location.latitude,
      longitude: location.longitude,
      photoPaths: [
        for (final media in draft.media)
          if (media case LocalPhoto(:final path)) path,
      ],
      tags: draft.tags,
    );
  }
}
