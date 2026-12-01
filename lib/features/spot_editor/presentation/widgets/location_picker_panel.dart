import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot_editor/domain/entities/address_suggestion.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/address_suggestions.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/map_hint_pill.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/my_position_button.dart';

class LocationPickerPanel extends StatelessWidget {
  const LocationPickerPanel({
    required this.spotId,
    required this.map,
    required this.isLocating,
    required this.onUseMyPosition,
    required this.onSuggestionSelected,
    super.key,
  });

  final String? spotId;
  final Widget map;
  final bool isLocating;
  final VoidCallback onUseMyPosition;
  final ValueChanged<AddressSuggestion> onSuggestionSelected;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final gap = theme.spacing.spacingS;
    return ClipRRect(
      borderRadius: BorderRadius.circular(theme.radius.rM),
      child: ColoredBox(
        color: theme.colors.mapLand,
        child: Stack(
          children: [
            Positioned.fill(child: map),
            Positioned(
              top: gap,
              left: gap,
              right: gap,
              child: const Center(child: MapHintPill()),
            ),
            Positioned(
              left: gap,
              bottom: gap,
              child: MyPositionButton(
                isLoading: isLocating,
                onPressed: onUseMyPosition,
              ),
            ),
            Positioned.fill(
              child: AddressSuggestions(
                spotId: spotId,
                onSelected: onSuggestionSelected,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
