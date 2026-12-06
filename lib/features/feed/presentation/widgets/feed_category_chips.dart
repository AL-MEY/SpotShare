import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/spot_category_ui.dart';
import 'package:spotshare/features/feed/presentation/providers/feed_providers.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_media_chip.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Filtres de catégorie du feed : mêmes catégories que la carte, en pastilles posées sur la photo.
class FeedCategoryChips extends ConsumerWidget {
  const FeedCategoryChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final spacing = context.appTheme.spacing;
    final selected = ref.watch(feedCategoryProvider);
    final categories = <SpotCategory?>[null, ...SpotCategory.values];
    return SizedBox(
      height: FeedMediaChip.height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: spacing.spacingL),
        itemCount: categories.length,
        separatorBuilder: (_, _) => SizedBox(width: spacing.spacingXs),
        itemBuilder: (context, index) {
          final category = categories[index];
          return FeedMediaChip(
            label: category?.label(t) ?? t.map.all,
            icon: category?.icon,
            selected: category == selected,
            onTap: () {
              HapticFeedback.selectionClick();
              ref.read(feedCategoryProvider.notifier).select(category);
            },
          );
        },
      ),
    );
  }
}
