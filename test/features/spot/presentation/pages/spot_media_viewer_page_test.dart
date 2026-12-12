import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/providers/video_player_provider.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/features/spot/domain/entities/spot_media.dart';
import 'package:spotshare/features/spot/presentation/pages/spot_detail_page.dart';
import 'package:spotshare/features/spot/presentation/pages/spot_media_viewer_page.dart';
import 'package:spotshare/features/spot/presentation/pages/spot_reviews_page.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_video_player.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_video_poster.dart';
import 'package:spotshare/features/spot/presentation/widgets/zoomable_photo.dart';

import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/fake_review_repository.dart';
import '../../../../helpers/fake_spot_author_repository.dart';
import '../../../../helpers/fake_spot_repository.dart';
import '../../../../helpers/fake_video_player_controller.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/spot_fixtures.dart';

void main() {
  Future<void> pumpViewer(
    WidgetTester tester,
    int index, {
    Failure? failure,
    List<SpotMedia>? media,
    FakeReviewRepository? reviews,
  }) async {
    final spots = FakeSpotRepository(
      spot: buildSpot(
        media:
            media ??
            const [
              SpotPhoto(url: 'https://example.com/photo1.jpg'),
              SpotPhoto(url: 'https://example.com/photo2.jpg'),
            ],
      ),
    );
    spots.failure = failure;
    addTearDown(spots.dispose);
    final authors = FakeSpotAuthorRepository();
    addTearDown(authors.dispose);
    final container = await pumpApp(
      tester,
      spots: spots,
      auth: FakeAuthRepository(FakeAuthRepository.user),
      overrides: [
        reviewRepositoryProvider.overrideWithValue(
          reviews ?? FakeReviewRepository(),
        ),
        spotAuthorRepositoryProvider.overrideWithValue(authors),
      ],
    );
    await tester.pumpAndSettle();
    container.read(routerProvider).go(AppRoutes.spotMedia(spotId, index));
    await tester.pumpAndSettle();
  }

  testWidgets('un index hors bornes ouvre le dernier média', (tester) async {
    await pumpViewer(tester, 99);

    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.byType(ZoomablePhoto), findsOneWidget);
  });

  testWidgets('un index valide ouvre le média demandé', (tester) async {
    await pumpViewer(tester, 0);

    expect(find.text('1 / 2'), findsOneWidget);
  });

  testWidgets('une miniature saute directement à sa photo', (tester) async {
    await pumpViewer(tester, 0);

    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == 'Photo 2',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('2 / 2'), findsOneWidget);
  });

  testWidgets('une photo du spot est attribuée à son auteur', (tester) async {
    await pumpViewer(tester, 0);

    expect(find.text('Photo de Camille'), findsOneWidget);
    expect(find.text('Photo du spot'), findsOneWidget);
    expect(find.text('Voir l’avis'), findsNothing);
  });

  testWidgets('les photos des avis suivent celles du spot', (tester) async {
    final reviews = FakeReviewRepository([
      buildReview(authorId: 'a', photos: const ['https://example.com/r.jpg']),
    ]);
    await pumpViewer(tester, 2, reviews: reviews);

    expect(find.text('3 / 3'), findsOneWidget);
    expect(find.textContaining('Dans son avis'), findsOneWidget);
    await tester.tap(find.text('Voir l’avis'));
    await tester.pumpAndSettle();

    expect(find.byType(SpotReviewsPage), findsOneWidget);
    expect(find.byType(SpotMediaViewerPage), findsNothing);
  });

  testWidgets('un glissement vers le bas ferme la visionneuse', (tester) async {
    await pumpViewer(tester, 0);

    await tester.fling(find.byType(PageView), const Offset(0, 400), 1500);
    await tester.pumpAndSettle();

    expect(find.byType(SpotMediaViewerPage), findsNothing);
    expect(find.byType(SpotDetailPage), findsOneWidget);
  });

  testWidgets('sur iOS, le plein écran apparaît en fondu, sans glissement', (
    tester,
  ) async {
    await pumpViewer(tester, 0);

    final viewer = find.byType(SpotMediaViewerPage);
    expect(
      find.ancestor(of: viewer, matching: find.byType(FadeTransition)),
      findsWidgets,
    );
    expect(
      find.ancestor(of: viewer, matching: find.byType(SlideTransition)),
      findsNothing,
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('un glissement sur une photo zoomée ne change pas de page', (
    tester,
  ) async {
    await pumpViewer(tester, 0);

    final viewer = tester.widget<InteractiveViewer>(
      find.byType(InteractiveViewer),
    );
    viewer.transformationController!.value = Matrix4.diagonal3Values(2, 2, 1);
    await tester.pump();
    await tester.fling(find.byType(PageView), const Offset(-500, 0), 1000);
    await tester.pumpAndSettle();

    expect(find.text('1 / 2'), findsOneWidget);
  });

  testWidgets('le défilement revient quand la photo est dézoomée', (
    tester,
  ) async {
    await pumpViewer(tester, 0);
    final viewer = tester.widget<InteractiveViewer>(
      find.byType(InteractiveViewer),
    );
    viewer.transformationController!.value = Matrix4.diagonal3Values(2, 2, 1);
    await tester.pump();

    viewer.transformationController!.value = Matrix4.identity();
    await tester.pump();
    await tester.fling(find.byType(PageView), const Offset(-500, 0), 1000);
    await tester.pumpAndSettle();

    expect(find.text('2 / 2'), findsOneWidget);
  });

  testWidgets('affiche l’erreur quand le spot est introuvable', (tester) async {
    await pumpViewer(tester, 0, failure: const NotFoundFailure());

    expect(find.text('Introuvable'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byTooltip('Fermer'), findsOneWidget);
  });

  testWidgets('un spot sans média affiche l’erreur au lieu du spinner', (
    tester,
  ) async {
    await pumpViewer(tester, 0, media: const []);

    expect(find.text('Introuvable'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byTooltip('Fermer'), findsOneWidget);
  });

  testWidgets('fermer revient à la fiche même sans historique', (tester) async {
    await pumpViewer(tester, 0);

    await tester.tap(find.byTooltip('Fermer'));
    await tester.pumpAndSettle();

    expect(find.byType(SpotDetailPage), findsOneWidget);
  });

  testWidgets('le plein écran d’une vidéo affiche son lecteur', (tester) async {
    await pumpViewer(
      tester,
      0,
      media: const [
        SpotVideo(
          url: 'https://example.com/video.mp4',
          thumbnailUrl: 'https://example.com/thumb.jpg',
          duration: Duration(seconds: 12),
        ),
      ],
    );

    expect(find.byType(SpotVideoPlayer), findsOneWidget);
  });

  group('vidéo', () {
    late FakeVideoPlayerController video;

    Future<void> pumpVideo(WidgetTester tester) async {
      video = FakeVideoPlayerController();
      final spots = FakeSpotRepository(
        spot: buildSpot(
          media: const [
            SpotVideo(
              url: 'https://example.com/video.mp4',
              thumbnailUrl: 'https://example.com/thumb.jpg',
              duration: Duration(seconds: 12),
            ),
          ],
        ),
      );
      addTearDown(spots.dispose);
      final container = await pumpApp(
        tester,
        spots: spots,
        auth: FakeAuthRepository(FakeAuthRepository.user),
        overrides: [
          reviewRepositoryProvider.overrideWithValue(FakeReviewRepository()),
          spotAuthorRepositoryProvider.overrideWithValue(
            FakeSpotAuthorRepository(),
          ),
          videoControllerFactoryProvider.overrideWithValue((_) => video),
        ],
      );
      await tester.pumpAndSettle();
      container.read(routerProvider).go(AppRoutes.spotMedia(spotId, 0));
      await tester.pump();
      await tester.pump();
    }

    testWidgets('affiche un indicateur pendant l’initialisation', (
      tester,
    ) async {
      await pumpVideo(tester);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      // Affiche cadrée comme la vidéo, sans l'icône play de la galerie.
      expect(find.byType(SpotVideoPoster), findsOneWidget);
      expect(find.byIcon(Icons.play_circle_fill), findsNothing);

      video.completeInitialization();
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets(
      'un tap avant l’initialisation lance la lecture une fois prête',
      (tester) async {
        await pumpVideo(tester);

        await tester.tap(find.byType(SpotVideoPlayer));
        await tester.pump();
        expect(video.value.isPlaying, isFalse);

        video.completeInitialization();
        await tester.pumpAndSettle();
        expect(video.value.isPlaying, isTrue);
      },
    );

    testWidgets('en lecture, la zone vidéo est annoncée Mettre en pause', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpVideo(tester);
      video.completeInitialization();
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Mettre en pause'), findsNothing);

      await tester.tap(find.byType(SpotVideoPlayer));
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Mettre en pause'), findsOneWidget);
      semantics.dispose();
    });
  });
}
