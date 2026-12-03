import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Même région que les Cloud Functions (REGION dans functions/src/index.ts).
final firebaseFunctionsProvider = Provider(
  (ref) => FirebaseFunctions.instanceFor(region: 'us-central1'),
);
