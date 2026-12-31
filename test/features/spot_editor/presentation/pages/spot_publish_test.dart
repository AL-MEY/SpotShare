import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/app_text_field.dart';
import 'package:spotshare/features/map/presentation/pages/map_page.dart';
import 'package:spotshare/features/profile/presentation/pages/profile_page.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot/presentation/pages/spot_detail_page.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/features/spot_editor/presentation/pages/spot_editor_page.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';

import '../../../../helpers/fake_location_repository.dart';
import '../../../../helpers/fake_review_repository.dart';
import '../../../../helpers/fake_spot_author_repository.dart';
import '../../../../helpers/fake_spot_editor_repository.dart';
import '../../../../helpers/fake_spot_repository.dart';
import '../../../../helpers/haptics.dart';
import '../../../../helpers/pump_editor.dart';
import '../../../../helpers/spot_fixtures.dart';

void main() {
  late FakeSpotEditorRepository editor;
  late FakeSpotRepository spots;

  setUp(() {
    editor = FakeSpotEditorRepository();
    // La fiche du spot créé : c'est elle qui s'ouvre après la publication.
    spots = FakeSpotRepository(
      spot: buildSpot(id: 'new-spot', authorId: 'uid'),
    );
  });

  Future<ProviderContainer> pump(WidgetTester tester) {
    final authors = FakeSpotAuthorRepository();
    addTearDown(authors.dispose);
    return pumpEditor(
      tester,
      editor: editor,
      spots: spots,
      overrides: [
        reviewRepositoryProvider.overrideWithValue(FakeReviewRepository()),
        spotAuthorRepositoryProvider.overrideWithValue(authors),
      ],
    );
  }

  // Remplit tout ce qu'un spot exige : photo, position et adresse, titre, catégorie.
  Future<void> fillValidDraft(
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
      '  Café du coin ',
    );
    await tapVisible(tester, find.text('Café'));
    await tester.pump();
    await tapContinue(tester);
  }

  final publishButton = find.byWidgetPredicate(
    (widget) => widget is AppButton && widget.label == 'Publier',
  );

  testWidgets('publie le spot puis ouvre sa fiche à la place du formulaire', (
    tester,
  ) async {
    final container = await pump(tester);
    await fillValidDraft(tester, container);

    final haptics = recordHaptics(tester);
    await tapVisible(tester, find.text('Publier'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Spot publié !'), findsOneWidget);
    expect(haptics, contains('HapticFeedbackType.mediumImpact'));
    await tester.pumpAndSettle();
    expect(find.text('Spot publié !'), findsNothing);

    final saved = editor.created.single;
    expect(saved.spotId, 'new-spot');
    expect(saved.authorId, 'uid');
    expect(saved.draft.title, 'Café du coin');
    expect(saved.draft.category, SpotCategory.cafe);
    expect(saved.draft.address, '1 rue de Rivoli, Paris');
    expect(saved.draft.location, FakeLocationRepository.paris);
    expect(saved.draft.media, const [LocalPhoto('/tmp/a.jpg')]);
    expect(find.byType(SpotDetailPage), findsOneWidget);
    expect(find.byType(SpotEditorPage), findsNothing);
  });

  testWidgets(
    'formulaire ouvert depuis le profil : la fiche est sur la carte',
    (tester) async {
      final container = await pump(tester);
      final router = container.read(routerProvider)..go(AppRoutes.profile);
      await tester.pumpAndSettle();
      router.push(AppRoutes.spotCreate).ignore();
      await tester.pumpAndSettle();
      await fillValidDraft(tester, container);

      await tapVisible(tester, find.text('Publier'));
      await tester.pumpAndSettle();

      expect(find.byType(SpotDetailPage), findsOneWidget);
      expect(find.byType(MapPage), findsOneWidget);
      expect(find.byType(ProfilePage), findsNothing);
    },
  );

  testWidgets('un double appui sur Publier n\'écrit qu\'une fois', (
    tester,
  ) async {
    editor.gate = Completer<void>();
    final container = await pump(tester);
    await fillValidDraft(tester, container);

    await tapVisible(tester, find.text('Publier'));
    await tester.pump();
    expect(tester.widget<AppButton>(publishButton).isLoading, isTrue);
    await tester.tap(publishButton, warnIfMissed: false);
    await tester.pump();
    editor.gate!.complete();
    await tester.pumpAndSettle();

    expect(editor.created, hasLength(1));
  });

  testWidgets(
    'affiche le refus du serveur, garde la saisie et permet de réessayer',
    (tester) async {
      editor.failure = const PermissionFailure();
      final container = await pump(tester);
      await fillValidDraft(tester, container);

      await tapVisible(tester, find.text('Publier'));
      await tester.pumpAndSettle();
      expect(find.text('Action non autorisée'), findsOneWidget);
      expect(find.byType(SpotEditorPage), findsOneWidget);

      editor.failure = null;
      await tester.tap(find.text('Réessayer'));
      await tester.pumpAndSettle();

      expect(editor.created.single.draft.title, 'Café du coin');
      expect(find.byType(SpotDetailPage), findsOneWidget);
    },
  );
}
