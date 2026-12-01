import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot/presentation/travel_estimate.dart';

void main() {
  test('350 m à pied prennent 5 min à 5 km/h, arrondi au-dessus', () {
    expect(travelMinutes(350, TravelMode.walking), 5);
  });

  test('1 km prend 12 min à pied, 4 min à vélo et 2 min en voiture', () {
    expect(travelMinutes(1000, TravelMode.walking), 12);
    expect(travelMinutes(1000, TravelMode.cycling), 4);
    expect(travelMinutes(1000, TravelMode.driving), 2);
  });

  test('une distance nulle donne au moins 1 min', () {
    expect(travelMinutes(0, TravelMode.walking), 1);
    expect(travelMinutes(10, TravelMode.driving), 1);
  });

  test('plus le mode est rapide, plus le trajet est court', () {
    const meters = 4200.0;
    expect(
      travelMinutes(meters, TravelMode.walking),
      greaterThan(travelMinutes(meters, TravelMode.cycling)),
    );
    expect(
      travelMinutes(meters, TravelMode.cycling),
      greaterThan(travelMinutes(meters, TravelMode.driving)),
    );
  });
}
