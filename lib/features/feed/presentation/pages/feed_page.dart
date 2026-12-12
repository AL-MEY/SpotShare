import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/location_picker.dart';
import 'package:spotshare/core/widgets/status_bar_style.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_header.dart';
import 'package:spotshare/features/feed/presentation/widgets/feed_pager.dart';

// Feed vertical plein écran. Fond noir dans les deux thèmes, comme la visionneuse.
// La barre de navigation et la carte du choix de zone viennent du routeur : le feed ne connaît pas map.
class FeedPage extends StatelessWidget {
  const FeedPage({
    super.key,
    required this.navigationBar,
    required this.locationPicker,
  });

  final Widget navigationBar;
  final LocationPickerBuilder locationPicker;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final spacing = theme.spacing;
    return StatusBarStyle.light(
      child: Scaffold(
        backgroundColor: theme.colors.mediaBackground,
        body: Stack(
          fit: StackFit.expand,
          children: [
            FeedPager(locationPicker: locationPicker),
            Align(
              alignment: Alignment.topCenter,
              child: SafeArea(
                bottom: false,
                child: FeedHeader(locationPicker: locationPicker),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    spacing.spacingL,
                    0,
                    spacing.spacingL,
                    spacing.spacingL,
                  ),
                  child: navigationBar,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
