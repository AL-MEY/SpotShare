import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_back_button.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ReviewsHeader extends ConsumerWidget {
  const ReviewsHeader({super.key, required this.spotId});

  final String spotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final title = ref.watch(
      spotContentProvider(spotId).select((s) => s.value?.title ?? ''),
    );
    return Row(
      spacing: theme.spacing.spacingS,
      children: [
        SpotBackButton(fallbackLocation: AppRoutes.spotDetail(spotId)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.t.spot.sections.reviews, style: theme.textStyles.h2),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textStyles.b3.copyWith(
                  color: theme.colors.foregroundMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
