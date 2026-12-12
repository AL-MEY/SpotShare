import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/error_bottom_sheet.dart';
import 'package:spotshare/core/widgets/location_picker.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot_editor/domain/entities/address_suggestion.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft_rules.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/location_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/spot_draft_issue_text.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/address_search_field.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/editor_issue_text.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/editor_step_title.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/location_picker_panel.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/pin_address_row.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotLocationStep extends ConsumerStatefulWidget {
  const SpotLocationStep({
    required this.spotId,
    required this.addressController,
    required this.locationPicker,
    super.key,
  });

  static const minHeight = 440.0;

  final String? spotId;
  final TextEditingController addressController;
  final LocationPickerBuilder locationPicker;

  @override
  ConsumerState<SpotLocationStep> createState() => _SpotLocationStepState();
}

class _SpotLocationStepState extends ConsumerState<SpotLocationStep> {
  final _picker = LocationPickerController();
  late final _initialCenter = ref
      .read(spotDraftProvider(widget.spotId))
      .location;
  Timer? _addressTimer;

  @override
  void dispose() {
    _addressTimer?.cancel();
    super.dispose();
  }

  SpotDraftNotifier get _draft =>
      ref.read(spotDraftProvider(widget.spotId).notifier);

  void _place(GeoPosition position) {
    _addressTimer?.cancel();
    _draft.setLocation(position);
    ref.read(addressQueryProvider(widget.spotId).notifier).clear();
  }

  void _onPinMoved(GeoPosition position) {
    _place(position);
    _addressTimer = Timer(addressSearchDelay, () => _fillAddress(position));
  }

  Future<void> _fillAddress(GeoPosition position) async {
    final reverseGeocode = ref.read(reverseGeocodeProvider);
    final languageCode = context.t.$meta.locale.languageCode;
    String? address;
    try {
      address = await reverseGeocode(position, languageCode: languageCode);
    } on Failure {
      address = null;
    }
    if (!mounted) return;
    if (ref.read(spotDraftProvider(widget.spotId)).location != position) {
      return;
    }
    widget.addressController.text = address ?? '';
  }

  void _useMyPosition() {
    final getPosition = ref.read(getCurrentPositionProvider);
    final reverseGeocode = ref.read(reverseGeocodeProvider);
    final languageCode = context.t.$meta.locale.languageCode;
    ref.read(locateControllerProvider.notifier).submit(() async {
      final position = await getPosition();
      if (!mounted) return;
      _place(position);
      _picker.moveTo(position);
      try {
        final address = await reverseGeocode(
          position,
          languageCode: languageCode,
        );
        if (mounted) widget.addressController.text = address;
      } on Failure {
        return;
      }
    });
  }

  void _select(AddressSuggestion suggestion) {
    FocusManager.instance.primaryFocus?.unfocus();
    _place(suggestion.position);
    widget.addressController.text = suggestion.label;
    _picker.moveTo(suggestion.position);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final theme = context.appTheme;
    final spotId = widget.spotId;
    ref.listen(locateControllerProvider, (_, next) {
      if (next case AsyncError(:final Failure error)) {
        showErrorBottomSheet(context, error, onRetry: _useMyPosition);
      }
    });
    final location = ref.watch(
      spotDraftProvider(spotId).select((draft) => draft.location),
    );
    final isOnline = ref.watch(isOnlineProvider).value ?? true;
    final needsPosition = spotId != null || isOnline;
    final showIssue =
        needsPosition && ref.watch(draftIssuesVisibleProvider(spotId));
    final issue = showIssue ? SpotDraftRules.location(location) : null;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: theme.spacing.spacingL),
        child: SizedBox(
          height: math.max(constraints.maxHeight, SpotLocationStep.minHeight),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: theme.spacing.spacingS,
            children: [
              EditorStepTitle(title: t.spotEditor.location.title),
              AddressSearchField(
                spotId: spotId,
                controller: widget.addressController,
              ),
              Expanded(
                child: LocationPickerPanel(
                  spotId: spotId,
                  map: widget.locationPicker(
                    context,
                    initialCenter: _initialCenter,
                    controller: _picker,
                    onMoved: _onPinMoved,
                  ),
                  isLocating: ref.watch(locateControllerProvider).isLoading,
                  onUseMyPosition: _useMyPosition,
                  onSuggestionSelected: _select,
                ),
              ),
              PinAddressRow(
                spotId: spotId,
                addressController: widget.addressController,
              ),
              if (issue != null) EditorIssueText(issue.message(t)),
              SizedBox(height: theme.spacing.spacing2xs),
            ],
          ),
        ),
      ),
    );
  }
}
