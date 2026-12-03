import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/features/auth/presentation/pages/email_page.dart';
import 'package:spotshare/features/auth/presentation/pages/password_page.dart';
import 'package:spotshare/features/map/presentation/pages/map_page.dart';

import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/fake_spot_repository.dart';
import '../../../../helpers/pump_app.dart';

Future<void> _openEmail(WidgetTester tester, FakeAuthRepository auth) async {
  final spots = FakeSpotRepository();
  addTearDown(spots.dispose);
  final container = await pumpApp(tester, auth: auth, spots: spots);
  container.read(routerProvider).go(AppRoutes.auth);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('refuse un e-mail invalide', (tester) async {
    await _openEmail(tester, FakeAuthRepository());

    await tester.enterText(find.byType(TextFormField), 'pas-un-email');
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();

    expect(find.text('Saisis un e-mail valide.'), findsOneWidget);
    expect(find.byType(EmailPage), findsOneWidget);
  });

  testWidgets('passe au mot de passe avec l’e-mail saisi, Modifier y revient', (
    tester,
  ) async {
    await _openEmail(tester, FakeAuthRepository());

    await tester.enterText(find.byType(TextFormField), ' a@spotshare.app ');
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();

    expect(find.byType(PasswordPage), findsOneWidget);
    expect(find.text('a@spotshare.app'), findsOneWidget);

    await tester.tap(find.text('Modifier'));
    await tester.pumpAndSettle();
    expect(find.byType(EmailPage), findsOneWidget);
  });

  testWidgets('la connexion Google mène à l’accueil', (tester) async {
    await _openEmail(tester, FakeAuthRepository());

    await tester.tap(find.text('Continuer avec Google'));
    await tester.pumpAndSettle();

    expect(find.byType(MapPage), findsOneWidget);
  });

  testWidgets('affiche la bottom sheet quand Google échoue', (tester) async {
    await _openEmail(
      tester,
      FakeAuthRepository()..failure = const NetworkFailure(),
    );

    await tester.tap(find.text('Continuer avec Google'));
    await tester.pumpAndSettle();

    expect(find.text('Pas de connexion'), findsOneWidget);
  });

  testWidgets('le mot de passe sans e-mail renvoie à sa saisie', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container.read(routerProvider).go(AppRoutes.authPassword);
    await tester.pumpAndSettle();

    expect(find.byType(EmailPage), findsOneWidget);
  });
}
