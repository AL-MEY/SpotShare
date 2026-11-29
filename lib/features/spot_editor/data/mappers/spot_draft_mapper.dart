import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:spotshare/features/spot/domain/entities/spot_media.dart';
import 'package:spotshare/features/spot_editor/data/models/spot_write_dto.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft.dart';

extension SpotDraftMapper on SpotDraft {
  // [uploadedUrls] : URL en ligne de chaque photo locale, par chemin de fichier.
  // Le brouillon est déjà validé par le use case : catégorie et position sont présentes.
  SpotWriteDto toWriteDto(Map<String, String> uploadedUrls) {
    final category = this.category;
    final location = this.location;
    if (category == null || location == null) {
      throw StateError('brouillon incomplet : catégorie ou position absente');
    }
    return SpotWriteDto(
      title: title,
      description: description,
      category: category.name,
      address: address,
      location: GeoPoint(location.latitude, location.longitude),
      media: [for (final m in media) _mediaToDto(m, uploadedUrls)],
      tags: tags,
    );
  }
}

SpotMediaWriteDto _mediaToDto(DraftMedia media, Map<String, String> urls) =>
    switch (media) {
      LocalPhoto(:final path) => SpotMediaWriteDto.photo(
        urls[path] ?? (throw StateError('photo non envoyée : $path')),
      ),
      ExistingMedia(media: SpotPhoto(:final url)) => SpotMediaWriteDto.photo(
        url,
      ),
      ExistingMedia(
        media: SpotVideo(:final url, :final thumbnailUrl, :final duration),
      ) =>
        SpotMediaWriteDto.video(
          url: url,
          thumbnailUrl: thumbnailUrl,
          durationMs: duration.inMilliseconds,
        ),
    };
