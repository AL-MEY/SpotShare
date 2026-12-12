import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/widgets/app_message.dart';
import 'package:spotshare/features/feed/domain/entities/feed_tab.dart';
import 'package:spotshare/features/feed/presentation/providers/feed_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Feed vide : le message dit quoi faire selon la cause (filtre, zone ou aucun spot du tout).
class FeedEmptyMessage extends ConsumerWidget {
  const FeedEmptyMessage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.feed.empty;
    final filtered = ref.watch(feedCategoryProvider) != null;
    final tab = ref.watch(feedTabProvider);
    final message = switch ((filtered, tab)) {
      (true, _) => t.category,
      (false, FeedTab.nearby) => t.nearby,
      (false, FeedTab.forYou) => t.forYou,
    };
    return AppMessage(
      onMedia: true,
      icon: Icons.travel_explore_rounded,
      message: message,
    );
  }
}
