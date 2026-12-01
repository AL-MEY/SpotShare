import 'package:flutter/material.dart';
import 'package:spotshare/core/widgets/location_picker.dart';
import 'package:spotshare/features/spot_editor/presentation/editor_step.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_info_step.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_location_step.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_photos_step.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_tags_step.dart';

class SpotEditorStepBody extends StatelessWidget {
  const SpotEditorStepBody({
    required this.step,
    required this.spotId,
    required this.title,
    required this.description,
    required this.address,
    required this.locationPicker,
    super.key,
  });

  final EditorStep step;
  final String? spotId;
  final TextEditingController title;
  final TextEditingController description;
  final TextEditingController address;
  final LocationPickerBuilder locationPicker;

  @override
  Widget build(BuildContext context) {
    return switch (step) {
      EditorStep.photos => SpotPhotosStep(spotId: spotId),
      EditorStep.location => SpotLocationStep(
        spotId: spotId,
        addressController: address,
        locationPicker: locationPicker,
      ),
      EditorStep.info => SpotInfoStep(
        spotId: spotId,
        titleController: title,
        descriptionController: description,
      ),
      EditorStep.tags => SpotTagsStep(spotId: spotId, titleController: title),
    };
  }
}
