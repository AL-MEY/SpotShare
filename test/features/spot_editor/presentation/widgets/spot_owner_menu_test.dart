import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/widgets/app_text_field.dart';
import 'package:spotshare/core/widgets/share_link_button.dart';
import 'package:spotshare/features/map/presentation/pages/map_page.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/pages/spot_detail_page.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/pages/spot_editor_page.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_owner_menu.dart';

import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/fake_review_repository.dart';
import '../../../../helpers/fake_spot_author_repository.dart';
import '../../../../helpers/fake_spot_editor_repository.dart';
import '../../../../helpers/fake_spot_repository.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_editor.dart';
import '../../../../helpers/spot_fixtures.dart';

final _menu = find.byTooltip('Actions sur le spot');

void main() {
  late FakeSpotEditorRepository editor;

  setUp(() => editor = FakeSpotEditorRepository());

  // Ouvre la fiche de [spot] par-dessus la carte, pour l'utilisateur « uid ».
  Future<ProviderContainer> pumpDetail(
    WidgetTester tester,
    Spot spot, {
    bool admin = false,
    bool online = true,
  }) async {
    final authors = FakeSpotAuthorRepository();
    addTearDown(authors.dispose);
    final container = await pumpApp(
      tester,
      auth: FakeAuthRepository(FakeAuthRepository.user)..admin = admin,
      spots: FakeSpotRepository(spot: spot),
      editor: editor,
      online: online,
      overrides: [
        reviewRepositoryProvider.overrideWithValue(FakeReviewRepository()),
        spotAuthorRepositoryProvider.overrideWithValue(authors),
      ],
    );
    await tester.pumpAndSettle();
    unawaited(
      container.read(routerProvider).push(AppRoutes.spotDetail(spot.id)),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> choose(WidgetTester tester, String action) async {
    await tester.tap(_menu);
    await tester.pumpAndSettle();
    await tester.tap(find.text(action));
    await tester.pumpAndSettle();
  }

  testWidgets('le menu a la même taille que le bouton de partage', (
    tester,
  ) async {
    await pumpDetail(tester, buildSpot(authorId: 'uid'));

    Size roundOf(Finder button) => tester.getSize(
      find.descendant(of: button, matching: find.byType(Material)).first,
    );
    expect(
      roundOf(find.byType(SpotOwnerMenu)),
      roundOf(find.byType(ShareLinkButton)),
    );
  });

  group('modifier', () {
    testWidgets('un autre utilisateur ne voit pas le menu', (tester) async {
      await pumpDetail(tester, buildSpot());

      expect(find.byType(SpotDetailPage), findsOneWidget);
      expect(_menu, findsNothing);
    });

    testWidgets('l\'auteur ouvre le formulaire pré-rempli', (tester) async {
      await pumpDetail(tester, buildSpot(authorId: 'uid'));

      await choose(tester, 'Modifier');

      expect(find.byType(SpotEditorPage), findsOneWidget);
      expect(find.text('Modifier le spot'), findsOneWidget);
      await tapStep(tester, 'Infos');
      expect(find.text('Café du coin'), findsOneWidget);
    });

    testWidgets('enregistre les changements puis revient à la fiche', (
      tester,
    ) async {
      await pumpDetail(tester, buildSpot(authorId: 'uid'));
      await choose(tester, 'Modifier');
      await tapStep(tester, 'Infos');

      await tester.enterText(
        find.widgetWithText(AppTextField, 'Titre'),
        'Café du port',
      );
      await tapStep(tester, 'Tags');
      await tapVisible(tester, find.text('Enregistrer'));
      await tester.pumpAndSettle();

      final saved = editor.updated.single;
      expect(saved.spotId, spotId);
      expect(saved.authorId, 'uid');
      expect(saved.draft.title, 'Café du port');
      expect(saved.draft.media, hasLength(2));
      expect(editor.created, isEmpty);
      expect(find.byType(SpotEditorPage), findsNothing);
      expect(find.byType(SpotDetailPage), findsOneWidget);
    });
  });

  group('supprimer', () {
    testWidgets('l’auteur supprime son spot après confirmation', (
      tester,
    ) async {
      await pumpDetail(tester, buildSpot(authorId: 'uid'));

      await choose(tester, 'Supprimer');
      expect(find.text('Supprimer ce spot ?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Supprimer'));
      await tester.pumpAndSettle();

      expect(editor.deleted, [spotId]);
      expect(find.byType(MapPage), findsOneWidget);
      expect(find.byType(SpotDetailPage), findsNothing);
    });

    testWidgets('annuler la confirmation ne supprime rien', (tester) async {
      await pumpDetail(tester, buildSpot(authorId: 'uid'));

      await choose(tester, 'Supprimer');
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();

      expect(editor.deleted, isEmpty);
      expect(find.byType(SpotDetailPage), findsOneWidget);
    });

    testWidgets(
      'un administrateur supprime le spot d’un autre, sans le modifier',
      (tester) async {
        await pumpDetail(tester, buildSpot(), admin: true);

        await tester.tap(_menu);
        await tester.pumpAndSettle();
        expect(find.text('Modifier'), findsNothing);
        await tester.tap(find.text('Supprimer'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Supprimer'));
        await tester.pumpAndSettle();

        expect(editor.deleted, [spotId]);
      },
    );

    testWidgets(
      'affiche l’erreur et reste sur la fiche si la suppression échoue',
      (tester) async {
        editor.failure = const PermissionFailure();
        await pumpDetail(tester, buildSpot(authorId: 'uid'));

        await choose(tester, 'Supprimer');
        await tester.tap(find.widgetWithText(FilledButton, 'Supprimer'));
        await tester.pumpAndSettle();

        expect(find.text('Action non autorisée'), findsOneWidget);
        expect(find.byType(SpotDetailPage), findsOneWidget);
      },
    );

    testWidgets('hors ligne, Supprimer est désactivé', (tester) async {
      await pumpDetail(tester, buildSpot(authorId: 'uid'), online: false);

      await tester.tap(_menu);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Supprimer'), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.text('Supprimer ce spot ?'), findsNothing);
      expect(editor.deleted, isEmpty);
    });
  });
}
