import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/image_source_sheet.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/dashed_circle_painter.dart';
import 'package:spotshare/i18n/strings.g.dart';

class AddReviewPhotoButton extends ConsumerWidget {
  const AddReviewPhotoButton({super.key, required this.spotId});

  static const size = 56.0;

  final String spotId;

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final notifier = ref.read(reviewDraftProvider(spotId).notifier);
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => const ImageSourceSheet(),
    );
    if (source != null) await notifier.pickPhotos(source);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final hasRoom = ref.watch(
      reviewDraftProvider(spotId).select((d) => d.photoRoom > 0),
    );
    final sending = ref.watch(saveReviewControllerProvider).isLoading;
    final online = ref.watch(isOnlineNowProvider);
    final enabled = hasRoom && !sending && online;
    return CustomPaint(
      painter: DashedCirclePainter(
        color: enabled ? colors.foregroundMuted : colors.border,
        strokeWidth: theme.stroke.strokeM,
      ),
      child: IconButton(
        tooltip: context.t.spot.composer.addPhotos,
        onPressed: AppHaptics.withTap(
          enabled ? () => _pick(context, ref) : null,
        ),
        style: IconButton.styleFrom(fixedSize: const Size.square(size)),
        icon: const Icon(Icons.add_a_photo_outlined),
      ),
    );
  }
}
