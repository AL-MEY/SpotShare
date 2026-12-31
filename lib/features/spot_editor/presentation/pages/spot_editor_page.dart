import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/widgets/app_top_bar.dart';
import 'package:spotshare/core/widgets/location_picker.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_permissions.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_editor_form.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_editor_unavailable.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Une seule page pour deux modes : création ([spotId] null) et édition.
class SpotEditorPage extends ConsumerWidget {
  const SpotEditorPage({required this.locationPicker, this.spotId, super.key});

  final String? spotId;
  final LocationPickerBuilder locationPicker;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = spotId;
    if (id == null) return SpotEditorForm(locationPicker: locationPicker);
    final userId = ref.watch(currentUserIdProvider);
    return switch (ref.watch(editedSpotProvider(id))) {
      AsyncData(value: final spot) =>
        SpotPermissions.canEdit(spot, userId: userId)
            ? SpotEditorForm(spot: spot, locationPicker: locationPicker)
            : const SpotEditorUnavailable(failure: PermissionFailure()),
      AsyncError(:final error) => SpotEditorUnavailable(
        failure: error is Failure ? error : UnknownFailure(error),
        onRetry: () => ref.invalidate(editedSpotProvider(id)),
      ),
      _ => Scaffold(
        appBar: AppTopBar(title: context.t.spotEditor.editTitle),
        body: const Center(child: CircularProgressIndicator()),
      ),
    };
  }
}
