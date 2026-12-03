import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/features/map/presentation/pages/map_page.dart';

import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/fake_location_repository.dart';
import '../../../../helpers/fake_spot_repository.dart';
import '../../../../helpers/pump_app.dart';

Future<void> _openLocation(
  WidgetTester tester,
  FakeLocationRepository location,
) async {
  final spots = FakeSpotRepository();
  addTearDown(spots.dispose);
  final container = await pumpApp(
    tester,
    auth: FakeAuthRepository(FakeAuthRepository.user),
    location: location,
    spots: spots,
  );
  container.read(routerProvider).go(AppRoutes.onboardingLocation);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('demande la position puis ouvre la carte', (tester) async {
    final location = FakeLocationRepository();
    await _openLocation(tester, location);

    await tester.tap(find.text('Activer la localisation'));
    await tester.pumpAndSettle();

    expect(location.requests, greaterThanOrEqualTo(1));
    expect(find.byType(MapPage), findsOneWidget);
  });

  testWidgets('un refus ouvre quand même la carte', (tester) async {
    final location = FakeLocationRepository(
      failure: const LocationDeniedFailure(),
    );
    await _openLocation(tester, location);

    await tester.tap(find.text('Activer la localisation'));
    await tester.pumpAndSettle();

    expect(find.byType(MapPage), findsOneWidget);
  });

  testWidgets('Plus tard ouvre la carte sans demander la position', (
    tester,
  ) async {
    final location = FakeLocationRepository();
    await _openLocation(tester, location);

    await tester.tap(find.text('Plus tard'));
    await tester.pumpAndSettle();

    expect(find.byType(MapPage), findsOneWidget);
  });
}
