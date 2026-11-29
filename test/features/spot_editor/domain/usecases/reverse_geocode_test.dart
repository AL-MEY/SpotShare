import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot_editor/domain/usecases/reverse_geocode.dart';

import '../../../../helpers/fake_geocoding_repository.dart';
import '../../../../helpers/spot_draft_fixtures.dart';

void main() {
  test('renvoie l\'adresse de la position dans la langue demandée', () async {
    final repository = FakeGeocodingRepository(address: '5 avenue Foch');
    final reverseGeocode = ReverseGeocode(repository);

    final address = await reverseGeocode(paris, languageCode: 'en');

    expect(address, '5 avenue Foch');
    expect(repository.reversed.single.position, paris);
    expect(repository.reversed.single.languageCode, 'en');
  });
}
