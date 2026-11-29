import 'package:flutter/material.dart';
import 'package:spotshare/core/layout/breakpoints.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// Une colonne qui défile sur téléphone ; deux colonnes sur tablette (photos et lieu à gauche, champs à droite).
class SpotEditorLayout extends StatelessWidget {
  const SpotEditorLayout({
    required this.primary,
    required this.secondary,
    super.key,
  });

  final List<Widget> primary;
  final List<Widget> secondary;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = WindowSize.fromWidth(constraints.maxWidth);
        if (size != WindowSize.expanded) {
          return _EditorColumn(children: [...primary, ...secondary]);
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _EditorColumn(children: primary)),
            Expanded(child: _EditorColumn(children: secondary)),
          ],
        );
      },
    );
  }
}

class _EditorColumn extends StatelessWidget {
  const _EditorColumn({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return SingleChildScrollView(
      padding: EdgeInsets.all(theme.spacing.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: theme.spacing.spacingL,
        children: children,
      ),
    );
  }
}
