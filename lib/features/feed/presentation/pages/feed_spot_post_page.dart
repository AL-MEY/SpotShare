import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_message.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/app_message.dart';
import 'package:spotshare/core/widgets/status_bar_style.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_spot_view.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_back_button.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Un spot seul, comme une carte du feed, ouvert depuis l'aperçu de la fiche, un profil ou les favoris.
// On ne passe pas par le feed : il ne montre que les spots de la zone choisie.
class FeedSpotPostPage extends ConsumerWidget {
  const FeedSpotPostPage({
    super.key,
    required this.spotId,
    this.fromDetail = false,
  });

  final String spotId;

  // Vrai si la fiche est juste dessous.
  final bool fromDetail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = context.t;
    final spot = ref.watch(spotProvider(spotId));
    return StatusBarStyle.light(
      child: Scaffold(
        backgroundColor: theme.colors.mediaBackground,
        body: Stack(
          fit: StackFit.expand,
          children: [
            switch (spot) {
              AsyncData(:final value) => FeedSpotView(
                spot: value,
                active: true,
                withNavigationBar: false,
                // Sans fiche dessous : go, car elle doit être posée sur la carte.
                onOpenSpot: () => fromDetail && context.canPop()
                    ? context.pop()
                    : context.go(AppRoutes.spotDetail(spotId), extra: value),
              ),
              AsyncError(:final Failure error) => AppMessage(
                onMedia: true,
                icon: Icons.cloud_off_rounded,
                title: error.title(t),
                message: error.message(t),
                actions: [
                  AppButton(
                    label: t.errors.retry,
                    onPressed: () => ref.invalidate(spotProvider(spotId)),
                  ),
                ],
              ),
              _ => const Center(child: CircularProgressIndicator()),
            },
            Align(
              alignment: Alignment.topLeft,
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.all(theme.spacing.spacingL),
                  child: SpotBackButton(
                    onMedia: true,
                    fallbackLocation: AppRoutes.spotDetail(spotId),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
