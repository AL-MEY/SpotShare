enum TravelMode {
  walking(speedInKmPerHour: 5),
  cycling(speedInKmPerHour: 15),
  driving(speedInKmPerHour: 30);

  const TravelMode({required this.speedInKmPerHour});

  final int speedInKmPerHour;
}

int travelMinutes(double meters, TravelMode mode) {
  final metersPerHour = mode.speedInKmPerHour * 1000;
  final minutes = (meters * 60 / metersPerHour).ceil();
  return minutes < 1 ? 1 : minutes;
}
