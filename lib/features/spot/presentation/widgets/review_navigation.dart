import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/i18n/strings.g.dart';

Future<void> openReviewComposer(
  BuildContext context,
  WidgetRef ref,
  String spotId, {
  bool openListAfter = false,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final t = context.t.spot.reviews;
  final published = await context.push<bool>(
    AppRoutes.spotReviewCompose(spotId),
  );
  if (published != true || !context.mounted) return;
  final online = ref.read(isOnlineNowProvider);
  AppHaptics.success();
  if (openListAfter) context.push(AppRoutes.spotReviews(spotId)).ignore();
  messenger.showSnackBar(
    SnackBar(content: Text(online ? t.published : t.offline.queued)),
  );
}
