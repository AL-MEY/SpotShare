import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot_editor/domain/entities/address_suggestion.dart';
import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';
import 'package:spotshare/features/spot_editor/domain/usecases/search_address.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/pending_spot_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/address_suggestion_list.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Un spot enregistré hors ligne avec une adresse tapée : l'utilisateur la complète si besoin, puis choisit le bon lieu.
class ConfirmAddressSheet extends ConsumerStatefulWidget {
  const ConfirmAddressSheet({required this.spot, super.key});

  final PendingSpot spot;

  @override
  ConsumerState<ConfirmAddressSheet> createState() =>
      _ConfirmAddressSheetState();
}

class _ConfirmAddressSheetState extends ConsumerState<ConfirmAddressSheet> {
  // Pré-rempli avec l'adresse tapée hors ligne ; ce texte est un état visuel local, il ne quitte pas la feuille.
  late final _address = TextEditingController(text: widget.spot.draft.address);

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  void _confirm(AddressSuggestion choice) {
    ref
        .read(pendingSpotsSyncProvider.notifier)
        .confirmLocation(widget.spot, choice);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t.spotEditor;
    final theme = context.appTheme;
    return SafeArea(
      child: SingleChildScrollView(
        // Le clavier recouvre le bas de l'écran : on remonte le contenu d'autant.
        padding: EdgeInsets.fromLTRB(
          theme.spacing.spacingL,
          0,
          theme.spacing.spacingL,
          MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: theme.spacing.spacingXs,
          children: [
            Text(
              t.offline.confirmTitle(title: widget.spot.draft.title),
              style: theme.textStyles.h3,
            ),
            Text(
              t.offline.confirmHint,
              style: theme.textStyles.b3.copyWith(
                color: theme.colors.foregroundMuted,
              ),
            ),
            TextField(
              controller: _address,
              maxLength: Spot.addressMaxLength,
              textInputAction: TextInputAction.search,
              keyboardType: TextInputType.streetAddress,
              decoration: InputDecoration(
                labelText: t.location.address,
                prefixIcon: const Icon(Icons.search),
              ),
            ),
            // Ne reconstruit que la liste à chaque frappe ; la recherche elle-même attend la fin de la saisie.
            ValueListenableBuilder(
              valueListenable: _address,
              builder: (context, value, _) {
                final query = value.text.trim();
                if (query.length < SearchAddress.minQueryLength) {
                  return const SizedBox.shrink();
                }
                return AddressSuggestionList(
                  query: query,
                  onSelected: _confirm,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
