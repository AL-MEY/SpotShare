import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot/domain/entities/spot_media.dart';
import 'package:spotshare/features/spot_editor/data/mappers/spot_draft_mapper.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft.dart';

import '../../../../helpers/spot_draft_fixtures.dart';

void main() {
  test('convertit le contenu du brouillon au format Firestore', () {
    final draft = buildDraft(category: SpotCategory.streetArt);

    final dto = draft.toWriteDto({'/tmp/photo1.jpg': 'https://up/1.jpg'});

    expect(dto.title, draft.title);
    expect(dto.description, draft.description);
    expect(dto.category, 'streetArt');
    expect(dto.address, draft.address);
    expect(dto.location, const GeoPoint(48.8566, 2.3522));
    expect(dto.tags, draft.tags);
  });

  test('une photo locale prend l\'URL de son envoi', () {
    final draft = buildDraft(media: const [LocalPhoto('/tmp/a.jpg')]);

    final dto = draft.toWriteDto({'/tmp/a.jpg': 'https://up/a.jpg'});

    expect(dto.media.single.type, 'photo');
    expect(dto.media.single.url, 'https://up/a.jpg');
  });

  test('les médias déjà en ligne sont conservés, dans l\'ordre', () {
    const video = SpotVideo(
      url: 'https://example.com/v.mp4',
      thumbnailUrl: 'https://example.com/t.jpg',
      duration: Duration(seconds: 8),
    );
    final draft = buildDraft(
      media: const [
        ExistingMedia(SpotPhoto(url: 'https://example.com/p.jpg')),
        LocalPhoto('/tmp/a.jpg'),
        ExistingMedia(video),
      ],
    );

    final dto = draft.toWriteDto({'/tmp/a.jpg': 'https://up/a.jpg'});

    expect(dto.media.map((m) => m.url), [
      'https://example.com/p.jpg',
      'https://up/a.jpg',
      'https://example.com/v.mp4',
    ]);
    expect(dto.media.last.type, 'video');
    expect(dto.media.last.thumbnailUrl, 'https://example.com/t.jpg');
    expect(dto.media.last.durationMs, 8000);
  });

  test('refuse une photo locale qui n\'a pas été envoyée', () {
    final draft = buildDraft(media: const [LocalPhoto('/tmp/a.jpg')]);

    expect(() => draft.toWriteDto(const {}), throwsStateError);
  });

  test('refuse un brouillon sans catégorie ou sans position', () {
    const draft = SpotDraft(title: 'Café du coin');

    expect(() => draft.toWriteDto(const {}), throwsStateError);
  });
}
