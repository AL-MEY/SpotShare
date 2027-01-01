import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

class MapSearchBar extends ConsumerStatefulWidget {
  const MapSearchBar({super.key});

  @override
  ConsumerState<MapSearchBar> createState() => _MapSearchBarState();
}

class _MapSearchBarState extends ConsumerState<MapSearchBar> {
  static const _height = 48.0;

  late final _controller = TextEditingController(
    text: ref.read(mapSearchQueryProvider),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    ref.read(mapSearchQueryProvider.notifier).update('');
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final hasText = ref.watch(
      mapSearchQueryProvider.select((query) => query.isNotEmpty),
    );
    return Container(
      height: _height,
      padding: EdgeInsets.only(
        left: theme.spacing.spacingM,
        right: hasText ? 0 : theme.spacing.spacingM,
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
              controller: _controller,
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
          if (hasText)
            IconButton(
              tooltip: context.t.map.clearSearch,
              onPressed: AppHaptics.withTap(_clear),
              icon: Icon(
                Icons.close_rounded,
                size: theme.spacing.spacingL,
                color: theme.colors.foregroundMuted,
              ),
            ),
        ],
      ),
    );
  }
}
