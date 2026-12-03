import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/i18n/strings.g.dart';

Future<void> openReviewComposer(
  BuildContext context,
  String spotId, {
  bool openListAfter = false,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final message = context.t.spot.reviews.published;
  final published = await context.push<bool>(
    AppRoutes.spotReviewCompose(spotId),
  );
  if (published != true || !context.mounted) return;
  unawaited(HapticFeedback.mediumImpact());
  if (openListAfter) context.push(AppRoutes.spotReviews(spotId)).ignore();
  messenger.showSnackBar(SnackBar(content: Text(message)));
}
