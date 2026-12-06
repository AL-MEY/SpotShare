import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

class MapSearchBar extends ConsumerWidget {
  const MapSearchBar({super.key});

  static const _height = 48.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    return Container(
      height: _height,
      padding: EdgeInsets.only(
        left: theme.spacing.spacingM,
        right: theme.spacing.spacingM,
      ),
      decoration: ShapeDecoration(
        color: theme.colors.surface,
        shape: StadiumBorder(
          side: BorderSide(
            color: theme.colors.border,
            width: theme.stroke.strokeS,
          ),
        ),
        shadows: theme.shadows.float,
      ),
      child: Row(
        spacing: theme.spacing.spacingXs,
        children: [
          Icon(
            Icons.search,
            size: theme.spacing.spacingL,
            color: theme.colors.foregroundMuted,
          ),
          Expanded(
            child: TextField(
              onChanged: ref.read(mapSearchQueryProvider.notifier).update,
              textInputAction: TextInputAction.search,
              style: theme.textStyles.b1,
              decoration: InputDecoration(
                hintText: context.t.map.searchHint,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isCollapsed: true,
                // Sinon la marge intérieure du thème s'applique et décale le texte vers le haut.
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
