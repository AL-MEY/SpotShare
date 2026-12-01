import 'package:flutter/widgets.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

class LocationPickerController {
  void Function(GeoPosition target)? _moveTo;

  void attach(void Function(GeoPosition target)? moveTo) => _moveTo = moveTo;

  void moveTo(GeoPosition target) => _moveTo?.call(target);
}

typedef LocationPickerBuilder = Widget Function(
  BuildContext context, {
  required GeoPosition? initialCenter,
  required LocationPickerController controller,
  required ValueChanged<GeoPosition> onMoved,
});
