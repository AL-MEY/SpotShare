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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (final (index, destination) in destinations.indexed)
                // L'onglet affiché a deux parts de largeur : son libellé tient sans « … » ;
                // les autres n'affichent que leur icône.
                Flexible(
                  flex: index == selectedIndex ? 2 : 1,
                  child: AppNavigationItem(
                    destination: destination,
                    selected: index == selectedIndex && !destination.isPrimary,
                    onTap: () => onSelected(index),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
