import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_permissions.dart';
import 'package:spotshare/i18n/strings.g.dart';

enum _SpotAction { edit }

// Menu de la fiche d'un spot. Il n'apparaît que pour qui a le droit d'agir :
// cacher le bouton est du confort, ce sont les règles Firestore qui protègent vraiment.
class SpotOwnerMenu extends ConsumerWidget {
  const SpotOwnerMenu({required this.spot, super.key});

  final Spot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.spotEditor.menu;
    final colors = context.appTheme.colors;
    final userId = ref.watch(currentUserIdProvider);
    final canEdit = SpotPermissions.canEdit(spot, userId: userId);
    if (!canEdit) return const SizedBox.shrink();
    return PopupMenuButton<_SpotAction>(
      tooltip: t.tooltip,
      icon: const Icon(Icons.more_vert),
      // Même habillage que le bouton retour : lisible sur la photo.
      style: IconButton.styleFrom(
        backgroundColor: colors.mediaButton,
        foregroundColor: colors.onMedia,
      ),
      onSelected: (action) => switch (action) {
        _SpotAction.edit => context.push(AppRoutes.spotEdit(spot.id)),
      },
      itemBuilder: (_) => [
        if (canEdit)
          PopupMenuItem(value: _SpotAction.edit, child: Text(t.edit)),
      ],
    );
  }
}
