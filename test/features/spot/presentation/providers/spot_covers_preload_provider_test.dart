import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/images/app_image_cache.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/features/settings/domain/entities/app_preferences.dart';
import 'package:spotshare/features/settings/presentation/providers/settings_providers.dart';
import 'package:spotshare/features/spot/domain/entities/spot_media.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_covers_preload_provider.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';

import '../../../../helpers/fake_connectivity.dart';
import '../../../../helpers/fake_preferences_repository.dart';
import '../../../../helpers/fake_spot_repository.dart';
import '../../../../helpers/spot_fixtures.dart';

void main() {
  late FakeSpotRepository spots;
  late FakeConnectivity connectivity;
  late List<String> downloaded;

  setUp(() {
    spots = FakeSpotRepository(
      recent: [
        buildSpot(
          id: 'a',
          media: const [
            SpotPhoto(url: 'a1'),
            SpotPhoto(url: 'a2'),
          ],
        ),
        buildSpot(
          id: 'b',
          media: const [SpotPhoto(url: 'b1')],
        ),
      ],
    );
    downloaded = [];
  });

  Future<void> start({
    required bool online,
    ImageDownloader? download,
    PhotoDownloadPreference preference = PhotoDownloadPreference.wifiOnly,
  }) async {
    connectivity = FakeConnectivity(online: online);
    final container = ProviderContainer(
      overrides: [
        spotRepositoryProvider.overrideWithValue(spots),
        connectivityProvider.overrideWithValue(connectivity),
        preferencesRepositoryProvider.overrideWithValue(
          FakePreferencesRepository(AppPreferences(photoDownload: preference)),
        ),
        imageDownloaderProvider.overrideWithValue(
          download ?? (url) async => downloaded.add(url),
        ),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(spots.dispose);
    container.listen(spotCoversPreloadProvider, (_, _) {});
    await pumpEventQueue();
  }

  test('en Wi-Fi, télécharge la première photo de chaque spot', () async {
    await start(online: true);

    expect(downloaded, ['a1', 'b1']);
  });

  test('sans réseau ne télécharge rien, puis reprend en Wi-Fi', () async {
    await start(online: false);
    expect(downloaded, isEmpty);

    connectivity.setOnline(true);
    await pumpEventQueue();

    expect(downloaded, ['a1', 'b1']);
  });

  test('en données mobiles, seulement si « Toujours » est choisi', () async {
    await start(online: false);
    connectivity.emit([ConnectivityResult.mobile]);
    await pumpEventQueue();
    expect(downloaded, isEmpty);

    await start(online: false, preference: PhotoDownloadPreference.always);
    connectivity.emit([ConnectivityResult.mobile]);
    await pumpEventQueue();
    expect(downloaded, ['a1', 'b1']);
  });

  test('« Jamais » : rien, même en Wi-Fi', () async {
    await start(online: true, preference: PhotoDownloadPreference.never);

    expect(downloaded, isEmpty);
  });

  test('une image en échec n\'arrête pas les suivantes', () async {
    await start(
      online: true,
      download: (url) async {
        if (url == 'a1') throw Exception('404');
        downloaded.add(url);
      },
    );

    expect(downloaded, ['b1']);
  });

  test('un spot reçu plus tard est téléchargé aussi', () async {
    await start(online: true);

    spots.emitRecent([
      buildSpot(
        id: 'c',
        media: const [SpotPhoto(url: 'c1')],
      ),
    ]);
    await pumpEventQueue();

    expect(downloaded.last, 'c1');
  });
}
