import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/providers/image_picker_provider.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/features/spot/domain/entities/review_highlight.dart';
import 'package:spotshare/features/spot/domain/entities/review_photo_draft.dart';
import 'package:spotshare/features/spot/presentation/pages/review_composer_page.dart';
import 'package:spotshare/features/spot/presentation/pages/spot_reviews_page.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/add_review_photo_button.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_composer_header.dart';
import 'package:spotshare/features/spot/presentation/widgets/review_draft_photo_tile.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_reviews_card_actions.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_section_tabs.dart';

import '../../../../helpers/fake_connectivity.dart';
import '../../../../helpers/fake_review_repository.dart';
import '../../../../helpers/haptics.dart';
import '../../../../helpers/spot_fixtures.dart';
import '../pump_spot.dart';

class _MockImagePicker extends Mock implements ImagePicker {}

void main() {
  late _MockImagePicker picker;

  setUp(() => picker = _MockImagePicker());

  Future<SpotTestBed> pumpComposer(
    WidgetTester tester, {
    FakeReviewRepository? reviews,
    FakeConnectivity? connectivity,
  }) async {
    setSurface(tester, const Size(390, 900));
    final bed = SpotTestBed(reviews: reviews);
    await bed.pump(
      tester,
      location: AppRoutes.spotDetail(spotId),
      connectivity: connectivity,
      overrides: [imagePickerProvider.overrideWithValue(picker)],
    );
    await bed.go(tester, AppRoutes.spotReviews(spotId));
    await tester.tap(
      inPage<SpotReviewsPage>(
        find.text(reviews == null ? 'Donner mon avis' : 'Modifier'),
      ),
    );
    await tester.pumpAndSettle();
    return bed;
  }

  Finder inComposer(Finder finder) => inPage<ReviewComposerPage>(finder);

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('Publier reste désactivé tant qu’aucune note n’est choisie', (
    tester,
  ) async {
    final bed = await pumpComposer(tester);

    await tester.tap(inComposer(find.text('Publier mon avis')));
    await tester.pumpAndSettle();

    expect(bed.reviews.saved, isEmpty);
    expect(
      inComposer(find.text('Touche une étoile pour noter')),
      findsOneWidget,
    );
  });

  testWidgets('glisser l’en-tête vers le bas ferme sans publier', (
    tester,
  ) async {
    final bed = await pumpComposer(tester);

    await tester.drag(find.byType(ReviewComposerHeader), const Offset(0, 300));
    await tester.pumpAndSettle();

    expect(find.byType(ReviewComposerPage), findsNothing);
    expect(find.byType(SpotReviewsPage), findsOneWidget);
    expect(bed.reviews.saved, isEmpty);
  });

  testWidgets('publie la note, les points forts, le texte et la photo', (
    tester,
  ) async {
    when(
      () => picker.pickImage(
        source: ImageSource.camera,
        maxWidth: any(named: 'maxWidth'),
        maxHeight: any(named: 'maxHeight'),
        imageQuality: any(named: 'imageQuality'),
      ),
    ).thenAnswer((_) async => XFile('/tmp/review.jpg'));
    final bed = await pumpComposer(tester);

    await tester.tap(find.byTooltip('Donner 4 étoiles'));
    await tester.pumpAndSettle();
    expect(inComposer(find.text('Très bien')), findsOneWidget);
    await tapVisible(tester, inComposer(find.text('Calme')));
    await tapVisible(tester, inComposer(find.text('Bon café')));
    await tester.enterText(
      inComposer(find.byType(TextField)),
      '  Parfait pour lire  ',
    );
    await tester.pumpAndSettle();
    expect(inComposer(find.text('21 / 500 · optionnel')), findsOneWidget);
    await tester.tap(find.byType(AddReviewPhotoButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Prendre une photo'));
    await tester.pumpAndSettle();
    expect(find.byType(ReviewDraftPhotoTile), findsOneWidget);

    final haptics = recordHaptics(tester);
    await tester.tap(inComposer(find.text('Publier mon avis')));
    await tester.pumpAndSettle();

    // Le bouton touché (tap), puis l'avis publié (success).
    expect(haptics, [
      'HapticFeedbackType.lightImpact',
      'HapticFeedbackType.mediumImpact',
    ]);
    final saved = bed.reviews.saved.single;
    expect(saved.rating, 4);
    expect(saved.text, 'Parfait pour lire');
    expect(saved.isNew, isTrue);
    expect(saved.highlights, [
      ReviewHighlight.calm,
      ReviewHighlight.goodCoffee,
    ]);
    expect(saved.photos, const [NewReviewPhoto('/tmp/review.jpg')]);
    expect(find.byType(ReviewComposerPage), findsNothing);
    expect(find.byType(SpotReviewsPage), findsOneWidget);
    expect(find.text('Merci, ton avis est publié !'), findsWidgets);
  });

  testWidgets('hors ligne, un avis sans photo est mis en attente', (
    tester,
  ) async {
    final bed = await pumpComposer(
      tester,
      connectivity: FakeConnectivity(online: false),
    );
    await tester.tap(find.byTooltip('Donner 4 étoiles'));
    await tester.pumpAndSettle();
    expect(
      find.text('Tu es hors ligne, ton avis sera publié au retour du réseau.'),
      findsOneWidget,
    );

    await tester.tap(inComposer(find.text('Publier mon avis')));
    await tester.pumpAndSettle();

    expect(bed.reviews.saved.single.rating, 4);
    expect(find.byType(ReviewComposerPage), findsNothing);
    expect(
      find.text('Avis enregistré. Il sera publié au retour du réseau.'),
      findsWidgets,
    );
  });

  testWidgets('réseau perdu avec une nouvelle photo : publication bloquée', (
    tester,
  ) async {
    final connectivity = FakeConnectivity();
    final bed = await pumpComposer(tester, connectivity: connectivity);
    bed.container.read(reviewDraftProvider(spotId).notifier)
      ..setRating(4)
      ..addPhotos(['/tmp/review.jpg']);

    connectivity.setOnline(false);
    await tester.pumpAndSettle();
    await tester.tap(inComposer(find.text('Publier mon avis')));
    await tester.pumpAndSettle();

    expect(bed.reviews.saved, isEmpty);
    expect(
      find.textContaining('une nouvelle photo ne peut pas être envoyée'),
      findsOneWidget,
    );
  });

  testWidgets('une photo ajoutée peut être retirée', (tester) async {
    when(
      () => picker.pickImage(
        source: ImageSource.camera,
        maxWidth: any(named: 'maxWidth'),
        maxHeight: any(named: 'maxHeight'),
        imageQuality: any(named: 'imageQuality'),
      ),
    ).thenAnswer((_) async => XFile('/tmp/review.jpg'));
    await pumpComposer(tester);
    await tester.tap(find.byType(AddReviewPhotoButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Prendre une photo'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byTooltip('Retirer la photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Retirer la photo'));
    await tester.pumpAndSettle();

    expect(find.byType(ReviewDraftPhotoTile), findsNothing);
  });

  group('modification', () {
    FakeReviewRepository withMine() {
      final mine = buildReview(
        authorId: 'uid',
        rating: 3,
        text: 'Pas mal',
        highlights: const [ReviewHighlight.terrace],
        photos: const ['https://example.com/mine.jpg'],
      );
      return FakeReviewRepository([mine])..emitMyReview(mine);
    }

    testWidgets('pré-remplit le formulaire avec mon avis', (tester) async {
      await pumpComposer(tester, reviews: withMine());

      expect(inComposer(find.text('Correct')), findsOneWidget);
      expect(inComposer(find.text('Pas mal')), findsOneWidget);
      expect(find.byType(ReviewDraftPhotoTile), findsOneWidget);
      expect(inComposer(find.text('Enregistrer mon avis')), findsOneWidget);
    });

    testWidgets('enregistre la nouvelle note en gardant la photo en ligne', (
      tester,
    ) async {
      final reviews = withMine();
      await pumpComposer(tester, reviews: reviews);

      await tester.tap(find.byTooltip('Donner 5 étoiles'));
      await tester.pumpAndSettle();
      await tester.tap(inComposer(find.text('Enregistrer mon avis')));
      await tester.pumpAndSettle();

      final saved = reviews.saved.single;
      expect(saved.rating, 5);
      expect(saved.isNew, isFalse);
      expect(saved.highlights, [ReviewHighlight.terrace]);
      expect(saved.photos, const [
        PublishedReviewPhoto('https://example.com/mine.jpg'),
      ]);
    });

    testWidgets('sans changement, ferme sans écrire', (tester) async {
      final reviews = withMine();
      await pumpComposer(tester, reviews: reviews);

      await tester.tap(inComposer(find.text('Enregistrer mon avis')));
      await tester.pumpAndSettle();

      expect(reviews.saved, isEmpty);
      expect(find.byType(ReviewComposerPage), findsNothing);
    });

    testWidgets('supprime mon avis après confirmation', (tester) async {
      final reviews = withMine();
      await pumpComposer(tester, reviews: reviews);

      await tapVisible(tester, inComposer(find.text('Supprimer mon avis')));
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();

      expect(reviews.deletedReviews, ['uid']);
      expect(find.byType(ReviewComposerPage), findsNothing);
    });
  });

  testWidgets('depuis la fiche, publier ouvre la liste des avis', (
    tester,
  ) async {
    setSurface(tester, const Size(390, 844));
    final bed = SpotTestBed();
    await bed.pump(tester, location: AppRoutes.spotDetail(spotId));
    await tester.tap(inPage<SpotSectionTabs>(find.text('Avis')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(SpotReviewsCardActions),
        matching: find.text('Donner mon avis'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ReviewComposerPage), findsOneWidget);

    await tester.tap(find.byTooltip('Donner 5 étoiles'));
    await tester.pumpAndSettle();
    await tester.tap(inComposer(find.text('Publier mon avis')));
    await tester.pumpAndSettle();

    expect(bed.reviews.saved.single.rating, 5);
    expect(find.byType(SpotReviewsPage), findsOneWidget);
  });
}
