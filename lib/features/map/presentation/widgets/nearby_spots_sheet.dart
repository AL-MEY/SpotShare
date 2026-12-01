import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_navigation_bar.dart';
import 'package:spotshare/features/map/presentation/widgets/nearby_spots_header.dart';
import 'package:spotshare/features/map/presentation/widgets/nearby_spots_list.dart';
import 'package:spotshare/features/map/presentation/widgets/sheet_grabber.dart';
import 'package:spotshare/i18n/strings.g.dart';

class NearbySpotsSheet extends StatefulWidget {
  const NearbySpotsSheet({super.key});

  static const restingSize = 0.32;
  // Assez haut pour garder la poignée au-dessus de la barre de navigation.
  static const _minSize = 0.22;
  static const _maxSize = 0.74;
  static const _toggleDuration = Duration(milliseconds: 250);

  @override
  State<NearbySpotsSheet> createState() => _NearbySpotsSheetState();
}

class _NearbySpotsSheetState extends State<NearbySpotsSheet> {
  // État purement visuel : position du panneau.
  final _controller = DraggableScrollableController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isExpanded =>
      _controller.isAttached && _controller.size > NearbySpotsSheet.restingSize;

  void _toggle() => _controller.animateTo(
    _isExpanded ? NearbySpotsSheet.restingSize : NearbySpotsSheet._maxSize,
    duration: NearbySpotsSheet._toggleDuration,
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final theme = context.appTheme;
    return DraggableScrollableSheet(
      controller: _controller,
      initialChildSize: NearbySpotsSheet.restingSize,
      minChildSize: NearbySpotsSheet._minSize,
      maxChildSize: NearbySpotsSheet._maxSize,
      snap: true,
      snapSizes: const [NearbySpotsSheet.restingSize],
      builder: (context, scrollController) => Material(
        color: theme.colors.background,
        shadowColor: theme.colors.scrim,
        elevation: theme.spacing.spacingXs,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(theme.radius.rL),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: CustomScrollView(
          controller: scrollController,
          slivers: [
            SliverToBoxAdapter(
              // Le builder du sheet ne se relance pas au glissement : on écoute le contrôleur.
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) => SheetGrabber(
                  label: _isExpanded ? t.map.collapseList : t.map.expandList,
                  onTap: _toggle,
                ),
              ),
            ),
            const SliverToBoxAdapter(child: NearbySpotsHeader()),
            const NearbySpotsList(),
            SliverSafeArea(
              top: false,
              sliver: SliverToBoxAdapter(
                // Le bas de la liste reste visible au-dessus de la barre de navigation.
                child: SizedBox(
                  height: AppNavigationBar.height + theme.spacing.spacingL * 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
