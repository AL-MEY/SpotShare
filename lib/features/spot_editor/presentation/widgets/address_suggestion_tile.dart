import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/features/spot_editor/domain/entities/address_suggestion.dart';

class AddressSuggestionTile extends StatelessWidget {
  const AddressSuggestionTile({
    required this.suggestion,
    required this.onTap,
    super.key,
  });

  final AddressSuggestion suggestion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.place_outlined),
      title: Text(suggestion.label),
      dense: true,
      contentPadding: EdgeInsets.zero,
      onTap: AppHaptics.withSelection(onTap),
    );
  }
}
