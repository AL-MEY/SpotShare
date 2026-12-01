import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot/data/mappers/spot_mapper.dart';
import 'package:spotshare/features/spot/data/models/spot_dto.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot/domain/entities/spot_media.dart';

SpotDto _dto({
  String? title = 'Café du coin',
  String? category = 'cafe',
  String? address = '1 rue de Rivoli',
  GeoPoint? location = const GeoPoint(48.8566, 2.3522),
  String? authorId = 'author',
  List<SpotMediaDto> media = const [],
}) => SpotDto(
  id: 's1',
  title: title,
  description: 'Un café tranquille',
  category: category,
  address: address,
  location: location,
  media: media,
  tags: const ['calme'],
  authorId: authorId,
  createdAt: DateTime(2026, 11),
  averageRating: 4.5,
  ratingCount: 2,
  favoriteCount: 4,
);

void main() {
  test('convertit tous les champs en entité', () {
    final spot = _dto().toEntity()!;

    expect(spot.id, 's1');
    expect(spot.category, SpotCategory.cafe);
    expect(
      spot.location,
      const GeoPosition(latitude: 48.8566, longitude: 2.3522),
    );
    expect(spot.tags, ['calme']);
    expect(spot.averageRating, 4.5);
    expect(spot.ratingCount, 2);
    expect(spot.favoriteCount, 4);
  });

  test('une catégorie inconnue devient other', () {
    expect(_dto(category: 'inconnue').toEntity()!.category, SpotCategory.other);
  });

  test('convertit photo et vidéo dans l’ordre', () {
    final spot = _dto(
      media: const [
        SpotMediaDto(type: 'photo', url: 'p1'),
        SpotMediaDto(
          type: 'video',
          url: 'v1',
          thumbnailUrl: 't1',
          durationMs: 12000,
        ),
        SpotMediaDto(type: 'photo', url: 'p2'),
      ],
    ).toEntity()!;

    expect(spot.media, const [
      SpotPhoto(url: 'p1'),
      SpotVideo(url: 'v1', thumbnailUrl: 't1', duration: Duration(seconds: 12)),
      SpotPhoto(url: 'p2'),
    ]);
  });

  test('ignore chaque média mal formé et garde les valides', () {
    const malformed = [
      SpotMediaDto(type: 'audio', url: 'a1'),
      SpotMediaDto(type: 'video', url: 'v1', durationMs: 1000),
      SpotMediaDto(url: 'x'),
      SpotMediaDto(type: 'photo'),
      SpotMediaDto(type: 'video', thumbnailUrl: 't', durationMs: 1000),
    ];

    final mixed = _dto(
      media: const [
        ...malformed,
        SpotMediaDto(type: 'photo', url: 'p1'),
      ],
    ).toEntity()!;
    final onlyMalformed = _dto(media: malformed).toEntity()!;

    expect(mixed.media, const [SpotPhoto(url: 'p1')]);
    expect(onlyMalformed.media, isEmpty);
  });

  test('renvoie null quand un champ requis manque', () {
    expect(_dto(title: null).toEntity(), isNull);
    expect(_dto(category: null).toEntity(), isNull);
    expect(_dto(address: null).toEntity(), isNull);
    expect(_dto(location: null).toEntity(), isNull);
    expect(_dto(authorId: null).toEntity(), isNull);
  });
}
