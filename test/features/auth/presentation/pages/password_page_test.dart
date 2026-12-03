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

Future<void> _open(
  WidgetTester tester,
  FakeAuthRepository auth, {
  String route = AppRoutes.authPassword,
}) async {
  final spots = FakeSpotRepository();
  addTearDown(spots.dispose);
  final container = await pumpApp(tester, auth: auth, spots: spots);
  final router = container.read(routerProvider)..go(AppRoutes.auth);
  await tester.pumpAndSettle();
  unawaited(router.push(route, extra: 'a@spotshare.app'));
  await tester.pumpAndSettle();
}

Future<void> _submit(
  WidgetTester tester,
  String password,
  String button,
) async {
  await tester.enterText(find.byType(TextFormField), password);
  await tester.tap(find.text(button));
  await tester.pumpAndSettle();
}

void main() {
  group('connexion', () {
    testWidgets('refuse un mot de passe vide', (tester) async {
      await _open(tester, FakeAuthRepository());

      await _submit(tester, '', 'Se connecter');

      expect(find.text('Saisis ton mot de passe.'), findsOneWidget);
      expect(find.byType(PasswordPage), findsOneWidget);
    });

    testWidgets('n’affiche pas les règles de création', (tester) async {
      await _open(tester, FakeAuthRepository());

      expect(find.text('Te revoilà !'), findsOneWidget);
      expect(find.text('8 caractères minimum'), findsNothing);
    });

    testWidgets('se connecte et arrive sur l’accueil', (tester) async {
      await _open(tester, FakeAuthRepository());

      await _submit(tester, 'ancien', 'Se connecter');

      expect(find.byType(MapPage), findsOneWidget);
    });

    testWidgets('affiche la bottom sheet sur un mot de passe incorrect', (
      tester,
    ) async {
      final auth = FakeAuthRepository()
        ..failure = const InvalidCredentialsFailure();
      await _open(tester, auth);

      await _submit(tester, 'Spots2026', 'Se connecter');

      expect(find.text('Identifiants incorrects'), findsOneWidget);
    });

    testWidgets('ouvre le mot de passe oublié avec l’e-mail pré-rempli', (
      tester,
    ) async {
      await _open(tester, FakeAuthRepository());

      await tester.tap(find.text('Mot de passe oublié ?'));
      await tester.pumpAndSettle();

      expect(find.byType(ForgotPasswordPage), findsOneWidget);
      expect(find.text('a@spotshare.app'), findsOneWidget);
    });
  });

  group('création', () {
    testWidgets('coche les règles au fil de la saisie', (tester) async {
      await _open(tester, FakeAuthRepository(), route: AppRoutes.authSignUp);

      await tester.enterText(find.byType(TextFormField), 'Spots2026');
      await tester.pump();

      expect(find.text('Crée ton compte'), findsOneWidget);
      expect(find.text('Mot de passe oublié ?'), findsNothing);
      expect(find.text('Bon'), findsOneWidget);
      expect(
        tester.getSemantics(find.text('8 caractères minimum')),
        matchesSemantics(hasCheckedState: true, isChecked: true),
      );
    });

    testWidgets('refuse un mot de passe trop faible', (tester) async {
      await _open(tester, FakeAuthRepository(), route: AppRoutes.authSignUp);

      await _submit(tester, 'court', 'Créer mon compte');

      expect(find.byType(PasswordPage), findsOneWidget);
      expect(find.byType(MapPage), findsNothing);
    });

    testWidgets('crée le compte et quitte l’écran', (tester) async {
      await _open(tester, FakeAuthRepository(), route: AppRoutes.authSignUp);

      await _submit(tester, 'Spots2026', 'Créer mon compte');

      expect(find.byType(PasswordPage), findsNothing);
    });
  });
}
