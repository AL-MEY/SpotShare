import 'package:cloud_firestore/cloud_firestore.dart';

// Un média tel qu'il est écrit dans le tableau `media` du document.
class SpotMediaWriteDto {
  const SpotMediaWriteDto.photo(this.url)
    : type = 'photo',
      thumbnailUrl = null,
      durationMs = null;

  const SpotMediaWriteDto.video({
    required this.url,
    required String this.thumbnailUrl,
    required int this.durationMs,
  }) : type = 'video';

  final String type;
  final String url;
  final String? thumbnailUrl;
  final int? durationMs;

  Map<String, dynamic> toMap() => {
    'type': type,
    'url': url,
    'thumbnailUrl': ?thumbnailUrl,
    'durationMs': ?durationMs,
  };
}

// Ce que l'auteur a le droit d'écrire dans spots/{id} : jamais geohash ni compteurs, réservés aux Cloud Functions.
class SpotWriteDto {
  const SpotWriteDto({
    required this.title,
    required this.description,
    required this.category,
    required this.address,
    required this.location,
    required this.media,
    required this.tags,
  });

  final String title;
  final String description;
  final String category;
  final String address;
  final GeoPoint location;
  final List<SpotMediaWriteDto> media;
  final List<String> tags;

  Map<String, dynamic> _content() => {
    'title': title,
    'description': description,
    'category': category,
    'address': address,
    'location': location,
    'media': [for (final m in media) m.toMap()],
    'tags': tags,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  Map<String, dynamic> toCreate(String authorId) => {
    ..._content(),
    'authorId': authorId,
    'createdAt': FieldValue.serverTimestamp(),
  };

  // Ni authorId ni createdAt : ils ne changent plus après la création.
  Map<String, dynamic> toUpdate() => _content();
}
