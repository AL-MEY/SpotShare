import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot_editor/domain/entities/address_suggestion.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/location_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/address_suggestion_tile.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Les adresses proposées pour [query] : chargement, liste, vide ou erreur.
// Sert au champ d'adresse du formulaire et à la confirmation d'un spot en attente.
class AddressSuggestionList extends ConsumerWidget {
  const AddressSuggestionList({
    required this.query,
    required this.onSelected,
    super.key,
  });

  final String query;
  final ValueChanged<AddressSuggestion> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final theme = context.appTheme;
    final search = (text: query, languageCode: t.$meta.locale.languageCode);
    final muted = theme.textStyles.b3.copyWith(
      color: theme.colors.foregroundMuted,
    );
    return switch (ref.watch(addressSuggestionsProvider(search))) {
      AsyncData(value: final suggestions) when suggestions.isEmpty => Text(
        t.spotEditor.location.noSuggestion,
        style: muted,
      ),
      AsyncData(value: final suggestions) => Column(
        children: [
          for (final suggestion in suggestions)
            AddressSuggestionTile(
              suggestion: suggestion,
              onTap: () => onSelected(suggestion),
            ),
        ],
      ),
      AsyncError() => Text(
        t.spotEditor.location.searchUnavailable,
        style: muted,
      ),
      _ => Text(t.spotEditor.location.searching, style: muted),
    };
  }
}
