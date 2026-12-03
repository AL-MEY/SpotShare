import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/spot_category_ui.dart';
import 'package:spotshare/features/profile/presentation/providers/profile_providers.dart';
import 'package:spotshare/features/profile/presentation/widgets/taste_tile.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/i18n/strings.g.dart';

class TastesGrid extends ConsumerWidget {
  const TastesGrid({super.key});

  static const _tileHeight = 104.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final spacing = context.appTheme.spacing.spacingS;
    final selected = ref.watch(selectedTastesProvider);
    return Semantics(
      label: t.onboarding.tastes.group,
      container: true,
      child: GridView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisExtent: _tileHeight,
          mainAxisSpacing: spacing,
          crossAxisSpacing: spacing,
        ),
        children: [
          for (final category in SpotCategory.values)
            TasteTile(
              icon: category.icon,
              label: category.label(t),
              selected: selected.contains(category),
              onTap: () =>
                  ref.read(selectedTastesProvider.notifier).toggle(category),
            ),
        ],
      ),
    );
  }
}
