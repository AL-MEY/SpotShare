import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/pending_spot_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/address_suggestion_list.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Un spot enregistré hors ligne avec une adresse tapée : plusieurs lieux y correspondent, l'utilisateur choisit le bon.
class ConfirmAddressSheet extends ConsumerWidget {
  const ConfirmAddressSheet({required this.spot, super.key});

  final PendingSpot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.spotEditor.offline;
    final theme = context.appTheme;
    final address = spot.draft.address;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: theme.spacing.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: theme.spacing.spacingXs,
          children: [
            Text(
              t.confirmTitle(title: spot.draft.title),
              style: theme.textStyles.h3,
            ),
            Text(
              t.confirmHint(address: address),
              style: theme.textStyles.b3.copyWith(
                color: theme.colors.foregroundMuted,
              ),
            ),
            AddressSuggestionList(
              query: address,
              onSelected: (choice) {
                ref
                    .read(pendingSpotsSyncProvider.notifier)
                    .confirmLocation(spot, choice);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
