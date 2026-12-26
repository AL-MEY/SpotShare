import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/app_text_field.dart';
import 'package:spotshare/features/map/presentation/pages/map_page.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot_editor/domain/entities/address_suggestion.dart';
import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';
import 'package:spotshare/features/spot_editor/presentation/pages/spot_editor_page.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/location_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/confirm_address_sheet.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/pending_spots_banner.dart';

import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/fake_connectivity.dart';
import '../../../../helpers/fake_geocoding_repository.dart';
import '../../../../helpers/fake_pending_spot_repository.dart';
import '../../../../helpers/fake_spot_editor_repository.dart';
import '../../../../helpers/fake_spot_repository.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_editor.dart';
import '../../../../helpers/spot_draft_fixtures.dart';
import '../../../../helpers/spot_fixtures.dart';

void main() {
  late FakeSpotEditorRepository editor;
  late FakePendingSpotRepository queue;
  late FakeConnectivity connectivity;
  late FakeGeocodingRepository geocoding;

  setUp(() {
    // Sans réseau, la recherche d'adresse échoue elle aussi.
    geocoding = FakeGeocodingRepository()..failure = const NetworkFailure();
    editor = FakeSpotEditorRepository();
    queue = FakePendingSpotRepository();
    connectivity = FakeConnectivity(online: false);
  });

  // Sans réseau : une photo, la position de l'appareil (dont l'adresse reste introuvable), un titre, une catégorie.
  Future<void> fillOfflineDraft(
    WidgetTester tester,
    ProviderContainer container,
  ) async {
    container.read(spotDraftProvider(null).notifier).addPhotos(['/tmp/a.jpg']);
    await tester.pump();
    await tapContinue(tester);
    await tapVisible(tester, find.text('Ma position'));
    await tester.pumpAndSettle();
    await tapContinue(tester);
    await tester.enterText(
      find.widgetWithText(AppTextField, 'Titre'),
      'Café du coin',
    );
    await tapVisible(tester, find.text('Café'));
    await tester.pump();
    await tapContinue(tester);
  }

  group('création hors ligne', () {
    Future<ProviderContainer> pump(WidgetTester tester) => pumpEditor(
      tester,
      editor: editor,
      pending: queue,
      connectivity: connectivity,
      geocoding: geocoding,
    );

    testWidgets('le bouton propose d\'enregistrer hors ligne', (tester) async {
      final container = await pump(tester);
      await fillOfflineDraft(tester, container);

      expect(find.text('Enregistrer hors ligne'), findsOneWidget);
      expect(find.text('Publier'), findsNothing);
    });

    testWidgets(
      'garde le spot sur l\'appareil, sans adresse, et revient à la carte',
      (tester) async {
        final container = await pump(tester);
        await fillOfflineDraft(tester, container);

        await tapVisible(tester, find.text('Enregistrer hors ligne'));
        await tester.pumpAndSettle();

        final pending = queue.spots.single;
        expect(pending.draft.title, 'Café du coin');
        expect(pending.draft.address, isEmpty);
        expect(pending.authorId, 'uid');
        expect(editor.created, isEmpty);
        expect(find.byType(SpotEditorPage), findsNothing);
        expect(find.byType(MapPage), findsOneWidget);
        expect(
          find.text('Spot enregistré. Il sera publié au retour du réseau.'),
          findsOneWidget,
        );
        expect(find.text('1 spot en attente'), findsOneWidget);
      },
    );

    testWidgets('exige une photo, et une position ou une adresse', (
      tester,
    ) async {
      final container = await pump(tester);

      await tapContinue(tester);
      expect(find.text('Ajoute au moins une photo.'), findsOneWidget);

      container.read(spotDraftProvider(null).notifier).addPhotos([
        '/tmp/a.jpg',
      ]);
      await tester.pump();
      await tapContinue(tester);
      await tapContinue(tester);

      expect(find.text('Indique l’adresse du lieu.'), findsOneWidget);
      expect(
        find.text(
          'Déplace la carte pour placer le pin, ou cherche une adresse.',
        ),
        findsNothing,
      );
      expect(find.text('Où se trouve le spot ?'), findsOneWidget);
      expect(queue.spots, isEmpty);
    });

    testWidgets(
      'au retour du réseau, le spot est publié et la pastille disparaît',
      (tester) async {
        final container = await pump(tester);
        await fillOfflineDraft(tester, container);
        await tapVisible(tester, find.text('Enregistrer hors ligne'));
        await tester.pumpAndSettle();

        geocoding.failure = null;
        connectivity.setOnline(true);
        await tester.pumpAndSettle();

        final published = editor.created.single.draft;
        expect(published.title, 'Café du coin');
        expect(published.address, '1 rue de Rivoli, Paris');
        expect(queue.spots, isEmpty);
        expect(find.text('1 spot en attente'), findsNothing);
      },
    );
  });

  testWidgets(
    'connecté sans internet, le spot part en file au lieu d\'échouer',
    (tester) async {
      connectivity = FakeConnectivity();
      geocoding.failure = null;
      editor.failure = const NetworkFailure();
      final container = await pumpEditor(
        tester,
        editor: editor,
        pending: queue,
        connectivity: connectivity,
        geocoding: geocoding,
      );
      await fillOfflineDraft(tester, container);

      await tapVisible(tester, find.text('Publier'));
      await tester.pumpAndSettle();

      expect(queue.spots.single.draft.title, 'Café du coin');
      expect(find.byType(MapPage), findsOneWidget);
      expect(find.byType(SpotEditorPage), findsNothing);
      expect(
        find.text('Spot enregistré. Il sera publié au retour du réseau.'),
        findsOneWidget,
      );
      expect(find.text('1 spot en attente'), findsOneWidget);
    },
  );

  testWidgets('hors ligne, un spot ne peut pas être modifié', (tester) async {
    await pumpEditor(
      tester,
      spotId: spotId,
      spots: FakeSpotRepository(spot: buildSpot(authorId: 'uid')),
      editor: editor,
      connectivity: connectivity,
    );
    await tapStep(tester, 'Tags');

    final button = tester.widget<AppButton>(
      find.byWidgetPredicate(
        (widget) => widget is AppButton && widget.label == 'Enregistrer',
      ),
    );
    expect(button.onPressed, isNull);
    expect(
      find.textContaining('un spot ne peut pas être modifié'),
      findsOneWidget,
    );
  });

  group('pastille des spots en attente', () {
    Future<void> pumpMap(WidgetTester tester, List<PendingSpot> spots) async {
      queue = FakePendingSpotRepository(spots);
      await pumpApp(
        tester,
        auth: FakeAuthRepository(FakeAuthRepository.user),
        editor: editor,
        pending: queue,
        connectivity: connectivity,
      );
      await tester.pumpAndSettle();
    }

    testWidgets('est absente quand rien n\'attend', (tester) async {
      await pumpMap(tester, const []);

      expect(find.byType(PendingSpotsBanner), findsOneWidget);
      expect(find.textContaining('en attente'), findsNothing);
    });

    testWidgets('compte les spots et ouvre leur liste', (tester) async {
      await pumpMap(tester, [
        buildPending(),
        buildPending(
          spotId: 'p2',
          draft: buildDraft(title: 'Belvédère'),
        ),
      ]);

      await tester.tap(find.text('2 spots en attente'));
      await tester.pumpAndSettle();

      expect(find.text('Spots en attente de publication'), findsOneWidget);
      expect(find.text('Café du coin'), findsOneWidget);
      expect(find.text('Belvédère'), findsOneWidget);
      expect(find.text('En attente du réseau'), findsNWidgets(2));
    });

    testWidgets('retirer un spot de la liste le sort de la file', (
      tester,
    ) async {
      await pumpMap(tester, [buildPending()]);
      await tester.tap(find.text('1 spot en attente'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Retirer Café du coin de la file'));
      await tester.pumpAndSettle();

      expect(queue.spots, isEmpty);
    });

    testWidgets('un spot refusé est signalé et peut être renvoyé', (
      tester,
    ) async {
      connectivity = FakeConnectivity();
      await pumpMap(tester, [buildPending(status: PendingSpotStatus.failed)]);
      await tester.tap(find.text('1 spot en attente'));
      await tester.pumpAndSettle();
      expect(find.text('Publication refusée'), findsOneWidget);

      await tester.tap(find.byTooltip('Réessayer de publier Café du coin'));
      await tester.pumpAndSettle();

      expect(editor.created.single.spotId, 'p1');
      expect(queue.spots, isEmpty);
    });
  });

  group('adresse tapée hors ligne', () {
    const montmartre = GeoPosition(latitude: 48.8867, longitude: 2.3431);
    // Le service est certain de celle-ci (un bâtiment précis), pas de l'autre.
    const tertre = AddressSuggestion(
      label: '1 Place du Tertre, 75018 Paris',
      position: montmartre,
      isExact: true,
    );
    const toulouse = AddressSuggestion(
      label: 'Place du Tertre, 31000 Toulouse',
      position: paris,
    );

    // Enregistre hors ligne un spot dont l'adresse est tapée à la main : aucune position.
    Future<void> saveWithTypedAddress(WidgetTester tester) async {
      final container = await pumpEditor(
        tester,
        editor: editor,
        pending: queue,
        connectivity: connectivity,
        geocoding: geocoding,
      );
      container.read(spotDraftProvider(null).notifier).addPhotos([
        '/tmp/a.jpg',
      ]);
      await tester.pump();
      await tapContinue(tester);
      await tester.enterText(find.byType(TextFormField), 'place du tertre');
      // Laisse la recherche d'adresse échouer (pas de réseau) avant de continuer.
      await tester.pump();
      await tester.pump(addressSearchDelay);
      await tapContinue(tester);
      await tester.enterText(
        find.widgetWithText(AppTextField, 'Titre'),
        'Belvédère',
      );
      await tapVisible(tester, find.text('Point de vue'));
      await tester.pump();
      await tapContinue(tester);
      await tapVisible(tester, find.text('Enregistrer hors ligne'));
      await tester.pumpAndSettle();
    }

    Future<void> networkReturns(
      WidgetTester tester,
      List<AddressSuggestion> suggestions,
    ) async {
      geocoding
        ..failure = null
        ..suggestions = suggestions;
      connectivity.setOnline(true);
      await tester.pumpAndSettle();
    }

    testWidgets('garde le spot avec son adresse, à placer plus tard', (
      tester,
    ) async {
      await saveWithTypedAddress(tester);

      final pending = queue.spots.single;
      expect(pending.status, PendingSpotStatus.needsLocation);
      expect(pending.draft.address, 'place du tertre');
      expect(pending.draft.location, isNull);
      expect(find.text('1 spot en attente'), findsOneWidget);
    });

    testWidgets('une adresse certaine : publié sans rien demander', (
      tester,
    ) async {
      await saveWithTypedAddress(tester);

      await networkReturns(tester, [toulouse, tertre]);

      final published = editor.created.single.draft;
      expect(published.location, montmartre);
      expect(published.address, '1 Place du Tertre, 75018 Paris');
      expect(queue.spots, isEmpty);
    });

    testWidgets(
      'une seule adresse, mais incertaine : publié après confirmation',
      (tester) async {
        await saveWithTypedAddress(tester);
        await networkReturns(tester, [toulouse]);
        expect(editor.created, isEmpty);

        await tester.tap(find.text('1 spot en attente'));
        await tester.pumpAndSettle();
        expect(find.text('Adresse à confirmer'), findsOneWidget);
        await tester.tap(find.byTooltip('Confirmer l’adresse de Belvédère'));
        await tester.pumpAndSettle();
        await tester.pump(addressSearchDelay);
        await tester.pump();
        await tester.tap(find.text('Place du Tertre, 31000 Toulouse'));
        await tester.pumpAndSettle();

        final published = editor.created.single.draft;
        expect(published.location, paris);
        expect(published.address, 'Place du Tertre, 31000 Toulouse');
        expect(queue.spots, isEmpty);
      },
    );

    testWidgets('l\'adresse peut être retapée avant de choisir', (
      tester,
    ) async {
      await saveWithTypedAddress(tester);
      await networkReturns(tester, [toulouse]);
      await tester.tap(find.text('1 spot en attente'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Confirmer l’adresse de Belvédère'));
      await tester.pumpAndSettle();
      final field = find.descendant(
        of: find.byType(ConfirmAddressSheet),
        matching: find.byType(TextField),
      );
      expect(
        tester.widget<TextField>(field).controller!.text,
        'place du tertre',
      );

      geocoding.suggestions = [tertre];
      await tester.enterText(field, '1 place du tertre paris');
      await tester.pump();
      await tester.pump(addressSearchDelay);
      await tester.pump();
      expect(geocoding.queries.last.query, '1 place du tertre paris');
      await tester.tap(find.text('1 Place du Tertre, 75018 Paris'));
      await tester.pumpAndSettle();

      final published = editor.created.single.draft;
      expect(published.location, montmartre);
      expect(published.address, '1 Place du Tertre, 75018 Paris');
    });
  });
}
