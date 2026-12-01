import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/widgets/location_picker.dart';
import 'package:spotshare/features/map/presentation/widgets/location_picker_map.dart';

final locationPickerBuilderProvider = Provider<LocationPickerBuilder>(
  (ref) =>
      (
        context, {
        required initialCenter,
        required controller,
        required onMoved,
      }) => LocationPickerMap(
        initialCenter: initialCenter,
        controller: controller,
        onMoved: onMoved,
      ),
);
