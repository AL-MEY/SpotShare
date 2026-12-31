import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/auth/presentation/pages/welcome_page.dart';
import 'package:spotshare/features/map/presentation/providers/startup_ready_provider.dart';
import 'package:spotshare/features/map/presentation/widgets/app_splash.dart';
import 'package:spotshare/features/map/presentation/widgets/splash_pin.dart';

import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  Future<void> wait(WidgetTester tester, Duration duration) async {
    const frame = Duration(milliseconds: 50);
    for (var t = Duration.zero; t < duration; t += frame) {
      await tester.pump(frame);
    }
  }

  testWidgets('déconnecté : joue l’animation puis montre l’accueil', (
    tester,
  ) async {
    await pumpApp(tester, showSplash: true);
    await wait(tester, const Duration(seconds: 1));
    expect(find.byType(SplashPin), findsOneWidget);

    await wait(tester, const Duration(seconds: 1));
    expect(find.byType(SplashPin), findsNothing);
    expect(find.byType(WelcomePage), findsOneWidget);
  });

  testWidgets('connecté : se ferme quand les spots sont chargés', (
    tester,
  ) async {
    await pumpApp(
      tester,
      auth: FakeAuthRepository(FakeAuthRepository.user),
      showSplash: true,
    );
    await wait(tester, const Duration(seconds: 2));

    expect(find.byType(SplashPin), findsNothing);
  });

  testWidgets('chargement sans fin : se ferme après la durée maximale', (
    tester,
  ) async {
    await pumpApp(
      tester,
      showSplash: true,
      overrides: [startupReadyProvider.overrideWithValue(false)],
    );
    await wait(tester, AppSplash.maxDuration - const Duration(seconds: 1));
    expect(find.byType(SplashPin), findsOneWidget);

    await wait(tester, const Duration(seconds: 2));
    expect(find.byType(SplashPin), findsNothing);
  });
}
