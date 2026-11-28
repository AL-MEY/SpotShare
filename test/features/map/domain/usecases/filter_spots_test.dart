import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/map/domain/usecases/filter_spots.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';

import '../../../../helpers/spot_fixtures.dart';

void main() {
  const filter = FilterSpots();
  final cafe = buildSpot(id: 'a', tags: ['calme']);
  final park = buildSpot(
    id: 'b',
    title: 'Jardin des Plantes',
    category: SpotCategory.park,
    address: '57 rue Cuvier, Paris',
    tags: ['Balade'],
  );

  test('sans filtre, renvoie tout dans le même ordre', () {
    expect(filter([cafe, park]), [cafe, park]);
  });

  test('filtre par catégorie', () {
    expect(filter([cafe, park], category: SpotCategory.park), [park]);
  });

  test('cherche dans le titre, les tags et l’adresse sans tenir compte de la casse', () {
    expect(filter([cafe, park], query: 'JARDIN'), [park]);
    expect(filter([cafe, park], query: 'balade'), [park]);
    expect(filter([cafe, park], query: 'cuvier'), [park]);
    expect(filter([cafe, park], query: '  café '), [cafe]);
  });

  test('combine catégorie et texte', () {
    expect(
      filter([cafe, park], category: SpotCategory.cafe, query: 'jardin'),
      isEmpty,
    );
  });
}
