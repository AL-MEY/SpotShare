import 'package:spotshare/firebase_options_dev.dart';
import 'package:spotshare/main.dart';

Future<void> main() =>
    runMainApp(DefaultFirebaseOptions.currentPlatform, showDebugTools: true);
