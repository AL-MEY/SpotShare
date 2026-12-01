import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot_editor/domain/entities/address_suggestion.dart';
import 'package:spotshare/features/spot_editor/domain/usecases/search_address.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/location_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/address_suggestion_list.dart';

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
    final theme = context.appTheme;
    final query = ref.watch(addressQueryProvider(spotId));
    if (query.length < SearchAddress.minQueryLength) {
      return const SizedBox.shrink();
    }
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: EdgeInsets.all(theme.spacing.spacingS),
        child: Material(
          color: theme.colors.surface,
          borderRadius: BorderRadius.circular(theme.radius.rM),
          clipBehavior: Clip.antiAlias,
          elevation: theme.spacing.spacing2xs,
          shadowColor: theme.colors.scrim,
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: theme.spacing.spacingM,
              vertical: theme.spacing.spacingS,
            ),
            child: AddressSuggestionList(query: query, onSelected: onSelected),
          ),
        ),
      ),
    );
  }
}
