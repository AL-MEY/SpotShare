import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/auth/presentation/pages/welcome_page.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/profile/presentation/pages/profile_setup_page.dart';
import 'package:spotshare/features/profile/presentation/pages/tastes_page.dart';

import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/fake_profile_repository.dart';
import '../../../../helpers/pump_app.dart';

Future<FakeProfileRepository> _pumpNewUser(WidgetTester tester) async {
  final profile = FakeProfileRepository(null);
  await pumpApp(
    tester,
    auth: FakeAuthRepository(FakeAuthRepository.user),
    profile: profile,
  );
  await tester.pumpAndSettle();
  return profile;
}

Future<void> _fill(WidgetTester tester, String name, String username) async {
  await tester.enterText(find.byType(TextFormField).at(0), name);
  await tester.enterText(find.byType(TextFormField).at(1), username);
  // Affiche le champ, laisse passer la pause, puis la réponse de disponibilité.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
}

Future<void> _submit(WidgetTester tester) async {
  await tester.tap(find.text('Continuer'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('un utilisateur sans profil arrive sur l’étape Profil', (
    tester,
  ) async {
    await _pumpNewUser(tester);

    expect(find.byType(ProfileSetupPage), findsOneWidget);
  });

  testWidgets('refuse un nom trop court et un nom d’utilisateur mal formé', (
    tester,
  ) async {
    final profile = await _pumpNewUser(tester);

    await _fill(tester, ' C ', 'Ca');
    await _submit(tester);

    expect(find.text('Au moins 2 caractères.'), findsOneWidget);
    expect(find.textContaining('De 3 à 20 caractères'), findsOneWidget);
    expect(profile.saved, isNull);
  });

  testWidgets('met le nom d’utilisateur en minuscules et dit s’il est libre', (
    tester,
  ) async {
    await _pumpNewUser(tester);

    await _fill(tester, 'Camille', 'Camille.Spots');

    expect(
      tester
          .widget<EditableText>(find.byType(EditableText).at(1))
          .controller
          .text,
      'camille.spots',
    );
    expect(find.text('Disponible'), findsOneWidget);

    await _fill(tester, 'Camille', 'pris');
    expect(find.text('Déjà pris'), findsOneWidget);
  });

  testWidgets('crée le profil puis passe aux goûts', (tester) async {
    final profile = await _pumpNewUser(tester);

    await _fill(tester, ' Camille ', 'camille.spots');
    await _submit(tester);

    expect(
      profile.saved,
      const UserProfile(
        id: 'uid',
        displayName: 'Camille',
        bio: '',
        username: 'camille.spots',
      ),
    );
    expect(find.byType(TastesPage), findsOneWidget);
  });

  testWidgets('affiche la bottom sheet si le nom vient d’être pris', (
    tester,
  ) async {
    await _pumpNewUser(tester);

    await _fill(tester, 'Camille', 'pris');
    await _submit(tester);

    expect(find.text('Nom d’utilisateur pris'), findsOneWidget);
    expect(find.byType(ProfileSetupPage), findsOneWidget);
  });

  testWidgets('affiche la bottom sheet si l’enregistrement échoue', (
    tester,
  ) async {
    final profile = await _pumpNewUser(tester);
    await _fill(tester, 'Camille', 'camille.spots');
    profile.failure = const NetworkFailure();

    await _submit(tester);

    expect(find.text('Pas de connexion'), findsOneWidget);
  });

  testWidgets('le retour déconnecte et ramène à l’accueil', (tester) async {
    await _pumpNewUser(tester);

    await tester.tap(find.byTooltip('Retour'));
    await tester.pumpAndSettle();

    expect(find.byType(WelcomePage), findsOneWidget);
  });
}
