import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/features/spot_editor/domain/entities/address_suggestion.dart';
import 'package:spotshare/features/spot_editor/domain/usecases/search_address.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/location_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/address_suggestion_list.dart';

// Suggestions pour le texte en cours de saisie dans le champ d'adresse du formulaire.
class AddressSuggestions extends ConsumerWidget {
  const AddressSuggestions({
    required this.spotId,
    required this.onSelected,
    super.key,
  });

  final String? spotId;
  final ValueChanged<AddressSuggestion> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(addressQueryProvider(spotId));
    if (query.length < SearchAddress.minQueryLength) {
      return const SizedBox.shrink();
    }
    return AddressSuggestionList(query: query, onSelected: onSelected);
  }
}
