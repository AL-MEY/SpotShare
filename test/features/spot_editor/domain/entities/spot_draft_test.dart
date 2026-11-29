import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot/domain/entities/spot_media.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft.dart';

import '../../../../helpers/spot_draft_fixtures.dart';
import '../../../../helpers/spot_fixtures.dart';

void main() {
  test('un brouillon neuf est vide', () {
    const draft = SpotDraft();

    expect(draft.title, isEmpty);
    expect(draft.category, isNull);
    expect(draft.location, isNull);
    expect(draft.media, isEmpty);
    expect(draft.tags, isEmpty);
  });

  test('fromSpot reprend le contenu du spot et garde ses médias en ligne', () {
    const video = SpotVideo(
      url: 'https://example.com/v.mp4',
      thumbnailUrl: 'https://example.com/t.jpg',
      duration: Duration(seconds: 8),
    );
    final spot = buildSpot(
      media: const [
        SpotPhoto(url: 'https://example.com/p.jpg'),
        video,
      ],
    );

    final draft = SpotDraft.fromSpot(spot);

    expect(draft.title, spot.title);
    expect(draft.description, spot.description);
    expect(draft.category, spot.category);
    expect(draft.address, spot.address);
    expect(draft.location, spot.location);
    expect(draft.tags, spot.tags);
    expect(draft.media, const [
      ExistingMedia(SpotPhoto(url: 'https://example.com/p.jpg')),
      ExistingMedia(video),
    ]);
  });

  test('copyWith ne change que les champs donnés', () {
    final draft = buildDraft();

    final changed = draft.copyWith(category: SpotCategory.park);

    expect(changed.category, SpotCategory.park);
    expect(changed.title, draft.title);
    expect(changed.media, draft.media);
  });

  test('deux brouillons de même contenu sont égaux', () {
    expect(buildDraft(), buildDraft());
    expect(buildDraft().hashCode, buildDraft().hashCode);
    expect(buildDraft(), isNot(buildDraft(tags: const ['autre'])));
  });

  test('une photo locale et un média en ligne ne sont jamais égaux', () {
    expect(
      const LocalPhoto('https://example.com/p.jpg'),
      isNot(const ExistingMedia(SpotPhoto(url: 'https://example.com/p.jpg'))),
    );
  });
}
