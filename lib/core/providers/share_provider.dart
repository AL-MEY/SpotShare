import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

final firebaseProjectIdProvider = Provider<String>(
  (ref) => Firebase.app().options.projectId,
);

final shareTextProvider =
    Provider<Future<void> Function(String text, Rect? origin)>(
      (ref) =>
          (text, origin) => SharePlus.instance.share(
            ShareParams(text: text, sharePositionOrigin: origin),
          ),
    );
