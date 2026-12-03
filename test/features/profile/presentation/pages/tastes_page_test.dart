import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/features/onboarding/presentation/pages/location_permission_page.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';

import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/fake_profile_repository.dart';
import '../../../../helpers/pump_app.dart';

Future<FakeProfileRepository> _openTastes(WidgetTester tester) async {
  final profile = FakeProfileRepository();
  final container = await pumpApp(
    tester,
    auth: FakeAuthRepository(FakeAuthRepository.user),
    profile: profile,
  );
  container.read(routerProvider).go(AppRoutes.onboardingTastes);
  await tester.pumpAndSettle();
  return profile;
}

void main() {
  testWidgets(
    'n’enregistre qu’à partir de 2 thèmes, puis passe à la position',
    (tester) async {
      final profile = await _openTastes(tester);

      await tester.tap(find.text('Café'));
      await tester.pump();
      await tester.tap(find.text('Continuer · 1 thème'));
      await tester.pumpAndSettle();
      expect(profile.saved?.favoriteCategories, isEmpty);

      await tester.ensureVisible(find.text('Parc'));
      await tester.tap(find.text('Parc'));
      await tester.pump();
      await tester.tap(find.text('Continuer · 2 thèmes'));
      await tester.pumpAndSettle();

      expect(profile.saved?.favoriteCategories, [
        SpotCategory.cafe,
        SpotCategory.park,
      ]);
      expect(find.byType(LocationPermissionPage), findsOneWidget);
    },
  );

  testWidgets('Passer mène à la position sans rien enregistrer', (
    tester,
  ) async {
    final profile = await _openTastes(tester);

    await tester.tap(find.text('Passer'));
    await tester.pumpAndSettle();

    expect(profile.saved, FakeProfileRepository.profile);
    expect(find.byType(LocationPermissionPage), findsOneWidget);
  });
}
