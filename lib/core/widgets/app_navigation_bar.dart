import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_navigation_destination.dart';
import 'package:spotshare/core/widgets/app_navigation_item.dart';

// Barre de navigation flottante en pilule, posée au-dessus du contenu.
class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final List<AppNavigationDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const height = 64.0;
  static const _minItemWidth = 36.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Material(
      color: theme.colors.navBar,
      shape: const StadiumBorder(),
      shadowColor: theme.colors.scrim,
      elevation: theme.spacing.spacingXs,
      child: SizedBox(
        height: height,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: theme.spacing.spacingS),
          child: LayoutBuilder(
            builder: (context, constraints) => Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final (index, destination) in destinations.indexed)
                  if (index == selectedIndex && !destination.isPrimary)
                    // Sa largeur naturelle : son libellé tient sans « … ».
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth:
                            constraints.maxWidth -
                            (destinations.length - 1) * _minItemWidth,
                      ),
                      child: AppNavigationItem(
                        destination: destination,
                        selected: true,
                        onTap: () => onSelected(index),
                      ),
                    )
                  else
                    Flexible(
                      child: AppNavigationItem(
                        destination: destination,
                        selected: false,
                        onTap: () => onSelected(index),
                      ),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
