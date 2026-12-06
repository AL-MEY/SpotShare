import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

// Fabrique du lecteur vidéo, partagée par la fiche et le feed.
// Surchargée en test : aucun lecteur natif n'existe sous flutter test.
final videoControllerFactoryProvider =
    Provider<VideoPlayerController Function(Uri url)>(
      (ref) => VideoPlayerController.networkUrl,
    );
