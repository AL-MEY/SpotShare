import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/theme/app_theme_impl.dart';
import 'package:spotshare/core/widgets/error_bottom_sheet.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/domain/entities/spot_review.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/my_review_card.dart';
import 'package:spotshare/features/spot/presentation/widgets/reply_composer.dart';
import 'package:spotshare/features/spot/presentation/widgets/reply_tile.dart';
import 'package:spotshare/i18n/strings.g.dart';

import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/fake_connectivity.dart';
import '../../../../helpers/fake_review_repository.dart';
import '../../../../helpers/fake_spot_author_repository.dart';
import '../../../../helpers/spot_fixtures.dart';

void main() {
  late FakeReviewRepository reviews;

  Future<void> pumpCard(
    WidgetTester tester, {
    SpotReview? mine,
    String spotAuthorId = 'other',
    bool online = true,
    bool loading = false,
    Failure? failure,
  }) async {
    reviews = FakeReviewRepository()
      ..myReviewPending = loading
      ..failure = failure;
    reviews.emitMyReview(mine);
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
                child: MyReviewCard(spot: buildSpot(authorId: spotAuthorId)),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  SpotReview myReview({
    String text = 'Top',
    DateTime? updatedAt,
    int replyCount = 0,
  }) => buildReview(
    authorId: 'uid',
    rating: 3,
    text: text,
    updatedAt: updatedAt,
    replyCount: replyCount,
  );

  Finder inDialog(String label) => find.descendant(
    of: find.byType(AlertDialog),
    matching: find.widgetWithText(TextButton, label),
  );

  testWidgets('affiche l’éditeur quand il n’y a pas encore d’avis', (
    tester,
  ) async {
    await pumpCard(tester);

    expect(find.text('Publier'), findsOneWidget);
    expect(find.text('Ton avis'), findsNothing);
  });

  testWidgets('affiche l’avis puis le pré-remplit avec Modifier', (
    tester,
  ) async {
    await pumpCard(tester, mine: myReview());

    expect(find.text('Ton avis'), findsOneWidget);
    expect(find.text('Top'), findsOneWidget);

    await tester.tap(find.text('Modifier'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.star), findsNWidgets(3));
    expect(find.widgetWithText(TextField, 'Top'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Top du top');
    await tester.tap(find.text('Mettre à jour'));
    await tester.pumpAndSettle();
    expect(reviews.saved, [(rating: 3, text: 'Top du top', isNew: false)]);
    expect(find.text('Modifier'), findsOneWidget);
  });

  testWidgets('Annuler referme l’éditeur sans écrire', (tester) async {
    await pumpCard(tester, mine: myReview());

    await tester.tap(find.text('Modifier'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    expect(find.text('Modifier'), findsOneWidget);
    expect(reviews.saved, isEmpty);
  });

  testWidgets('affiche (modifié) pour un avis édité', (tester) async {
    await pumpCard(tester, mine: myReview(updatedAt: DateTime(2026, 11, 5)));

    expect(find.textContaining('(modifié)'), findsOneWidget);
  });

  testWidgets('n’affiche pas (modifié) pour un avis jamais édité', (
    tester,
  ) async {
    await pumpCard(tester, mine: myReview());

    expect(find.textContaining('(modifié)'), findsNothing);
  });

  testWidgets('Supprimer puis confirmer supprime l’avis', (tester) async {
    await pumpCard(tester, mine: myReview());

    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    expect(find.text('Supprimer ton avis ?'), findsOneWidget);
    await tester.tap(inDialog('Supprimer'));
    await tester.pumpAndSettle();

    expect(reviews.deletedReviews, ['uid']);
  });

  testWidgets('Supprimer puis annuler ne supprime rien', (tester) async {
    await pumpCard(tester, mine: myReview());

    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    await tester.tap(inDialog('Annuler'));
    await tester.pumpAndSettle();

    expect(reviews.deletedReviews, isEmpty);
  });

  testWidgets('auteur du spot : texte explicatif sans étoiles', (tester) async {
    await pumpCard(tester, spotAuthorId: 'uid');

    expect(
      find.text(
        'C’est ton spot : tu ne peux pas lui donner d’avis, mais tu peux répondre aux avis.',
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.star_border), findsNothing);
    expect(find.text('Publier'), findsNothing);
  });

  testWidgets('hors ligne : Publier est désactivé', (tester) async {
    await pumpCard(tester, online: false);

    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Publier'))
          .onPressed,
      isNull,
    );
  });

  testWidgets('hors ligne : l’éditeur explique pourquoi Publier est inactif', (
    tester,
  ) async {
    await pumpCard(tester, online: false);

    expect(
      find.text('Hors connexion, certaines données peuvent être anciennes.'),
      findsOneWidget,
    );
  });

  testWidgets('en ligne : pas de mention hors connexion', (tester) async {
    await pumpCard(tester, mine: myReview());

    expect(find.textContaining('Hors connexion'), findsNothing);
  });

  testWidgets('hors ligne : Modifier et Supprimer sont désactivés', (
    tester,
  ) async {
    await pumpCard(tester, mine: myReview(), online: false);

    expect(
      find.text('Hors connexion, certaines données peuvent être anciennes.'),
      findsOneWidget,
    );

    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'Modifier'))
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'Supprimer'))
          .onPressed,
      isNull,
    );
  });

  testWidgets('n’affiche aucun éditeur tant que l’avis charge', (tester) async {
    await pumpCard(tester, loading: true);

    expect(find.text('Publier'), findsNothing);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('affiche l’erreur de chargement sans éditeur', (tester) async {
    await pumpCard(tester, failure: const NetworkFailure());

    expect(find.text('Publier'), findsNothing);
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(Text), findsOneWidget);
  });

  testWidgets('mon avis avec 2 réponses affiche son fil une fois déplié', (
    tester,
  ) async {
    await pumpCard(tester, mine: myReview(replyCount: 2));
    reviews.emitReplies('uid', [
      buildReply(id: '1', text: 'Première'),
      buildReply(id: '2', text: 'Seconde'),
    ]);

    await tester.tap(find.text('Voir les 2 réponses'));
    await tester.pumpAndSettle();

    expect(find.byType(ReplyTile), findsNWidgets(2));
    expect(find.text('Seconde'), findsOneWidget);
  });

  testWidgets('je peux répondre sous mon propre avis', (tester) async {
    await pumpCard(tester, mine: myReview());

    await tester.tap(find.text('Répondre'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(ReplyComposer),
        matching: find.byType(TextField),
      ),
      'Merci',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Envoyer'));
    await tester.pumpAndSettle();

    expect(reviews.addedReplies, [(reviewId: 'uid', text: 'Merci')]);
  });

  Future<void> tapStar(WidgetTester tester, int n) async {
    await tester.tap(
      find.byTooltip(n == 1 ? 'Donner 1 étoile' : 'Donner $n étoiles'),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('une publication refusée après l’affichage de l’avis montre '
      'une seule erreur', (tester) async {
    await pumpCard(tester);
    final gate = Completer<void>();
    reviews
      ..latencyCompensation = true
      ..gate = gate
      ..failure = const PermissionFailure();

    await tapStar(tester, 4);
    await tester.tap(find.widgetWithText(FilledButton, 'Publier'));
    await tester.pumpAndSettle();
    // Compensation de latence : l'avis s'affiche et l'éditeur disparaît.
    expect(find.text('Ton avis'), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();

    expect(find.byType(ErrorBottomSheet), findsOneWidget);
    expect(find.text('Publier'), findsOneWidget);
  });

  testWidgets('une suppression refusée montre une seule erreur', (
    tester,
  ) async {
    await pumpCard(tester, mine: myReview());
    reviews.failure = const PermissionFailure();

    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    await tester.tap(inDialog('Supprimer'));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorBottomSheet), findsOneWidget);
  });
}
