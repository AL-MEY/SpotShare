import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/feed/presentation/feed_preload.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_media.dart';

import '../../../helpers/spot_fixtures.dart';

void main() {
  Spot spot(String id, {List<SpotMedia>? media}) => buildSpot(
    id: id,
    media: media ?? [SpotPhoto(url: '$id-1'), SpotPhoto(url: '$id-2')],
  );

  test('les autres médias du spot affiché, puis le premier des 3 suivants', () {
    final spots = [
      for (final id in ['a', 'b', 'c', 'd', 'e']) spot(id),
    ];

    expect(feedPreloadUrls(spots, 0), ['a-2', 'b-1', 'c-1', 'd-1']);
    expect(feedPreloadUrls(spots, 3), ['d-2', 'e-1']);
  });

  test('pour une vidéo, son aperçu', () {
    final spots = [
      spot('a', media: const [SpotPhoto(url: 'a-1')]),
      spot(
        'b',
        media: const [
          SpotVideo(
            url: 'b.mp4',
            thumbnailUrl: 'b.jpg',
            duration: Duration(seconds: 5),
          ),
        ],
      ),
    ];

    expect(feedPreloadUrls(spots, 0), ['b.jpg']);
  });

  test('ignore un spot sans média et un index hors de la liste', () {
    final spots = [spot('a', media: const []), spot('b', media: const [])];

    expect(feedPreloadUrls(spots, 0), isEmpty);
    expect(feedPreloadUrls(spots, 5), isEmpty);
    expect(feedPreloadUrls(const [], 0), isEmpty);
  });
}
