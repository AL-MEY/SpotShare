import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/confirm_dialog.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

class DeleteMyReviewButton extends ConsumerWidget {
  const DeleteMyReviewButton({
    super.key,
    required this.spotId,
    required this.userId,
  });

  final String spotId;
  final String userId;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final t = context.t.spot.reviews;
    final controller = ref.read(deleteReviewControllerProvider.notifier);
    final deleteReview = ref.read(deleteReviewProvider);
    final confirmed = await showConfirmDialog(
      context,
      title: t.deleteTitle,
      message: t.deleteMessage,
      cancelLabel: t.cancel,
      confirmLabel: t.delete,
    );
    if (!confirmed) return;
    await controller.submit(() => deleteReview(spotId: spotId, userId: userId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(isOnlineNowProvider);
    final busy =
        ref.watch(deleteReviewControllerProvider).isLoading ||
        ref.watch(saveReviewControllerProvider).isLoading;
    return AppButton(
      label: context.t.spot.composer.delete,
      icon: Icons.delete_outline_rounded,
      variant: AppButtonVariant.danger,
      size: AppButtonSize.small,
      onPressed: online && !busy ? () => _delete(context, ref) : null,
    );
  }
}
