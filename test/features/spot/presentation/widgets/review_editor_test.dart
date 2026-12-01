import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/theme/app_theme_impl.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_editor.dart';
import 'package:spotshare/i18n/strings.g.dart';

import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/fake_connectivity.dart';
import '../../../../helpers/fake_review_repository.dart';
import '../../../../helpers/fake_spot_author_repository.dart';
import '../../../../helpers/spot_fixtures.dart';

void main() {
  late FakeReviewRepository reviews;

  Future<void> pumpEditor(
    WidgetTester tester, {
    ReviewEditor? editor,
    bool online = true,
  }) async {
    reviews = FakeReviewRepository();
    final auth = FakeAuthRepository(FakeAuthRepository.user);
    final authors = FakeSpotAuthorRepository();
    addTearDown(reviews.dispose);
    addTearDown(auth.dispose);
    addTearDown(authors.dispose);
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.fr));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          reviewRepositoryProvider.overrideWithValue(reviews),
          spotAuthorRepositoryProvider.overrideWithValue(authors),
          connectivityProvider.overrideWithValue(
            FakeConnectivity(online: online),
          ),
        ],
        child: TranslationProvider(
          child: MaterialApp(
            theme: lightTheme,
            locale: const Locale('fr'),
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: Scaffold(
              body: SingleChildScrollView(
                child: editor ?? const ReviewEditor(spotId: spotId),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder publish() => find.widgetWithText(FilledButton, 'Publier');

  Future<void> tapStar(WidgetTester tester, int n) async {
    await tester.tap(
      find.byTooltip(n == 1 ? 'Donner 1 étoile' : 'Donner $n étoiles'),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('désactive Publier sans note', (tester) async {
    await pumpEditor(tester);

    expect(tester.widget<FilledButton>(publish()).onPressed, isNull);
  });

  testWidgets('publie 4 étoiles sans message avec isNew vrai', (tester) async {
    await pumpEditor(tester);

    await tapStar(tester, 4);
    await tester.tap(publish());
    await tester.pumpAndSettle();

    expect(
      reviews.saved.map(
        (s) => (rating: s.rating, text: s.text, isNew: s.isNew),
      ),
      [(rating: 4, text: '', isNew: true)],
    );
  });

  testWidgets('envoie la dernière note choisie (3 puis 5)', (tester) async {
    await pumpEditor(tester);

    await tapStar(tester, 3);
    await tapStar(tester, 5);
    await tester.tap(publish());
    await tester.pumpAndSettle();

    expect(reviews.saved.single.rating, 5);
  });

  testWidgets('deux taps rapides sur Publier ne font qu’une écriture', (
    tester,
  ) async {
    await pumpEditor(tester);
    final gate = Completer<void>();
    reviews.gate = gate;

    await tapStar(tester, 4);
    await tester.tap(publish());
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    gate.complete();
    await tester.pumpAndSettle();

    expect(reviews.saved, hasLength(1));
  });

  testWidgets('refuse un message de 501 caractères', (tester) async {
    await pumpEditor(tester);

    await tapStar(tester, 4);
    await tester.enterText(find.byType(TextField), 'a' * 501);
    await tester.pumpAndSettle();
    expect(find.text('500 caractères maximum.'), findsOneWidget);
    await tester.tap(publish());
    await tester.pumpAndSettle();

    expect(reviews.saved, isEmpty);
  });

  testWidgets('pré-remplit avec l’avis existant et envoie isNew faux', (
    tester,
  ) async {
    await pumpEditor(
      tester,
      editor: ReviewEditor(
        spotId: spotId,
        initial: buildReview(rating: 2, text: 'Bof'),
      ),
    );

    expect(find.text('Bof'), findsOneWidget);
    expect(find.byIcon(Icons.star), findsNWidgets(2));
    await tapStar(tester, 3);
    await tester.tap(find.widgetWithText(FilledButton, 'Mettre à jour'));
    await tester.pumpAndSettle();

    expect(
      reviews.saved.map(
        (s) => (rating: s.rating, text: s.text, isNew: s.isNew),
      ),
      [(rating: 3, text: 'Bof', isNew: false)],
    );
  });

  testWidgets('mettre à jour sans changement n’écrit rien et appelle onDone', (
    tester,
  ) async {
    var done = 0;
    await pumpEditor(
      tester,
      editor: ReviewEditor(
        spotId: spotId,
        initial: buildReview(rating: 2, text: 'Bof'),
        onDone: () => done++,
      ),
    );

    await tester.enterText(find.byType(TextField), '  Bof  ');
    await tester.tap(find.widgetWithText(FilledButton, 'Mettre à jour'));
    await tester.pumpAndSettle();

    expect(reviews.saved, isEmpty);
    expect(done, 1);
  });

  testWidgets('appelle onDone après l’envoi et onDone via Annuler', (
    tester,
  ) async {
    var done = 0;
    await pumpEditor(
      tester,
      editor: ReviewEditor(
        spotId: spotId,
        initial: buildReview(),
        onDone: () => done++,
      ),
    );

    await tester.enterText(find.byType(TextField), 'Encore mieux');
    await tester.tap(find.widgetWithText(FilledButton, 'Mettre à jour'));
    await tester.pumpAndSettle();
    expect(done, 1);

    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(done, 2);
    expect(reviews.saved, hasLength(1));
  });

  testWidgets('désactive Publier hors ligne', (tester) async {
    await pumpEditor(tester, online: false);

    await tapStar(tester, 4);

    expect(tester.widget<FilledButton>(publish()).onPressed, isNull);
  });
}
