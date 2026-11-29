import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot_editor/data/models/spot_write_dto.dart';

const _dto = SpotWriteDto(
  title: 'Café du coin',
  description: 'Un café tranquille',
  category: 'cafe',
  address: '1 rue de Rivoli',
  location: GeoPoint(48.8566, 2.3522),
  media: [
    SpotMediaWriteDto.photo('https://example.com/p.jpg'),
    SpotMediaWriteDto.video(
      url: 'https://example.com/v.mp4',
      thumbnailUrl: 'https://example.com/t.jpg',
      durationMs: 8000,
    ),
  ],
  tags: ['calme'],
);

const _serverFields = [
  'geohash',
  'averageRating',
  'ratingCount',
  'commentCount',
  'favoriteCount',
];

void main() {
  test('toCreate écrit le contenu, l\'auteur et les dates serveur', () {
    final data = _dto.toCreate('uid');

    expect(
      data.keys,
      unorderedEquals([
        'title',
        'description',
        'category',
        'address',
        'location',
        'media',
        'tags',
        'authorId',
        'createdAt',
        'updatedAt',
      ]),
    );
    expect(data['title'], 'Café du coin');
    expect(data['category'], 'cafe');
    expect(data['location'], const GeoPoint(48.8566, 2.3522));
    expect(data['tags'], ['calme']);
    expect(data['authorId'], 'uid');
    expect(data['createdAt'], isA<FieldValue>());
    expect(data['updatedAt'], isA<FieldValue>());
  });

  test('toUpdate ne touche ni à l\'auteur ni à la date de création', () {
    final data = _dto.toUpdate();

    expect(data.containsKey('authorId'), isFalse);
    expect(data.containsKey('createdAt'), isFalse);
    expect(data['updatedAt'], isA<FieldValue>());
    expect(data['title'], 'Café du coin');
  });

  test('n\'écrit jamais un champ réservé au serveur', () {
    for (final field in _serverFields) {
      expect(_dto.toCreate('uid').containsKey(field), isFalse, reason: field);
      expect(_dto.toUpdate().containsKey(field), isFalse, reason: field);
    }
  });

  test('une photo n\'a que son type et son url', () {
    final media = _dto.toCreate('uid')['media'] as List<Map<String, dynamic>>;

    expect(media.first, {'type': 'photo', 'url': 'https://example.com/p.jpg'});
  });

  test('une vidéo garde sa vignette et sa durée', () {
    final media = _dto.toCreate('uid')['media'] as List<Map<String, dynamic>>;

    expect(media.last, {
      'type': 'video',
      'url': 'https://example.com/v.mp4',
      'thumbnailUrl': 'https://example.com/t.jpg',
      'durationMs': 8000,
    });
  });
}
