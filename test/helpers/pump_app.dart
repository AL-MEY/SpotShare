import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/app.dart';
import 'package:spotshare/core/images/app_image_cache.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/map/presentation/location_picker.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/map/presentation/providers/map_zone_providers.dart';
import 'package:spotshare/features/profile/presentation/providers/profile_providers.dart';
import 'package:spotshare/features/settings/presentation/providers/settings_providers.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/pending_spot_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

import 'fake_auth_repository.dart';
import 'fake_connectivity.dart';
import 'fake_favorite_repository.dart';
import 'fake_geocoding_repository.dart';
import 'fake_location_picker.dart';
import 'fake_location_repository.dart';
import 'fake_map_zone_repository.dart';
import 'fake_pending_spot_repository.dart';
import 'fake_preferences_repository.dart';
import 'fake_profile_repository.dart';
import 'fake_spot_editor_repository.dart';
import 'fake_spot_map.dart';
import 'fake_spot_repository.dart';

Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  AppLocale locale = AppLocale.fr,
  FakeAuthRepository? auth,
  FakeProfileRepository? profile,
  FakeSpotRepository? spots,
  FakeLocationRepository? location,
  FakeSpotEditorRepository? editor,
  FakeGeocodingRepository? geocoding,
  FakePendingSpotRepository? pending,
  FakeConnectivity? connectivity,
  FakeFavoriteRepository? favorites,
  FakePreferencesRepository? preferences,
  FakeMapZoneRepository? zones,
  bool online = true,
  bool showSplash = false,
  List<Override> overrides = const [],
}) async {
  final authRepository = auth ?? FakeAuthRepository();
  final profileRepository = profile ?? FakeProfileRepository();
  addTearDown(authRepository.dispose);
  addTearDown(profileRepository.dispose);
  final spotRepository = spots ?? FakeSpotRepository();
  addTearDown(spotRepository.dispose);
  final pendingRepository = pending ?? FakePendingSpotRepository();
  addTearDown(pendingRepository.dispose);
  final favoriteRepository = favorites ?? FakeFavoriteRepository();
  addTearDown(favoriteRepository.dispose);
  final zoneRepository = zones ?? FakeMapZoneRepository();
  addTearDown(zoneRepository.finish);
  await tester.runAsync(() => LocaleSettings.setLocale(locale));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(authRepository),
        profileRepositoryProvider.overrideWithValue(profileRepository),
        spotRepositoryProvider.overrideWithValue(spotRepository),
        locationRepositoryProvider.overrideWithValue(
          location ?? FakeLocationRepository(),
        ),
        locationPickerBuilderProvider.overrideWithValue(
          FakeLocationPicker.builder,
        ),
        spotMapBuilderProvider.overrideWithValue(
          (context, center, bottomInset) => FakeSpotMap(center: center),
        ),
        connectivityProvider.overrideWithValue(
          connectivity ?? FakeConnectivity(online: online),
        ),
        spotEditorRepositoryProvider.overrideWithValue(
          editor ?? FakeSpotEditorRepository(),
        ),
        geocodingRepositoryProvider.overrideWithValue(
          geocoding ?? FakeGeocodingRepository(),
        ),
        pendingSpotRepositoryProvider.overrideWithValue(pendingRepository),
        // Pas de téléchargement en test.
        imageDownloaderProvider.overrideWithValue((_) async {}),
        mapZoneRepositoryProvider.overrideWithValue(zoneRepository),
        favoriteRepositoryProvider.overrideWithValue(favoriteRepository),
        preferencesRepositoryProvider.overrideWithValue(
          preferences ?? FakePreferencesRepository(),
        ),
        // La langue du test est fixée plus haut (locale) : les réglages ne la changent pas.
        languageApplierProvider.overrideWithValue(applyTestLanguage),
        ...overrides,
      ],
      child: TranslationProvider(child: SpotShareApp(showSplash: showSplash)),
    ),
  );
  return ProviderScope.containerOf(tester.element(find.byType(SpotShareApp)));
}
