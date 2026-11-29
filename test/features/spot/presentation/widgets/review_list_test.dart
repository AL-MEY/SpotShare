import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/theme/app_theme_impl.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/domain/entities/spot_review.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/reply_composer.dart';
import 'package:spotshare/features/spot/presentation/widgets/reply_thread.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_list.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_tile.dart';
import 'package:spotshare/features/spot/presentation/widgets/reviews_title.dart';
import 'package:spotshare/i18n/strings.g.dart';

import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/fake_review_repository.dart';
import '../../../../helpers/fake_spot_author_repository.dart';
import '../../../../helpers/fake_spot_repository.dart';
import '../../../../helpers/spot_fixtures.dart';

void main() {
  late FakeReviewRepository reviews;

  Future<void> pumpList(
    WidgetTester tester, {
    List<SpotReview> initial = const [],
    SpotReview? mine,
    bool signedIn = true,
    bool unknownAuthor = false,
    int ratingCount = 0,
    String spotAuthorId = 'author',
  }) async {
    reviews = FakeReviewRepository(initial)..emitMyReview(mine);
    final spots = FakeSpotRepository(
      spot: buildSpot(ratingCount: ratingCount, authorId: spotAuthorId),
    );
    final auth = FakeAuthRepository(signedIn ? FakeAuthRepository.user : null);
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
        ],
        child: TranslationProvider(
          child: MaterialApp(
            theme: lightTheme,
            locale: const Locale('fr'),
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: const Scaffold(
              body: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: ReviewsTitle(spotId: spotId)),
                  ReviewList(spotId: spotId),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(finder, 200);
    await tester.pumpAndSettle();
  }

  testWidgets('trois avis dont le mien donnent deux tuiles', (tester) async {
    final mine = buildReview(authorId: 'uid');
    await pumpList(
      tester,
      initial: [
        buildReview(authorId: 'a'),
        mine,
        buildReview(authorId: 'b'),
      ],
      mine: mine,
    );

    expect(find.byType(ReviewTile), findsNWidgets(2));
  });

  testWidgets('20 avis proposent Voir plus d’avis qui demande 40', (
    tester,
  ) async {
    await pumpList(
      tester,
      initial: List.generate(20, (i) => buildReview(authorId: 'a$i')),
    );
    expect(reviews.requestedLimits, [20]);

    final more = find.text('Voir plus d’avis');
    await reveal(tester, more);
    await tester.tap(more);
    await tester.pumpAndSettle();

    expect(reviews.requestedLimits, [20, 40]);
  });

  testWidgets('un avis sans message n’a pas de Répondre', (tester) async {
    await pumpList(tester, initial: [buildReview(text: '')]);

    expect(find.text('Répondre'), findsNothing);
  });

  testWidgets('un avis avec message a Répondre quand je suis connecté', (
    tester,
  ) async {
    await pumpList(tester, initial: [buildReview()]);

    expect(find.text('Répondre'), findsOneWidget);
  });

  testWidgets('pas de Répondre quand je ne suis pas connecté', (tester) async {
    await pumpList(tester, initial: [buildReview()], signedIn: false);

    expect(find.text('Répondre'), findsNothing);
  });

  testWidgets(
    'un avis sans message avec 2 réponses affiche Voir les 2 réponses',
    (tester) async {
      await pumpList(tester, initial: [buildReview(text: '', replyCount: 2)]);

      expect(find.text('Voir les 2 réponses'), findsOneWidget);
      expect(find.text('Répondre'), findsNothing);
    },
  );

  testWidgets('déplier affiche le fil puis Masquer les réponses', (
    tester,
  ) async {
    await pumpList(tester, initial: [buildReview(replyCount: 1)]);

    await tester.tap(find.text('Voir la réponse'));
    await tester.pumpAndSettle();

    expect(find.byType(ReplyThread), findsOneWidget);
    expect(find.text('Masquer les réponses'), findsOneWidget);
  });

  testWidgets(
    'un message de 500 caractères sans espace ne déborde pas à 320 px',
    (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpList(tester, initial: [buildReview(text: 'a' * 500)]);

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('un auteur sans profil affiche Auteur inconnu', (tester) async {
    await pumpList(tester, initial: [buildReview()], unknownAuthor: true);

    expect(find.text('Auteur inconnu'), findsOneWidget);
  });

  testWidgets('un fil déplié dont l’avis disparaît fait disparaître la tuile', (
    tester,
  ) async {
    await pumpList(tester, initial: [buildReview(replyCount: 1)]);
    await tester.tap(find.text('Voir la réponse'));
    await tester.pumpAndSettle();

    reviews.emit(const []);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Super endroit'), findsNothing);
    expect(find.byType(ReplyThread), findsNothing);
  });

  testWidgets('liste vide sans avis de ma part affiche le texte vide', (
    tester,
  ) async {
    await pumpList(tester);

    expect(
      find.text('Aucun avis pour le moment. Donne le premier !'),
      findsOneWidget,
    );
  });

  testWidgets('auteur du spot sans avis : texte neutre, sans invitation', (
    tester,
  ) async {
    await pumpList(tester, spotAuthorId: 'uid');

    expect(find.text('Aucun avis pour le moment.'), findsOneWidget);
    expect(find.textContaining('Donne le premier'), findsNothing);
  });

  testWidgets('pas de texte vide quand j’ai déjà un avis', (tester) async {
    await pumpList(tester, mine: buildReview(authorId: 'uid'));

    expect(find.textContaining('Aucun avis'), findsNothing);
  });

  testWidgets('le titre affiche le nombre d’avis', (tester) async {
    await pumpList(tester, ratingCount: 27);

    expect(find.text('Avis (27)'), findsOneWidget);
  });

  testWidgets('un avis arrivé en direct garde son fil ouvert quand la liste '
      'se reconstruit', (tester) async {
    final a = buildReview(authorId: 'a', text: 'Ancien');
    final b = buildReview(authorId: 'b', text: 'Nouveau');
    await pumpList(tester, initial: [a]);
    reviews.emit([b, a]);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Répondre').first);
    await tester.pumpAndSettle();
    expect(find.byType(ReplyComposer), findsOneWidget);

    reviews.emit([buildReview(authorId: 'c', text: 'Encore'), b, a]);
    await tester.pumpAndSettle();

    expect(find.byType(ReplyComposer), findsOneWidget);
  });
}
