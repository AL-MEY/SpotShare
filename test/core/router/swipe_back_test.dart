import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/features/auth/presentation/pages/email_page.dart';
import 'package:spotshare/features/auth/presentation/pages/welcome_page.dart';
import 'package:spotshare/features/profile/presentation/pages/profile_edit_page.dart';
import 'package:spotshare/features/profile/presentation/pages/profile_page.dart';
import 'package:spotshare/features/settings/presentation/pages/settings_page.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/pump_app.dart';

// Fichier à part : le thème garde la plateforme de sa première lecture, ici iOS pour tous les tests.
void main() {
  final iOS = TargetPlatformVariant.only(TargetPlatform.iOS);

  Future<void> push(
    WidgetTester tester,
    ProviderContainer container,
    String location,
  ) async {
    container.read(routerProvider).push<void>(location).ignore();
    await tester.pumpAndSettle();
  }

  Future<void> swipeBack(WidgetTester tester) async {
    await tester.dragFrom(const Offset(5, 300), const Offset(600, 0));
    await tester.pumpAndSettle();
  }

  for (final (route, page) in [
    (AppRoutes.profileSettings, SettingsPage),
    (AppRoutes.profileEdit, ProfileEditPage),
  ]) {
    testWidgets('glisser depuis la gauche ferme $page', (tester) async {
      final container = await pumpApp(
        tester,
        auth: FakeAuthRepository(FakeAuthRepository.user),
      );
      await tester.pumpAndSettle();
      container.read(routerProvider).go(AppRoutes.profile);
      await tester.pumpAndSettle();
      await push(tester, container, route);
      expect(find.byType(page), findsOneWidget);

      await swipeBack(tester);

      expect(find.byType(page), findsNothing);
      expect(find.byType(ProfilePage), findsOneWidget);
    }, variant: iOS);
  }

  testWidgets('glisser depuis la gauche ferme la saisie de l’e-mail', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    await tester.pumpAndSettle();
    await push(tester, container, AppRoutes.auth);
    expect(find.byType(EmailPage), findsOneWidget);

    await swipeBack(tester);

    expect(find.byType(EmailPage), findsNothing);
    expect(find.byType(WelcomePage), findsOneWidget);
  }, variant: iOS);
}
