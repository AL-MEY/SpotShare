import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/collection/list_equals.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/features/feed/presentation/feed_preload.dart';
import 'package:spotshare/features/feed/presentation/providers/feed_providers.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_spot_card.dart';

// Le défilement vertical, une carte plein écran par spot.
class FeedSpotsPageView extends ConsumerStatefulWidget {
  const FeedSpotsPageView({super.key, required this.spotIds});

  final List<String> spotIds;

  @override
  ConsumerState<FeedSpotsPageView> createState() => _FeedSpotsPageViewState();
}

class _FeedSpotsPageViewState extends ConsumerState<FeedSpotsPageView> {
  // Contrôleur du défilement : objet visuel propre à ce widget.
  // Le feed rouvre sur la dernière carte vue.
  late final _controller = PageController(
    initialPage: ref.read(feedActiveIndexProvider),
  );

  // Images déjà demandées : on ne les redemande pas en revenant en arrière.
  final _preloaded = <String>{};

  @override
  void initState() {
    super.initState();
    // Après la première image : le contexte a alors sa taille d'écran.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _preload(ref.read(feedActiveIndexProvider)),
    );
  }

  @override
  void didUpdateWidget(FeedSpotsPageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Des spots arrivés ou partis : les suivants ne sont plus les mêmes.
    if (!listEquals(oldWidget.spotIds, widget.spotIds)) {
      _preload(ref.read(feedActiveIndexProvider));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Télécharge à l'avance les images que l'on verra juste après le spot [index].
  void _preload(int index) {
    if (!mounted) return;
    final spots = ref.read(feedSpotsProvider).value ?? const [];
    final preload = ref.read(feedPhotoPreloaderProvider);
    for (final url in feedPreloadUrls(spots, index)) {
      if (_preloaded.add(url)) preload(context, url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: _controller,
      scrollDirection: Axis.vertical,
      // Garde la carte suivante (et la précédente) construite : sa vidéo est déjà chargée.
      allowImplicitScrolling: true,
      itemCount: widget.spotIds.length,
      onPageChanged: (index) {
        AppHaptics.selection();
        ref.read(feedActiveIndexProvider.notifier).show(index);
        _preload(index);
      },
      itemBuilder: (context, index) {
        final spotId = widget.spotIds[index];
        return FeedSpotCard(
          key: ValueKey(spotId),
          spotId: spotId,
          index: index,
        );
      },
    );
  }
}
