import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/map/presentation/spot_category_icon.dart';
import 'package:spotshare/features/map/presentation/widgets/map_filter_chip.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/i18n/strings.g.dart';

// « Tous » puis une pastille par catégorie, en défilement horizontal.
class MapCategoryChips extends ConsumerWidget {
  const MapCategoryChips({super.key});

  static const _height = 52.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final theme = context.appTheme;
    final selected = ref.watch(mapCategoryFilterProvider);
    final filter = ref.read(mapCategoryFilterProvider.notifier);
    final categories = <SpotCategory?>[null, ...SpotCategory.values];
    return SizedBox(
      height: _height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacing.spacingM,
          vertical: theme.spacing.spacing2xs,
        ),
        itemCount: categories.length,
        separatorBuilder: (_, _) => SizedBox(width: theme.spacing.spacingXs),
        itemBuilder: (context, index) {
          final category = categories[index];
          return MapFilterChip(
            label: category?.label(t) ?? t.map.all,
            selected: category == selected,
            onTap: () => filter.select(category),
          );
        },
      ),
    );
  }
}
