import 'package:flutter/material.dart';
import 'package:spotshare/core/widgets/location_picker.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

class FakeLocationPicker extends StatefulWidget {
  const FakeLocationPicker({
    super.key,
    required this.initialCenter,
    required this.controller,
    required this.onMoved,
  });

  static Widget builder(
    BuildContext context, {
    required GeoPosition? initialCenter,
    required LocationPickerController controller,
    required ValueChanged<GeoPosition> onMoved,
  }) => FakeLocationPicker(
    initialCenter: initialCenter,
    controller: controller,
    onMoved: onMoved,
  );

  final GeoPosition? initialCenter;
  final LocationPickerController controller;
  final ValueChanged<GeoPosition> onMoved;

  @override
  State<FakeLocationPicker> createState() => FakeLocationPickerState();
}

class FakeLocationPickerState extends State<FakeLocationPicker> {
  final moves = <GeoPosition>[];

  @override
  void initState() {
    super.initState();
    widget.controller.attach(moves.add);
  }

  @override
  void dispose() {
    widget.controller.attach(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
