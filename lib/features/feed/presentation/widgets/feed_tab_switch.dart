import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/feed/domain/entities/feed_tab.dart';
import 'package:spotshare/features/feed/presentation/providers/feed_providers.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_tab_label.dart';
import 'package:spotshare/i18n/strings.g.dart';

// « Pour toi » / « À proximité », en texte sur la photo comme TikTok.
class FeedTabSwitch extends ConsumerWidget {
  const FeedTabSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.feed.tabs;
    final selected = ref.watch(feedTabProvider);
    final labels = {FeedTab.forYou: t.forYou, FeedTab.nearby: t.nearby};
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: context.appTheme.spacing.spacingL,
      children: [
        for (final MapEntry(key: tab, value: label) in labels.entries)
          FeedTabLabel(
            label: label,
            selected: tab == selected,
            onTap: () {
              AppHaptics.selection();
              ref.read(feedTabProvider.notifier).select(tab);
            },
          ),
      ],
    );
  }
}
