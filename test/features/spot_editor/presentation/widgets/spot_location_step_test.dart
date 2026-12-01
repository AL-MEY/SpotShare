import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot_editor/domain/entities/address_suggestion.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/location_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/address_suggestion_tile.dart';

import '../../../../helpers/fake_geocoding_repository.dart';
import '../../../../helpers/fake_location_picker.dart';
import '../../../../helpers/fake_location_repository.dart';
import '../../../../helpers/pump_editor.dart';

const _montmartre = GeoPosition(latitude: 48.8867, longitude: 2.3431);
const _suggestion = AddressSuggestion(
  label: 'Place du Tertre, 75018 Paris',
  position: _montmartre,
);

final _addressField = find.byType(TextFormField);
final _picker = find.byType(FakeLocationPicker);

String _addressText(WidgetTester tester) =>
    tester.widget<TextFormField>(_addressField).controller!.text;

List<GeoPosition> _mapMoves(WidgetTester tester) =>
    tester.state<FakeLocationPickerState>(_picker).moves;

void _movePin(WidgetTester tester, GeoPosition position) =>
    tester.widget<FakeLocationPicker>(_picker).onMoved(position);

Future<void> _waitForSearch(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(addressSearchDelay);
  await tester.pump();
}

void main() {
  late FakeGeocodingRepository geocoding;
  late FakeLocationRepository location;

  setUp(() {
    geocoding = FakeGeocodingRepository(suggestions: [_suggestion]);
    location = FakeLocationRepository();
  });

  Future<ProviderContainer> pump(WidgetTester tester) async {
    final container = await pumpEditor(
      tester,
      geocoding: geocoding,
      location: location,
    );
    container.read(spotDraftProvider(null).notifier).addPhotos(['/tmp/a.jpg']);
    await tester.pump();
    await tapContinue(tester);
    return container;
  }

  testWidgets('la carte démarre sans position imposée au spot', (tester) async {
    final container = await pump(tester);

    expect(tester.widget<FakeLocationPicker>(_picker).initialCenter, isNull);
    expect(find.text('Aucune position pour le moment'), findsOneWidget);
    expect(container.read(spotDraftProvider(null)).location, isNull);
  });

  group('déplacer la carte', () {
    testWidgets('place le spot sous le pin puis cherche son adresse', (
      tester,
    ) async {
      final container = await pump(tester);

      _movePin(tester, _montmartre);
      await tester.pump();
      expect(container.read(spotDraftProvider(null)).location, _montmartre);
      expect(geocoding.reversed, isEmpty);

      await tester.pump(addressSearchDelay);
      await tester.pumpAndSettle();

      expect(geocoding.reversed.single.position, _montmartre);
      expect(_addressText(tester), '1 rue de Rivoli, Paris');
      expect(find.text('48.8867, 2.3431'), findsOneWidget);
    });

    testWidgets('ne cherche que l\'adresse du dernier arrêt de la carte', (
      tester,
    ) async {
      await pump(tester);

      _movePin(tester, FakeLocationRepository.paris);
      await tester.pump(const Duration(milliseconds: 100));
      _movePin(tester, _montmartre);
      await tester.pump(addressSearchDelay);
      await tester.pumpAndSettle();

      expect(geocoding.reversed.single.position, _montmartre);
    });

    testWidgets('efface l\'adresse si celle du pin est introuvable', (
      tester,
    ) async {
      final container = await pump(tester);
      await tester.enterText(_addressField, 'ancienne adresse');
      geocoding.failure = const NetworkFailure();

      _movePin(tester, _montmartre);
      await tester.pump(addressSearchDelay);
      await tester.pumpAndSettle();

      expect(container.read(spotDraftProvider(null)).location, _montmartre);
      expect(_addressText(tester), isEmpty);
      expect(find.text('Adresse à préciser'), findsOneWidget);
    });
  });

  group('Ma position', () {
    testWidgets('place le spot, centre la carte et remplit l\'adresse', (
      tester,
    ) async {
      final container = await pump(tester);

      await tapVisible(tester, find.text('Ma position'));
      await tester.pumpAndSettle();

      expect(
        container.read(spotDraftProvider(null)).location,
        FakeLocationRepository.paris,
      );
      expect(_mapMoves(tester), [FakeLocationRepository.paris]);
      expect(_addressText(tester), '1 rue de Rivoli, Paris');
      expect(geocoding.reversed.single.languageCode, 'fr');
      expect(find.text('48.8566, 2.3522'), findsOneWidget);
    });

    testWidgets('affiche l\'erreur si la localisation est refusée', (
      tester,
    ) async {
      location.failure = const LocationDeniedFailure();
      final container = await pump(tester);

      await tapVisible(tester, find.text('Ma position'));
      await tester.pumpAndSettle();

      expect(find.text('Localisation refusée'), findsOneWidget);
      expect(container.read(spotDraftProvider(null)).location, isNull);
    });

    testWidgets('garde la position si l\'adresse ne peut pas être trouvée', (
      tester,
    ) async {
      geocoding.failure = const NetworkFailure();
      final container = await pump(tester);

      await tapVisible(tester, find.text('Ma position'));
      await tester.pumpAndSettle();

      expect(container.read(spotDraftProvider(null)).location, isNotNull);
      expect(_addressText(tester), isEmpty);
      expect(find.text('Pas de connexion'), findsNothing);
    });
  });

  group('recherche d\'adresse', () {
    testWidgets('attend la fin de la saisie avant de chercher', (tester) async {
      await pump(tester);

      await tester.enterText(_addressField, 'place du');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.enterText(_addressField, 'place du tertre');
      await tester.pump(const Duration(milliseconds: 200));
      expect(geocoding.queries, isEmpty);
      expect(find.text('Recherche…'), findsOneWidget);

      await _waitForSearch(tester);

      expect(geocoding.queries.single.query, 'place du tertre');
      expect(find.byType(AddressSuggestionTile), findsOneWidget);
    });

    testWidgets('ne cherche pas sous 3 caractères', (tester) async {
      await pump(tester);

      await tester.enterText(_addressField, 'pl');
      await _waitForSearch(tester);

      expect(geocoding.queries, isEmpty);
      expect(find.text('Recherche…'), findsNothing);
    });

    testWidgets('choisir une suggestion place le spot et déplace la carte', (
      tester,
    ) async {
      final container = await pump(tester);
      await tester.enterText(_addressField, 'tertre');
      await _waitForSearch(tester);

      await tapVisible(tester, find.byType(AddressSuggestionTile));
      await tester.pump();

      expect(_addressText(tester), 'Place du Tertre, 75018 Paris');
      expect(container.read(spotDraftProvider(null)).location, _montmartre);
      expect(_mapMoves(tester), [_montmartre]);
      expect(find.byType(AddressSuggestionTile), findsNothing);
      expect(geocoding.reversed, isEmpty);
    });

    testWidgets('dit quand aucune adresse ne correspond', (tester) async {
      geocoding.suggestions = [];
      await pump(tester);

      await tester.enterText(_addressField, 'zzzzzz');
      await _waitForSearch(tester);

      expect(find.text('Aucune adresse trouvée.'), findsOneWidget);
    });

    testWidgets('laisse saisir l\'adresse à la main si la recherche échoue', (
      tester,
    ) async {
      geocoding.failure = const NetworkFailure();
      await pump(tester);

      await tester.enterText(_addressField, 'place du tertre');
      await _waitForSearch(tester);

      expect(
        find.text('Recherche indisponible, saisis l’adresse à la main.'),
        findsOneWidget,
      );
      expect(_addressText(tester), 'place du tertre');
    });
  });

  testWidgets('Continuer sans lieu signale l\'adresse et la position', (
    tester,
  ) async {
    await pump(tester);

    await tapContinue(tester);

    expect(find.text('Indique l’adresse du lieu.'), findsOneWidget);
    expect(
      find.text('Déplace la carte pour placer le pin, ou cherche une adresse.'),
      findsOneWidget,
    );
    expect(find.text('Où se trouve le spot ?'), findsOneWidget);
  });
}
