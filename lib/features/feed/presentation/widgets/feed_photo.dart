import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/feed/presentation/feed_photo_image.dart';

// Photo plein écran du feed, recadrée pour remplir l'écran (comme Instagram / TikTok).
class FeedPhoto extends StatelessWidget {
  const FeedPhoto({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final colors = context.appTheme.colors;
    final fallback = ColoredBox(color: colors.mediaBackground);
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      // Même taille que le préchargement (precacheFeedPhoto) : l'image est déjà prête.
      memCacheWidth: feedPhotoDecodeWidth(context),
      fadeInDuration: Durations.short3,
      placeholder: (_, _) => fallback,
      errorWidget: (_, _, _) => Center(
        child: Icon(Icons.broken_image_outlined, color: colors.onMedia),
      ),
    );
  }
}
