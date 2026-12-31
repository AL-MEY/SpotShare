import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/theme/app_theme_impl.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/domain/entities/spot_review.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/reply_composer.dart';
import 'package:spotshare/features/spot/presentation/widgets/reply_tile.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_list.dart';
import 'package:spotshare/i18n/strings.g.dart';

import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/fake_connectivity.dart';
import '../../../../helpers/fake_review_repository.dart';
import '../../../../helpers/fake_spot_author_repository.dart';
import '../../../../helpers/fake_spot_repository.dart';
import '../../../../helpers/spot_fixtures.dart';

void main() {
  late FakeReviewRepository reviews;

  Future<void> pumpList(
    WidgetTester tester, {
    required List<SpotReview> initial,
    bool online = true,
    bool unknownAuthor = false,
    int ratingCount = 0,
  }) async {
    reviews = FakeReviewRepository(initial)..emitMyReview(null);
    final spots = FakeSpotRepository(spot: buildSpot(ratingCount: ratingCount));
    final auth = FakeAuthRepository(FakeAuthRepository.user);
    final authors = FakeSpotAuthorRepository(
      unknownAuthor ? null : FakeSpotAuthorRepository.author,
    );
    addTearDown(reviews.dispose);
    addTearDown(spots.dispose);
    addTearDown(auth.dispose);
    addTearDown(authors.dispose);
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.fr));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          spotRepositoryProvider.overrideWithValue(spots),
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
            home: const Scaffold(
              body: CustomScrollView(slivers: [ReviewList(spotId: spotId)]),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openThread(
    WidgetTester tester, [
    String label = 'Répondre',
  ]) async {
    await tester.tap(find.text(label).first);
    await tester.pumpAndSettle();
  }

  Finder field([int index = 0]) => find
      .descendant(
        of: find.byType(ReplyComposer),
        matching: find.byType(TextField),
      )
      .at(index);

  Finder send([int index = 0]) => find.byType(FilledButton).at(index);

  testWidgets('déplier affiche les réponses du plus ancien au plus récent', (
    tester,
  ) async {
    await pumpList(tester, initial: [buildReview(replyCount: 2)]);
    reviews.emitReplies('other', [
      buildReply(id: '1', text: 'Première'),
      buildReply(id: '2', text: 'Seconde'),
    ]);

    await openThread(tester, 'Voir les 2 réponses');

    expect(find.byType(ReplyTile), findsNWidgets(2));
    expect(
      tester.getTopLeft(find.text('Première')).dy,
      lessThan(tester.getTopLeft(find.text('Seconde')).dy),
    );
  });

  testWidgets('répondre «  Oui  » envoie Oui puis vide le champ', (
    tester,
  ) async {
    await pumpList(tester, initial: [buildReview()]);
    await openThread(tester);

    await tester.enterText(field(), '  Oui  ');
    await tester.tap(send());
    await tester.pumpAndSettle();

    expect(reviews.addedReplies, [(reviewId: 'other', text: 'Oui')]);
    expect(tester.widget<TextField>(field()).controller!.text, isEmpty);
  });

  testWidgets('une réponse vide affiche le message d’erreur', (tester) async {
    await pumpList(tester, initial: [buildReview()]);
    await openThread(tester);

    await tester.enterText(field(), '   ');
    await tester.tap(send());
    await tester.pumpAndSettle();

    expect(find.text('Écris quelque chose avant d’envoyer.'), findsOneWidget);
    expect(reviews.addedReplies, isEmpty);
  });

  testWidgets('deux taps rapides sur Envoyer ne produisent qu’un ajout', (
    tester,
  ) async {
    await pumpList(tester, initial: [buildReview()]);
    await openThread(tester);
    reviews.gate = Completer<void>();

    await tester.enterText(field(), 'Oui');
    await tester.tap(send());
    await tester.pump();
    await tester.tap(send(), warnIfMissed: false);
    await tester.pump();
    reviews.gate!.complete();
    await tester.pumpAndSettle();

    expect(reviews.addedReplies, hasLength(1));
  });

  testWidgets('le champ se vide sans attendre le serveur', (tester) async {
    await pumpList(tester, initial: [buildReview()]);
    await openThread(tester);
    reviews.gate = Completer<void>();

    await tester.enterText(field(), 'Oui');
    await tester.tap(send());
    await tester.pump();

    expect(tester.widget<TextField>(field()).controller!.text, isEmpty);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Écris quelque chose avant d’envoyer.'), findsNothing);
    reviews.gate!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('envoi refusé : le texte revient dans le champ', (tester) async {
    await pumpList(tester, initial: [buildReview()]);
    await openThread(tester);
    reviews.failure = const PermissionFailure();

    await tester.enterText(field(), 'Oui');
    await tester.tap(send());
    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(field()).controller!.text, 'Oui');
  });

  testWidgets('la poubelle n’est que sur mes réponses et supprime après '
      'confirmation', (tester) async {
    await pumpList(tester, initial: [buildReview(replyCount: 2)]);
    reviews.emitReplies('other', [
      buildReply(id: 'x', text: 'Pas moi'),
      buildReply(id: 'mine', authorId: 'uid', text: 'Moi'),
    ]);
    await openThread(tester, 'Voir les 2 réponses');

    expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Supprimer'));
    await tester.pumpAndSettle();

    expect(reviews.deletedReplies, ['mine']);
  });

  testWidgets('hors ligne, on peut répondre et le champ prévient', (
    tester,
  ) async {
    await pumpList(tester, initial: [buildReview()], online: false);
    await openThread(tester);
    expect(find.text('Ta réponse partira au retour du réseau'), findsOneWidget);

    await tester.enterText(field(), 'Oui');
    await tester.tap(send());
    await tester.pumpAndSettle();

    expect(reviews.addedReplies, [(reviewId: 'other', text: 'Oui')]);
  });

  testWidgets('hors ligne, des réponses pas chargées sont expliquées', (
    tester,
  ) async {
    await pumpList(
      tester,
      initial: [buildReview(replyCount: 1)],
      online: false,
    );
    reviews.emitReplies('other', []);
    await openThread(tester, 'Voir la réponse');
    expect(find.textContaining('aucune réponse à cet avis'), findsOneWidget);

    reviews.emitReplies('other', [buildReply(text: 'Merci')]);
    await tester.pumpAndSettle();

    expect(find.text('Merci'), findsOneWidget);
    expect(find.textContaining('aucune réponse à cet avis'), findsNothing);
  });

  testWidgets('en ligne, un fil vide ne parle pas de l’appareil', (
    tester,
  ) async {
    await pumpList(tester, initial: [buildReview(replyCount: 1)]);
    reviews.emitReplies('other', []);
    await openThread(tester, 'Voir la réponse');

    expect(find.textContaining('aucune réponse à cet avis'), findsNothing);
  });

  testWidgets('hors ligne, un avis sans réponse n’affiche pas de message', (
    tester,
  ) async {
    await pumpList(tester, initial: [buildReview()], online: false);
    reviews.emitReplies('other', []);
    await openThread(tester);

    expect(find.byType(ReplyComposer), findsOneWidget);
    expect(find.textContaining('aucune réponse à cet avis'), findsNothing);
  });

  testWidgets('hors ligne, des avis pas chargés ne sont pas « aucun avis »', (
    tester,
  ) async {
    await pumpList(tester, initial: [], online: false, ratingCount: 5);

    expect(find.textContaining('aucun avis de ce spot'), findsOneWidget);
    expect(find.textContaining('Aucun avis pour le moment'), findsNothing);
  });

  testWidgets('un auteur sans profil affiche Auteur inconnu', (tester) async {
    await pumpList(
      tester,
      initial: [buildReview(replyCount: 1)],
      unknownAuthor: true,
    );
    reviews.emitReplies('other', [buildReply()]);
    await openThread(tester, 'Voir la réponse');

    expect(
      find.descendant(
        of: find.byType(ReplyTile),
        matching: find.text('Auteur inconnu'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Masquer les réponses ferme un fil ouvert via Répondre', (
    tester,
  ) async {
    await pumpList(tester, initial: [buildReview()]);
    await openThread(tester);

    await tester.tap(find.text('Masquer les réponses'));
    await tester.pumpAndSettle();

    expect(find.byType(ReplyComposer), findsNothing);
  });

  testWidgets('un fil en chargement affiche un indicateur', (tester) async {
    await pumpList(tester, initial: [buildReview(replyCount: 1)]);
    reviews.repliesPending = true;

    await tester.tap(find.text('Voir la réponse'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(ReplyTile), findsNothing);
  });

  testWidgets('un fil en erreur affiche le message d’erreur', (tester) async {
    await pumpList(tester, initial: [buildReview(replyCount: 1)]);
    reviews.failure = const NetworkFailure();

    await openThread(tester, 'Voir la réponse');

    expect(
      find.text('Connexion impossible. Vérifie ton réseau.'),
      findsOneWidget,
    );
    expect(find.byType(ReplyTile), findsNothing);
  });

  testWidgets('les réponses restent affichées pendant un Voir plus', (
    tester,
  ) async {
    await pumpList(tester, initial: [buildReview(replyCount: 25)]);
    reviews.emitReplies('other', [
      for (var i = 0; i < 25; i++) buildReply(id: 'r$i', text: 'Réponse $i'),
    ]);
    await openThread(tester, 'Voir les 25 réponses');
    reviews.repliesPending = true;

    await tester.scrollUntilVisible(
      find.text('Voir plus de réponses'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Voir plus de réponses'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Réponse 0', skipOffstage: false), findsOneWidget);
  });
}
