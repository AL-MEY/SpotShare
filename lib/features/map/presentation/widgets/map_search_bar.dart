import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/map/presentation/widgets/map_profile_button.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Recherche flottante : filtre les spots proches à chaque frappe.
class MapSearchBar extends ConsumerWidget {
  const MapSearchBar({super.key});

  static const _height = 52.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    return Material(
      color: theme.colors.background,
      shape: const StadiumBorder(),
      shadowColor: theme.colors.scrim,
      elevation: theme.spacing.spacing2xs,
      child: SizedBox(
        height: _height,
        child: Row(
          children: [
            SizedBox(width: theme.spacing.spacingM),
            Icon(Icons.search, color: theme.colors.foregroundMuted),
            SizedBox(width: theme.spacing.spacingXs),
            Expanded(
              child: TextField(
                onChanged: ref.read(mapSearchQueryProvider.notifier).update,
                textInputAction: TextInputAction.search,
                style: theme.textStyles.b1,
                decoration: InputDecoration(
                  hintText: context.t.map.searchHint,
                  border: InputBorder.none,
                  isCollapsed: true,
                ),
              ),
            ),
            const MapProfileButton(),
            SizedBox(width: theme.spacing.spacing2xs),
          ],
        ),
      ),
    );
  }
}
