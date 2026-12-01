import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_icon_button.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ReviewComposerHeader extends StatelessWidget {
  const ReviewComposerHeader({super.key, required this.spotId});

  static const _buttonSize = 44.0;

  final String spotId;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final t = context.t.spot.composer;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacing.spacingL),
      child: Row(
        children: [
          AppIconButton(
            icon: Icons.close_rounded,
            tooltip: t.close,
            onPressed: () => context.canPop()
                ? context.pop(false)
                : context.go(AppRoutes.spotDetail(spotId)),
          ),
          Expanded(
            child: Text(
              t.title,
              textAlign: TextAlign.center,
              style: theme.textStyles.h3,
            ),
          ),
          const SizedBox(width: _buttonSize),
        ],
      ),
    );
  }
}
