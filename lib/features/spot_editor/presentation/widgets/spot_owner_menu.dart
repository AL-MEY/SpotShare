import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_menu_button.dart';
import 'package:spotshare/core/widgets/app_menu_option.dart';
import 'package:spotshare/core/widgets/confirm_dialog.dart';
import 'package:spotshare/core/widgets/error_bottom_sheet.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_permissions.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

enum _SpotAction { edit, delete }

// Menu de la fiche d'un spot. Il n'apparaît que pour qui a le droit d'agir :
// cacher le bouton est du confort, ce sont les règles Firestore qui protègent vraiment.
class SpotOwnerMenu extends ConsumerWidget {
  const SpotOwnerMenu({required this.spot, super.key});

  final Spot spot;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final t = context.t.spotEditor.deleteDialog;
    final confirmed = await showConfirmDialog(
      context,
      title: t.title,
      message: t.message,
      cancelLabel: t.cancel,
      confirmLabel: t.confirm,
    );
    if (!confirmed || !context.mounted) return;
    // Lus avant l'envoi : la fiche se vide dès que le spot disparaît, ce widget avec elle.
    final router = GoRouter.of(context);
    final deleteSpot = ref.read(deleteSpotProvider);
    await ref.read(deleteSpotControllerProvider.notifier).submit(() async {
      await deleteSpot(spot.id);
      router.go(AppRoutes.home);
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.spotEditor.menu;
    final colors = context.appTheme.colors;
    final userId = ref.watch(currentUserIdProvider);
    // Rôle inconnu (en cours de lecture, ou erreur) = pas administrateur.
    final isAdmin = ref.watch(isAdminProvider).value ?? false;
    final canEdit = SpotPermissions.canEdit(spot, userId: userId);
    final canDelete = SpotPermissions.canDelete(
      spot,
      userId: userId,
      isAdmin: isAdmin,
    );
    if (!canEdit && !canDelete) return const SizedBox.shrink();
    ref.listen(deleteSpotControllerProvider, (_, next) {
      if (next case AsyncError(:final Failure error)) {
        showErrorBottomSheet(context, error);
      }
    });
    final isOnline = ref.watch(isOnlineProvider).value ?? true;
    final isDeleting = ref.watch(deleteSpotControllerProvider).isLoading;
    return AppMenuButton<_SpotAction>(
      tooltip: t.tooltip,
      icon: const Icon(Icons.more_vert),
      enabled: !isDeleting,
      // Même habillage que le bouton retour : lisible sur la photo.
      style: IconButton.styleFrom(
        backgroundColor: colors.mediaButton,
        foregroundColor: colors.onMedia,
      ),
      onSelected: (action) => switch (action) {
        _SpotAction.edit => context.push(AppRoutes.spotEdit(spot.id)),
        _SpotAction.delete => _delete(context, ref),
      },
      options: [
        if (canEdit)
          AppMenuOption(
            value: _SpotAction.edit,
            label: t.edit,
            icon: Icons.edit_outlined,
          ),
        if (canDelete)
          AppMenuOption(
            value: _SpotAction.delete,
            label: t.delete,
            icon: Icons.delete_outline_rounded,
            isDanger: true,
            // Hors ligne, la suppression ne partirait pas : on la désactive plutôt que de la laisser en suspens.
            enabled: isOnline,
          ),
      ],
    );
  }
}
