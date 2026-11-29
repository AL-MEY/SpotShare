import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/error_bottom_sheet.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/spot_editor/domain/entities/address_suggestion.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft_rules.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/location_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/spot_draft_issue_text.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/address_search_field.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/address_suggestions.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/editor_section.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/location_status.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Où est le spot : par la position de l'appareil, ou en cherchant une adresse.
class SpotLocationSection extends ConsumerWidget {
  const SpotLocationSection({
    required this.spotId,
    required this.addressController,
    super.key,
  });

  final String? spotId;
  final TextEditingController addressController;

  void _useMyPosition(BuildContext context, WidgetRef ref) {
    final getPosition = ref.read(getCurrentPositionProvider);
    final reverseGeocode = ref.read(reverseGeocodeProvider);
    final draft = ref.read(spotDraftProvider(spotId).notifier);
    final query = ref.read(addressQueryProvider(spotId).notifier);
    final languageCode = context.t.$meta.locale.languageCode;
    ref.read(locateControllerProvider.notifier).submit(() async {
      final position = await getPosition();
      draft.setLocation(position);
      query.clear();
      try {
        final address = await reverseGeocode(
          position,
          languageCode: languageCode,
        );
        if (context.mounted) addressController.text = address;
      } on Failure {
        // La position est gardée ; l'adresse reste à saisir à la main.
      }
    });
  }

  void _select(WidgetRef ref, AddressSuggestion suggestion) {
    addressController.text = suggestion.label;
    ref
        .read(spotDraftProvider(spotId).notifier)
        .setLocation(suggestion.position);
    ref.read(addressQueryProvider(spotId).notifier).clear();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final theme = context.appTheme;
    ref.listen(locateControllerProvider, (_, next) {
      if (next case AsyncError(:final Failure error)) {
        showErrorBottomSheet(
          context,
          error,
          onRetry: () => _useMyPosition(context, ref),
        );
      }
    });
    final isLocating = ref.watch(locateControllerProvider).isLoading;
    final location = ref.watch(
      spotDraftProvider(spotId).select((draft) => draft.location),
    );
    // Création hors ligne : une adresse tapée suffit, c'est le champ d'adresse qui porte l'erreur.
    final isOnline = ref.watch(isOnlineProvider).value ?? true;
    final needsPosition = spotId != null || isOnline;
    final showIssue =
        needsPosition && ref.watch(draftIssuesVisibleProvider(spotId));
    return EditorSection(
      title: t.spotEditor.sections.location,
      error: showIssue ? SpotDraftRules.location(location)?.message(t) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: theme.spacing.spacingXs,
        children: [
          OutlinedButton.icon(
            onPressed: isLocating ? null : () => _useMyPosition(context, ref),
            icon: const Icon(Icons.my_location),
            label: Text(t.spotEditor.location.useMyPosition),
          ),
          AddressSearchField(spotId: spotId, controller: addressController),
          AddressSuggestions(
            spotId: spotId,
            onSelected: (suggestion) => _select(ref, suggestion),
          ),
          LocationStatus(spotId: spotId),
        ],
      ),
    );
  }
}
