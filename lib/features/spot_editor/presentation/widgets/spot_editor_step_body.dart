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
    required this.forward,
    required this.spotId,
    required this.title,
    required this.description,
    required this.address,
    required this.locationPicker,
    super.key,
  });

  final EditorStep step;
  final bool forward;
  final String? spotId;
  final TextEditingController title;
  final TextEditingController description;
  final TextEditingController address;
  final LocationPickerBuilder locationPicker;

  static const _shift = 0.15;

  Widget _transition(Widget child, Animation<double> animation) {
    final incoming = child.key == ValueKey(step);
    final dx = incoming == forward ? _shift : -_shift;
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween(
          begin: Offset(dx, 0),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: Durations.medium2,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: _transition,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, ?current],
      ),
      child: KeyedSubtree(key: ValueKey(step), child: _stepFor(step)),
    );
  }

  Widget _stepFor(EditorStep step) {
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
