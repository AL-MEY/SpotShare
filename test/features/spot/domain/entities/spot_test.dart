import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot/domain/entities/spot_media.dart';

import '../../../../helpers/spot_fixtures.dart';

void main() {
  test('la couverture est la prévisualisation du premier média', () {
    final spot = buildSpot(
      media: [
        const SpotVideo(
          url: 'https://x/v.mp4',
          thumbnailUrl: 'https://x/t.jpg',
          duration: Duration(seconds: 10),
        ),
        const SpotPhoto(url: 'https://x/a.jpg'),
      ],
    );
    expect(spot.coverImageUrl, 'https://x/t.jpg');
  });

  test('pas de couverture sans média', () {
    expect(buildSpot(media: []).coverImageUrl, isNull);
  });

  test('deux spots identiques sont égaux', () {
    final a = buildSpot(media: [const SpotPhoto(url: 'https://x/a.jpg')]);
    final b = buildSpot(media: [const SpotPhoto(url: 'https://x/a.jpg')]);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(
      a,
      isNot(
        buildSpot(
          media: [const SpotPhoto(url: 'https://x/a.jpg')],
          tags: ['calme', 'wifi'],
        ),
      ),
    );
  });
}
