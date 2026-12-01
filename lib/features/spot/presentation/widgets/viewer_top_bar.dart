import 'package:flutter/material.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_back_button.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ViewerTopBar extends StatelessWidget {
  const ViewerTopBar({
    super.key,
    required this.spotId,
    required this.current,
    required this.total,
  });

  static const _buttonSize = 44.0;

  final String spotId;
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final t = context.t.spot.media;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.spacingM),
      child: Row(
        children: [
          SpotBackButton(
            onMedia: true,
            closeTooltip: t.close,
            fallbackLocation: AppRoutes.spotDetail(spotId),
          ),
          Expanded(
            child: Text(
              t.position(current: current + 1, total: total),
              textAlign: TextAlign.center,
              style: theme.textStyles.l1.copyWith(color: theme.colors.onMedia),
            ),
          ),
          const SizedBox(width: _buttonSize),
        ],
      ),
    );
  }
}
