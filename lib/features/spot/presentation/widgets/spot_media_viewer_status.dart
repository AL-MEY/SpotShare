import 'package:flutter/material.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/failure_message.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_back_button.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotMediaViewerStatus extends StatelessWidget {
  const SpotMediaViewerStatus({
    super.key,
    required this.spotId,
    required this.failure,
  });

  final String spotId;
  final Failure? failure;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final t = context.t;
    final failure = this.failure;
    return Stack(
      fit: StackFit.expand,
      children: [
        Center(
          child: failure == null
              ? CircularProgressIndicator(color: colors.onMedia)
              : Padding(
                  padding: EdgeInsets.all(theme.spacing.spacingL),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: theme.spacing.spacingS,
                    children: [
                      Text(
                        failure.title(t),
                        style: theme.textStyles.h3.copyWith(
                          color: colors.onMedia,
                        ),
                      ),
                      Text(
                        failure.message(t),
                        textAlign: TextAlign.center,
                        style: theme.textStyles.b2.copyWith(
                          color: colors.onMedia,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.all(theme.spacing.spacingM),
            child: Align(
              alignment: Alignment.topLeft,
              child: SpotBackButton(
                onMedia: true,
                closeTooltip: t.spot.media.close,
                fallbackLocation: AppRoutes.spotDetail(spotId),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
