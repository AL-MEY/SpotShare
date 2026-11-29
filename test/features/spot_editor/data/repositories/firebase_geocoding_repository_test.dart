import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot_editor/data/datasources/geocoding_remote_data_source.dart';
import 'package:spotshare/features/spot_editor/data/models/address_suggestion_dto.dart';
import 'package:spotshare/features/spot_editor/data/repositories/firebase_geocoding_repository.dart';
import 'package:spotshare/features/spot_editor/domain/entities/address_suggestion.dart';

class _MockRemote extends Mock implements GeocodingRemoteDataSource {}

const _paris = GeoPosition(latitude: 48.8566, longitude: 2.3522);
const _dto = AddressSuggestionDto(
  label: '1 rue de Rivoli, Paris',
  latitude: 48.8566,
  longitude: 2.3522,
);

void main() {
  late _MockRemote remote;
  late FirebaseGeocodingRepository repository;

  void whenReverseReturns(List<AddressSuggestionDto> dtos) {
    when(
      () => remote.reverse(
        latitude: any(named: 'latitude'),
        longitude: any(named: 'longitude'),
        languageCode: any(named: 'languageCode'),
      ),
    ).thenAnswer((_) async => dtos);
  }

  setUp(() {
    remote = _MockRemote();
    repository = FirebaseGeocodingRepository(remote);
  });

  test('search convertit les suggestions en entités', () async {
    when(() => remote.search('rivoli', languageCode: 'fr'))
        .thenAnswer((_) async => [_dto]);

    final suggestions = await repository.search('rivoli', languageCode: 'fr');

    expect(suggestions, const [
      AddressSuggestion(label: '1 rue de Rivoli, Paris', position: _paris),
    ]);
  });

  test('search convertit une panne du service en NetworkFailure', () {
    when(
      () => remote.search(any(), languageCode: any(named: 'languageCode')),
    ).thenThrow(FirebaseFunctionsException(message: 'x', code: 'unavailable'));

    expect(
      repository.search('rivoli', languageCode: 'fr'),
      throwsA(isA<NetworkFailure>()),
    );
  });

  test('addressOf renvoie le libellé de la première suggestion', () async {
    whenReverseReturns([_dto]);

    final address = await repository.addressOf(_paris, languageCode: 'en');

    expect(address, '1 rue de Rivoli, Paris');
    verify(
      () => remote.reverse(
        latitude: 48.8566,
        longitude: 2.3522,
        languageCode: 'en',
      ),
    ).called(1);
  });

  test('addressOf signale une position sans adresse connue', () {
    whenReverseReturns(const []);

    expect(
      repository.addressOf(_paris, languageCode: 'fr'),
      throwsA(isA<NotFoundFailure>()),
    );
  });
}
