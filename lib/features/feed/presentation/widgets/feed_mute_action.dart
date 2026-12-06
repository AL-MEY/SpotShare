import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/features/feed/presentation/providers/feed_providers.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_action_button.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Coupe ou rétablit le son de toutes les vidéos du feed.
class FeedMuteAction extends ConsumerWidget {
  const FeedMuteAction({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.feed.actions;
    final muted = ref.watch(feedMutedProvider);
    return FeedActionButton(
      tooltip: muted ? t.unmute : t.mute,
      icon: Icon(muted ? Icons.volume_off_rounded : Icons.volume_up_rounded),
      onPressed: () {
        HapticFeedback.selectionClick();
        ref.read(feedMutedProvider.notifier).toggle();
      },
    );
  }
}
