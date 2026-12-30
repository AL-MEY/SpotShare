import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Images gardées sur l'appareil. Par défaut le package s'arrête à 200 images et 30 jours : trop peu hors ligne.
// Au-delà de 500 (environ 200 Mo), les plus anciennement vues sont effacées.
final _appImageCache = CacheManager(
  Config(
    'spotshare_images',
    maxNrOfCacheObjects: 500,
    stalePeriod: const Duration(days: 90),
  ),
);

// À appeler au démarrage : tous les CachedNetworkImage de l'app utilisent alors ce cache.
void useAppImageCache() =>
    CachedNetworkImageProvider.defaultCacheManager = _appImageCache;

typedef ImageDownloader = Future<void> Function(String url);

// Garde une image sur l'appareil sans l'afficher. Remplacé en test : aucun téléchargement.
final imageDownloaderProvider = Provider<ImageDownloader>(
  (ref) => (url) async {
    if (await _appImageCache.getFileFromCache(url) != null) return;
    await _appImageCache.downloadFile(url);
  },
);
