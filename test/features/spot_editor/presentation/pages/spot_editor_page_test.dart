import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/widgets/app_text_field.dart';
import 'package:spotshare/features/map/presentation/pages/map_page.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot_editor/presentation/pages/spot_editor_page.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/location_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/draft_media_tile.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_preview_card.dart';

import '../../../../helpers/fake_location_picker.dart';
import '../../../../helpers/fake_spot_editor_repository.dart';
import '../../../../helpers/fake_spot_repository.dart';
import '../../../../helpers/haptics.dart';
import '../../../../helpers/pump_editor.dart';
import '../../../../helpers/spot_draft_fixtures.dart';
import '../../../../helpers/spot_fixtures.dart';

final _titleField = find.widgetWithText(AppTextField, 'Titre');
final _tagField = find.byType(TextField);

Future<void> _close(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Fermer sans enregistrer'));
  await tester.pumpAndSettle();
}

Future<void> _reachInfoStep(
  WidgetTester tester,
  ProviderContainer container,
) async {
  container.read(spotDraftProvider(null).notifier).addPhotos(['/tmp/a.jpg']);
  await tester.pump();
  await tapContinue(tester);
  tester
      .widget<FakeLocationPicker>(find.byType(FakeLocationPicker))
      .onMoved(paris);
  await tester.pump(addressSearchDelay);
  await tester.pumpAndSettle();
  await tapContinue(tester);
}

Future<void> _reachTagsStep(
  WidgetTester tester,
  ProviderContainer container,
) async {
  await _reachInfoStep(tester, container);
  await tester.enterText(_titleField, 'Café du coin');
  await tapVisible(tester, find.text('Café'));
  await tester.pump();
  await tapContinue(tester);
}

void main() {
  group('création', () {
    testWidgets('ouvre l\'étape des photos d\'un formulaire vide', (
      tester,
    ) async {
      await pumpEditor(tester);

      expect(find.text('Nouveau spot'), findsOneWidget);
      expect(find.text('Tes photos'), findsOneWidget);
      expect(find.text('Continuer'), findsOneWidget);
      expect(find.text('Retour'), findsNothing);
    });

    testWidgets('Continuer sans photo signale l\'erreur et reste sur place', (
      tester,
    ) async {
      await pumpEditor(tester);
      final haptics = recordHaptics(tester);

      await tapContinue(tester);

      // Le bouton touché (tap), puis l'étape refusée (error).
      expect(haptics, [
        'HapticFeedbackType.lightImpact',
        'HapticFeedbackType.heavyImpact',
      ]);
      expect(find.text('Ajoute au moins une photo.'), findsOneWidget);
      expect(find.text('Tes photos'), findsOneWidget);
    });

    testWidgets('une étape pas encore atteinte ne s\'ouvre pas', (
      tester,
    ) async {
      await pumpEditor(tester);

      await tapStep(tester, 'Infos');

      expect(find.text('Tes photos'), findsOneWidget);
      expect(find.text('Parle-nous du spot'), findsNothing);
    });

    testWidgets('Continuer passe à l\'étape suivante, Retour revient', (
      tester,
    ) async {
      final container = await pumpEditor(tester);
      container.read(spotDraftProvider(null).notifier).addPhotos([
        '/tmp/a.jpg',
      ]);
      await tester.pump();
      final haptics = recordHaptics(tester);

      await tapVisible(tester, find.text('Continuer'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Tes photos'), findsOneWidget);
      expect(find.text('Où se trouve le spot ?'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Tes photos'), findsNothing);
      expect(find.text('Où se trouve le spot ?'), findsOneWidget);
      // Le bouton touché (tap), puis le changement d'étape (selection).
      expect(haptics, [
        'HapticFeedbackType.lightImpact',
        'HapticFeedbackType.selectionClick',
      ]);

      await tapVisible(tester, find.text('Retour'));
      await tester.pumpAndSettle();
      expect(find.text('Tes photos'), findsOneWidget);

      await tapStep(tester, 'Lieu');
      expect(find.text('Où se trouve le spot ?'), findsOneWidget);
    });

    testWidgets('le retour du système revient à l\'étape précédente', (
      tester,
    ) async {
      final container = await pumpEditor(tester);
      container.read(spotDraftProvider(null).notifier).addPhotos([
        '/tmp/a.jpg',
      ]);
      await tester.pump();
      await tapContinue(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Tes photos'), findsOneWidget);
      expect(find.byType(SpotEditorPage), findsOneWidget);
    });

    testWidgets('l\'étape des infos signale titre et catégorie manquants', (
      tester,
    ) async {
      final container = await pumpEditor(tester);
      await _reachInfoStep(tester, container);
      expect(find.text('Parle-nous du spot'), findsOneWidget);

      await tester.enterText(_titleField, 'ab');
      await tester.pump();
      expect(find.text('Au moins 3 caractères.'), findsOneWidget);

      await tapContinue(tester);
      expect(find.text('Choisis une catégorie.'), findsOneWidget);
      expect(find.text('Parle-nous du spot'), findsOneWidget);
    });

    testWidgets('mémorise la catégorie choisie', (tester) async {
      final container = await pumpEditor(tester);
      await _reachInfoStep(tester, container);

      await tapVisible(tester, find.text('Parc'));
      await tester.pump();

      expect(
        container.read(spotDraftProvider(null)).category,
        SpotCategory.park,
      );
    });

    testWidgets('ajoute un tag normalisé puis le retire', (tester) async {
      final container = await pumpEditor(tester);
      await _reachTagsStep(tester, container);

      await tester.enterText(_tagField, ' #Calme ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(find.text('#calme'), findsWidgets);

      await tapVisible(tester, find.byTooltip('Retirer le tag calme'));
      await tester.pump();
      expect(container.read(spotDraftProvider(null)).tags, isEmpty);
    });

    testWidgets('une suggestion de la catégorie s\'ajoute d\'un appui', (
      tester,
    ) async {
      final container = await pumpEditor(tester);
      await _reachTagsStep(tester, container);
      expect(find.text('#terrasse'), findsOneWidget);

      await tapVisible(tester, find.text('#terrasse'));
      await tester.pump();

      expect(container.read(spotDraftProvider(null)).tags, ['terrasse']);
    });

    testWidgets('l\'aperçu reprend titre, catégorie et tags', (tester) async {
      final container = await pumpEditor(tester);
      await _reachTagsStep(tester, container);
      container.read(spotDraftProvider(null).notifier).addTag('calme');
      await tester.pump();

      final preview = find.byType(SpotPreviewCard);
      expect(
        find.descendant(of: preview, matching: find.text('Café du coin')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: preview, matching: find.text('Café · 0 m')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: preview, matching: find.text('#calme')),
        findsOneWidget,
      );
    });

    testWidgets('Publier un brouillon incomplet ouvre l\'étape fautive', (
      tester,
    ) async {
      final editor = FakeSpotEditorRepository();
      final container = await pumpEditor(tester, editor: editor);
      await _reachTagsStep(tester, container);
      final photo = container.read(spotDraftProvider(null)).media.single;
      container.read(spotDraftProvider(null).notifier).removeMedia(photo);
      await tester.pump();

      await tapVisible(tester, find.text('Publier'));
      await tester.pumpAndSettle();

      expect(find.text('Tes photos'), findsOneWidget);
      expect(find.text('Ajoute au moins une photo.'), findsOneWidget);
      expect(editor.created, isEmpty);
    });

    testWidgets('fermer sans rien avoir saisi ne demande rien', (tester) async {
      await pumpEditor(tester);

      await _close(tester);

      expect(find.byType(MapPage), findsOneWidget);
      expect(find.byType(SpotEditorPage), findsNothing);
    });

    testWidgets('fermer avec des modifications demande confirmation', (
      tester,
    ) async {
      final container = await pumpEditor(tester);
      container.read(spotDraftProvider(null).notifier).addPhotos([
        '/tmp/a.jpg',
      ]);
      await tester.pump();

      await _close(tester);
      expect(find.text('Quitter sans enregistrer ?'), findsOneWidget);
      await tester.tap(find.text('Rester'));
      await tester.pumpAndSettle();
      expect(find.byType(SpotEditorPage), findsOneWidget);

      await _close(tester);
      await tester.tap(find.text('Quitter'));
      await tester.pumpAndSettle();
      expect(find.byType(SpotEditorPage), findsNothing);
    });

    testWidgets('tient sans débordement en largeur tablette', (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final container = await pumpEditor(tester);

      await _reachTagsStep(tester, container);

      expect(tester.takeException(), isNull);
      expect(find.text('Derniers détails'), findsOneWidget);
    });
  });

  group('édition', () {
    testWidgets('pré-remplit chaque étape avec le spot', (tester) async {
      final spots = FakeSpotRepository(spot: buildSpot(authorId: 'uid'));

      await pumpEditor(tester, spotId: spotId, spots: spots);

      expect(find.text('Modifier le spot'), findsOneWidget);
      expect(find.byType(DraftMediaTile), findsNWidgets(2));

      await tapStep(tester, 'Infos');
      expect(find.text('Café du coin'), findsOneWidget);
      expect(find.text('Un café tranquille'), findsOneWidget);

      await tapStep(tester, 'Tags');
      expect(find.text('#calme'), findsWidgets);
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
