import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/theme/app_theme_impl.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/comment_composer.dart';
import 'package:spotshare/features/spot/presentation/widgets/comment_list.dart';
import 'package:spotshare/features/spot/presentation/widgets/comments_title.dart';
import 'package:spotshare/features/spot/presentation/widgets/my_rating_stars.dart';
import 'package:spotshare/i18n/strings.g.dart';

import 'fake_auth_repository.dart';
import 'fake_connectivity.dart';
import 'fake_spot_repository.dart';

// Anciennes sections notes/commentaires, la fiche ne les affiche plus.
Future<void> pumpLegacyCommentSections(
  WidgetTester tester, {
  required Spot spot,
  required FakeSpotRepository spots,
  required FakeAuthRepository auth,
  bool online = true,
  List<Override> overrides = const [],
}) async {
  addTearDown(auth.dispose);
  await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.fr));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        spotRepositoryProvider.overrideWithValue(spots),
        connectivityProvider.overrideWithValue(
          FakeConnectivity(online: online),
        ),
        ...overrides,
      ],
      child: TranslationProvider(
        child: MaterialApp(
          theme: lightTheme,
          locale: const Locale('fr'),
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Scaffold(
            body: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: MyRatingStars(spot: spot)),
                SliverToBoxAdapter(child: CommentsTitle(spotId: spot.id)),
                SliverToBoxAdapter(child: CommentComposer(spotId: spot.id)),
                CommentList(spotId: spot.id),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
