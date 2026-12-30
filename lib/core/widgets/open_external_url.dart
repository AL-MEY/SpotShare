import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/providers/external_url_provider.dart';
import 'package:spotshare/i18n/strings.g.dart';

Future<void> openExternalUrl(
  BuildContext context,
  WidgetRef ref,
  Uri url,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final message = context.t.spot.place.mapsUnavailable;
  final launch = ref.read(externalUrlLauncherProvider);
  final opened = await launch(url).catchError((Object _) => false);
  if (opened) return;
  AppHaptics.error();
  messenger.showSnackBar(SnackBar(content: Text(message)));
}

bool usesAppleMaps(BuildContext context) =>
    defaultTargetPlatform == TargetPlatform.iOS;
