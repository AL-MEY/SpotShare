import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/router/app_router.dart';

import 'fake_auth_repository.dart';
import 'fake_geocoding_repository.dart';
import 'fake_location_repository.dart';
import 'fake_spot_editor_repository.dart';
import 'fake_spot_repository.dart';
import 'pump_app.dart';

// Ouvre le formulaire de spot par-dessus la carte, comme le fait l'app : création, ou édition de [spotId].
Future<ProviderContainer> pumpEditor(
  WidgetTester tester, {
  String? spotId,
  FakeAuthRepository? auth,
  FakeSpotRepository? spots,
  FakeSpotEditorRepository? editor,
  FakeGeocodingRepository? geocoding,
  FakeLocationRepository? location,
  bool online = true,
  List<Override> overrides = const [],
}) async {
  final container = await pumpApp(
    tester,
    auth: auth ?? FakeAuthRepository(FakeAuthRepository.user),
    spots: spots,
    editor: editor,
    geocoding: geocoding,
    location: location,
    online: online,
    overrides: overrides,
  );
  await tester.pumpAndSettle();
  unawaited(
    container
        .read(routerProvider)
        .push(
          spotId == null ? AppRoutes.spotCreate : AppRoutes.spotEdit(spotId),
        ),
  );
  await tester.pumpAndSettle();
  return container;
}

// Le formulaire défile : fait venir le widget à l'écran avant de le toucher.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}
