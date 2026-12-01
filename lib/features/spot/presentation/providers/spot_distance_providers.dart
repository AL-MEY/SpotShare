import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/geo/geo_distance.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';

final spotViewerPositionProvider = FutureProvider.autoDispose<GeoPosition?>((
  ref,
) async {
  try {
    return await ref.watch(getCurrentPositionProvider)();
  } on Failure {
    return null;
  }
}, retry: (_, _) => null);

final spotDistanceProvider = Provider.autoDispose.family<double?, String>((
  ref,
  spotId,
) {
  final position = ref.watch(spotViewerPositionProvider).value;
  final location = ref.watch(
    spotContentProvider(spotId).select((s) => s.value?.location),
  );
  if (position == null || location == null) return null;
  return distanceInMeters(
    position.latitude,
    position.longitude,
    location.latitude,
    location.longitude,
  );
});
