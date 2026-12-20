import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/status_bar_style.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_detail_backdrop.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_detail_dismissible.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_detail_skeleton.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_detail_top_bar.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_detail_view.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_load_error.dart';

typedef SpotActionsBuilder = Widget Function(BuildContext context, Spot spot);

class SpotDetailPage extends ConsumerStatefulWidget {
  const SpotDetailPage({
    super.key,
    required this.spotId,
    this.initialSpot,
    this.actionsBuilder,
    this.onSpotShown,
    this.onClosed,
  });

  final String spotId;
  final Spot? initialSpot;
  final SpotActionsBuilder? actionsBuilder;
  final ValueChanged<Spot>? onSpotShown;
  final VoidCallback? onClosed;

  @override
  ConsumerState<SpotDetailPage> createState() => _SpotDetailPageState();
}

class _SpotDetailPageState extends ConsumerState<SpotDetailPage> {
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialSpot;
    if (initial != null) _show(initial);
    ref.listenManual(spotContentProvider(widget.spotId), (_, next) {
      if (next case AsyncData(:final value)) _show(value);
    }, fireImmediately: true);
  }

  void _show(Spot spot) {
    if (_shown) return;
    _shown = true;
    final onSpotShown = widget.onSpotShown;
    if (onSpotShown == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => onSpotShown(spot));
  }

  @override
  void dispose() {
    final onClosed = widget.onClosed;
    if (_shown && onClosed != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => onClosed());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(spotContentProvider(widget.spotId));
    final initial = widget.initialSpot;
    final value = state.value;
    final Widget body = switch (state) {
      AsyncError(:final error) => SpotLoadError(
        failure: asFailure(error),
        onRetry: () => ref.invalidate(spotProvider(widget.spotId)),
      ),
      AsyncData(:final value) => SpotDetailView(spot: value),
      _ when initial != null => SpotDetailView(
        spot: withoutServerFields(initial),
      ),
      _ => const SpotDetailSkeleton(),
    };
    return StatusBarStyle.forBackground(
      context.appTheme.colors.background,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SpotDetailDismissible(
          child: Stack(
            fit: StackFit.expand,
            children: [
              const SpotDetailBackdrop(),
              SafeArea(
                child: Column(
                  children: [
                    SpotDetailTopBar(
                      spot: state.hasError ? null : value,
                      actions: state.hasError || value == null
                          ? null
                          : widget.actionsBuilder?.call(context, value),
                    ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          bottom: context.appTheme.spacing.spacingM,
                        ),
                        child: AnimatedSwitcher(
                          duration: kThemeAnimationDuration,
                          child: body,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
