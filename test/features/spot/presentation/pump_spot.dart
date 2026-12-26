import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/providers/external_url_provider.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';

import '../../../helpers/fake_auth_repository.dart';
import '../../../helpers/fake_connectivity.dart';
import '../../../helpers/fake_favorite_repository.dart';
import '../../../helpers/fake_location_repository.dart';
import '../../../helpers/fake_review_repository.dart';
import '../../../helpers/fake_spot_author_repository.dart';
import '../../../helpers/fake_spot_repository.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/spot_fixtures.dart';

class SpotTestBed {
  SpotTestBed({
    Spot? spot,
    FakeReviewRepository? reviews,
    FakeFavoriteRepository? favorites,
    FakeLocationRepository? location,
    FakeSpotAuthorRepository? authors,
  }) : spots = FakeSpotRepository(spot: spot ?? buildSpot()),
       reviews = reviews ?? FakeReviewRepository(),
       favorites = favorites ?? FakeFavoriteRepository(),
       location = location ?? FakeLocationRepository(),
       authors = authors ?? FakeSpotAuthorRepository();

  final FakeSpotRepository spots;
  final FakeReviewRepository reviews;
  final FakeFavoriteRepository favorites;
  final FakeLocationRepository location;
  final FakeSpotAuthorRepository authors;
  final launched = <Uri>[];
  late ProviderContainer container;

  Future<void> pump(
    WidgetTester tester, {
    String? location,
    bool online = true,
    FakeConnectivity? connectivity,
    List<Override> overrides = const [],
  }) async {
    addTearDown(spots.dispose);
    addTearDown(reviews.dispose);
    addTearDown(authors.dispose);
    container = await pumpApp(
      tester,
      auth: FakeAuthRepository(FakeAuthRepository.user),
      spots: spots,
      favorites: favorites,
      location: this.location,
      online: online,
      connectivity: connectivity,
      overrides: [
        reviewRepositoryProvider.overrideWithValue(reviews),
        spotAuthorRepositoryProvider.overrideWithValue(authors),
        externalUrlLauncherProvider.overrideWithValue((url) async {
          launched.add(url);
          return true;
        }),
        ...overrides,
      ],
    );
    await tester.pumpAndSettle();
    if (location != null) await go(tester, location);
  }

  Future<void> go(WidgetTester tester, String location) async {
    container.read(routerProvider).go(location);
    await tester.pumpAndSettle();
  }
}

void setSurface(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Finder inPage<T>(Finder finder) =>
    find.descendant(of: find.byType(T), matching: finder);
