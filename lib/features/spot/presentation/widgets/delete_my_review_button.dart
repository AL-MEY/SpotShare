import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/confirm_delete_dialog.dart';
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
    final confirmed = await showConfirmDeleteDialog(
      context,
      title: t.deleteTitle,
      message: t.deleteMessage,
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
    return TextButton.icon(
      onPressed: online && !busy ? () => _delete(context, ref) : null,
      style: TextButton.styleFrom(
        foregroundColor: context.appTheme.colors.error,
      ),
      icon: const Icon(Icons.delete_outline_rounded),
      label: Text(context.t.spot.composer.delete),
    );
  }
}
