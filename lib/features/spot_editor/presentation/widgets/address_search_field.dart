import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft_rules.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/location_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/spot_draft_issue_text.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Champ d'adresse : ce qu'on y tape lance la recherche de suggestions, et reste modifiable à la main.
class AddressSearchField extends ConsumerWidget {
  const AddressSearchField({
    required this.spotId,
    required this.controller,
    super.key,
  });

  final String? spotId;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    // Création hors ligne avec une position : l'adresse est facultative, elle sera cherchée à la publication.
    final isOnline = ref.watch(isOnlineProvider).value ?? true;
    final hasLocation = ref.watch(
      spotDraftProvider(spotId).select((draft) => draft.location != null),
    );
    final allowEmpty = spotId == null && !isOnline && hasLocation;
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: t.spotEditor.location.address,
        hintText: t.spotEditor.location.addressHint,
        prefixIcon: const Icon(Icons.search),
      ),
      maxLength: Spot.addressMaxLength,
      textInputAction: TextInputAction.search,
      keyboardType: TextInputType.streetAddress,
      onChanged: ref.read(addressQueryProvider(spotId).notifier).set,
      validator: (value) => SpotDraftRules.address(
        value ?? '',
        allowEmpty: allowEmpty,
      )?.message(t),
    );
  }
}
