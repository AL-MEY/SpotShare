import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/widgets/app_text_field.dart';
import 'package:spotshare/features/map/presentation/pages/map_page.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot_editor/presentation/pages/spot_editor_page.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';

import '../../../../helpers/fake_spot_editor_repository.dart';
import '../../../../helpers/fake_spot_repository.dart';
import '../../../../helpers/pump_editor.dart';
import '../../../../helpers/spot_fixtures.dart';

final _titleField = find.widgetWithText(AppTextField, 'Titre');
// Le champ des tags est le dernier champ de texte de l'écran.
final _tagField = find.byType(TextField).last;

Future<void> _goBack(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
}

void main() {
  group('création', () {
    testWidgets('ouvre un formulaire vide', (tester) async {
      await pumpEditor(tester);

      expect(find.text('Nouveau spot'), findsOneWidget);
      expect(find.text('Publier'), findsOneWidget);
    });

    testWidgets('signale un titre trop court pendant la saisie', (
      tester,
    ) async {
      await pumpEditor(tester);

      await tester.enterText(_titleField, 'ab');
      await tester.pump();

      expect(find.text('Au moins 3 caractères.'), findsOneWidget);
    });

    testWidgets('mémorise la catégorie choisie', (tester) async {
      final container = await pumpEditor(tester);

      await tapVisible(tester, find.text('Parc'));
      await tester.pump();

      expect(
        container.read(spotDraftProvider(null)).category,
        SpotCategory.park,
      );
    });

    testWidgets('ajoute un tag normalisé puis le retire', (tester) async {
      await pumpEditor(tester);

      await tester.enterText(_tagField, ' #Calme ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(find.text('#calme'), findsOneWidget);
      expect(find.text('1 sur 10'), findsOneWidget);

      await tapVisible(tester, find.byTooltip('Retirer le tag calme'));
      await tester.pump();
      expect(find.text('#calme'), findsNothing);
    });

    testWidgets('Publier un brouillon incomplet signale ce qui manque', (
      tester,
    ) async {
      final editor = FakeSpotEditorRepository();
      await pumpEditor(tester, editor: editor);

      await tester.enterText(_titleField, 'Café du coin');
      await tapVisible(tester, find.text('Publier'));
      await tester.pump();

      expect(find.text('Choisis une catégorie.'), findsOneWidget);
      expect(find.text('Ajoute au moins une photo.'), findsOneWidget);
      expect(
        find.text('Place le spot avec ta position ou une recherche d’adresse.'),
        findsOneWidget,
      );
      expect(find.text('Indique l’adresse du lieu.'), findsOneWidget);
      expect(editor.created, isEmpty);
    });

    testWidgets('quitter sans rien avoir saisi ne demande rien', (
      tester,
    ) async {
      await pumpEditor(tester);

      await _goBack(tester);

      expect(find.byType(MapPage), findsOneWidget);
      expect(find.byType(SpotEditorPage), findsNothing);
    });

    testWidgets('quitter avec des modifications demande confirmation', (
      tester,
    ) async {
      await pumpEditor(tester);
      await tester.enterText(_titleField, 'Café');

      await _goBack(tester);
      expect(find.text('Quitter sans enregistrer ?'), findsOneWidget);
      await tester.tap(find.text('Rester'));
      await tester.pumpAndSettle();
      expect(find.byType(SpotEditorPage), findsOneWidget);

      await _goBack(tester);
      await tester.tap(find.text('Quitter'));
      await tester.pumpAndSettle();
      expect(find.byType(SpotEditorPage), findsNothing);
    });
  });

  group('édition', () {
    testWidgets('pré-remplit le formulaire avec le spot', (tester) async {
      final spots = FakeSpotRepository(spot: buildSpot(authorId: 'uid'));

      await pumpEditor(tester, spotId: spotId, spots: spots);

      expect(find.text('Modifier le spot'), findsOneWidget);
      expect(find.text('Café du coin'), findsOneWidget);
      expect(find.text('Un café tranquille'), findsOneWidget);
      expect(find.text('#calme'), findsOneWidget);
      expect(find.text('Enregistrer'), findsOneWidget);
    });

    testWidgets('refuse de modifier le spot d\'un autre', (tester) async {
      final spots = FakeSpotRepository(spot: buildSpot());

      await pumpEditor(tester, spotId: spotId, spots: spots);

      expect(find.text('Action non autorisée'), findsOneWidget);
      expect(find.byType(TextFormField), findsNothing);
    });

    testWidgets('affiche l\'erreur de chargement avec Réessayer', (
      tester,
    ) async {
      final spots = FakeSpotRepository()..failure = const NotFoundFailure();

      await pumpEditor(tester, spotId: spotId, spots: spots);

      expect(find.text('Introuvable'), findsOneWidget);
      expect(find.text('Réessayer'), findsOneWidget);
    });
  });
}
