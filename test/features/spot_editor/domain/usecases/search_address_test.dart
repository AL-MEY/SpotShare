import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot_editor/domain/entities/address_suggestion.dart';
import 'package:spotshare/features/spot_editor/domain/usecases/search_address.dart';

import '../../../../helpers/fake_geocoding_repository.dart';
import '../../../../helpers/spot_draft_fixtures.dart';

void main() {
  const suggestion = AddressSuggestion(
    label: '1 rue de Rivoli',
    position: paris,
  );
  late FakeGeocodingRepository repository;
  late SearchAddress searchAddress;

  setUp(() {
    repository = FakeGeocodingRepository(suggestions: [suggestion]);
    searchAddress = SearchAddress(repository);
  });

  test('cherche le texte sans les espaces autour', () async {
    final result = await searchAddress('  rue de Rivoli ', languageCode: 'fr');

    expect(result, [suggestion]);
    expect(repository.queries.single.query, 'rue de Rivoli');
    expect(repository.queries.single.languageCode, 'fr');
  });

  test('sous 3 caractères, ne demande rien au serveur', () async {
    final result = await searchAddress(' ru ', languageCode: 'fr');

    expect(result, isEmpty);
    expect(repository.queries, isEmpty);
  });
}
