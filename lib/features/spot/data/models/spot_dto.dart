import 'package:cloud_firestore/cloud_firestore.dart';

// Valeur non textuelle traitée comme absente.
String? _string(Object? value) => value is String ? value : null;

class SpotMediaDto {
  const SpotMediaDto({this.type, this.url, this.thumbnailUrl, this.durationMs});

  factory SpotMediaDto.fromMap(Map<String, dynamic> map) => SpotMediaDto(
    type: _string(map['type']),
    url: _string(map['url']),
    thumbnailUrl: _string(map['thumbnailUrl']),
    durationMs: switch (map['durationMs']) {
      final num ms => ms.toInt(),
      _ => null,
    },
  );

  final String? type;
  final String? url;
  final String? thumbnailUrl;
  final int? durationMs;
}

class SpotDto {
  const SpotDto({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.address,
    required this.location,
    required this.media,
    required this.tags,
    required this.authorId,
    required this.createdAt,
    required this.averageRating,
    required this.ratingCount,
    required this.favoriteCount,
    this.ratingDistribution = const {},
    this.geohash,
  });

  // Lecture tolérante : un champ absent ou mal typé vaut null, le mapper écarte alors le spot.
  factory SpotDto.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data()!;
    return SpotDto(
      id: snapshot.id,
      title: _string(data['title']),
      description: _string(data['description']),
      category: _string(data['category']),
      address: _string(data['address']),
      location: switch (data['location']) {
        final GeoPoint point => point,
        _ => null,
      },
      media: [
        for (final m in _list(data['media']))
          if (m is Map) SpotMediaDto.fromMap(Map<String, dynamic>.from(m)),
      ],
      tags: _list(data['tags']).whereType<String>().toList(),
      authorId: _string(data['authorId']),
      // createdAt est null tant que l'écriture locale est en attente.
      createdAt: switch (data['createdAt']) {
        final Timestamp t => t.toDate(),
        _ => DateTime.now(),
      },
      averageRating: switch (data['averageRating']) {
        final num n => n.toDouble(),
        _ => 0,
      },
      ratingCount: switch (data['ratingCount']) {
        final num n => n.toInt(),
        _ => 0,
      },
      favoriteCount: switch (data['favoriteCount']) {
        final num n => n.toInt(),
        _ => 0,
      },
      ratingDistribution: switch (data['ratingDistribution']) {
        final Map<Object?, Object?> counts => {
          for (final MapEntry(:key, :value) in counts.entries)
            if (key is String && int.tryParse(key) != null && value is num)
              int.parse(key): value.toInt(),
        },
        _ => const {},
      },
      geohash: _string(data['geohash']),
    );
  }

  final String id;
  final String? title;
  final String? description;
  final String? category;
  final String? address;
  final GeoPoint? location;
  final List<SpotMediaDto> media;
  final List<String> tags;
  final String? authorId;
  final DateTime createdAt;
  final double averageRating;
  final int ratingCount;
  final int favoriteCount;
  final Map<int, int> ratingDistribution;
  final String? geohash;
}

List<Object?> _list(Object? value) => value is List ? value : const [];
