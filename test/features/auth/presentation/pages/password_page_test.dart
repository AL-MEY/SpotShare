import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:spotshare/features/auth/presentation/pages/password_page.dart';
import 'package:spotshare/features/map/presentation/pages/map_page.dart';

import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/fake_spot_repository.dart';
import '../../../../helpers/pump_app.dart';

Future<void> _openPassword(WidgetTester tester, FakeAuthRepository auth) async {
  final spots = FakeSpotRepository();
  addTearDown(spots.dispose);
  final container = await pumpApp(tester, auth: auth, spots: spots);
  final router = container.read(routerProvider)..go(AppRoutes.auth);
  await tester.pumpAndSettle();
  unawaited(router.push(AppRoutes.authPassword, extra: 'a@spotshare.app'));
  await tester.pumpAndSettle();
}

Future<void> _submit(WidgetTester tester, String password) async {
  await tester.enterText(find.byType(TextFormField), password);
  await tester.tap(find.text('Continuer'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('refuse un mot de passe vide', (tester) async {
    await _openPassword(tester, FakeAuthRepository());

    await _submit(tester, '');

    expect(find.text('Saisis ton mot de passe.'), findsOneWidget);
    expect(find.byType(PasswordPage), findsOneWidget);
  });

  testWidgets('coche les règles au fil de la saisie', (tester) async {
    await _openPassword(tester, FakeAuthRepository());

    await tester.enterText(find.byType(TextFormField), 'Spots2026');
    await tester.pump();

    expect(find.text('Bon'), findsOneWidget);
    expect(
      tester.getSemantics(find.text('8 caractères minimum')),
      matchesSemantics(hasCheckedState: true, isChecked: true),
    );
  });

  testWidgets('un compte existant se connecte et arrive sur l’accueil', (
    tester,
  ) async {
    await _openPassword(tester, FakeAuthRepository());

    await _submit(tester, 'ancien');

    expect(find.byType(MapPage), findsOneWidget);
  });

  testWidgets('affiche la bottom sheet sur un mot de passe incorrect', (
    tester,
  ) async {
    final auth = FakeAuthRepository()
      ..failure = const InvalidCredentialsFailure();
    await _openPassword(tester, auth);

    await _submit(tester, 'Spots2026');

    expect(find.text('Identifiants incorrects'), findsOneWidget);
  });

  testWidgets(
    'cache le mot de passe oublié tant qu’aucun mot de passe n’est refusé',
    (tester) async {
      await _openPassword(tester, FakeAuthRepository());

      expect(find.text('Mot de passe oublié ?'), findsNothing);
    },
  );

  testWidgets('ouvre le mot de passe oublié avec l’e-mail pré-rempli', (
    tester,
  ) async {
    final auth = FakeAuthRepository()
      ..failure = const InvalidCredentialsFailure();
    await _openPassword(tester, auth);
    await _submit(tester, 'Spots2026');
    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Mot de passe oublié ?'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mot de passe oublié ?'));
    await tester.pumpAndSettle();

    expect(find.byType(ForgotPasswordPage), findsOneWidget);
    expect(find.text('a@spotshare.app'), findsOneWidget);
  });
}
