import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/features/spot_editor/data/datasources/geocoding_remote_data_source.dart';

class _MockFunctions extends Mock implements FirebaseFunctions {}

class _MockCallable extends Mock implements HttpsCallable {}

class _MockResult extends Mock implements HttpsCallableResult<dynamic> {}

void main() {
  late _MockFunctions functions;
  late _MockCallable callable;
  late GeocodingRemoteDataSource dataSource;

  void whenFunctionReturns(Object? data) {
    final result = _MockResult();
    when(() => result.data).thenReturn(data);
    when(() => callable.call<dynamic>(any<dynamic>()))
        .thenAnswer((_) async => result);
  }

  setUp(() {
    functions = _MockFunctions();
    callable = _MockCallable();
    dataSource = GeocodingRemoteDataSource(functions);
    when(() => functions.httpsCallable(any())).thenReturn(callable);
  });

  test('search appelle searchAddress avec le texte et la langue', () async {
    whenFunctionReturns({
      'suggestions': [
        {'label': '1 rue de Rivoli', 'latitude': 48.85, 'longitude': 2},
      ],
    });

    final suggestions = await dataSource.search('rivoli', languageCode: 'fr');

    verify(() => functions.httpsCallable('searchAddress')).called(1);
    verify(() => callable.call<dynamic>({'query': 'rivoli', 'lang': 'fr'}))
        .called(1);
    expect(suggestions.single.label, '1 rue de Rivoli');
    expect(suggestions.single.latitude, 48.85);
    expect(suggestions.single.longitude, 2.0);
  });

  test('reverse appelle reverseGeocode avec la position', () async {
    whenFunctionReturns({'suggestions': <Object?>[]});

    final suggestions = await dataSource.reverse(
      latitude: 48.85,
      longitude: 2.35,
      languageCode: 'en',
    );

    verify(() => functions.httpsCallable('reverseGeocode')).called(1);
    verify(
      () => callable.call<dynamic>({
        'latitude': 48.85,
        'longitude': 2.35,
        'lang': 'en',
      }),
    ).called(1);
    expect(suggestions, isEmpty);
  });

  test('une réponse sans suggestions donne une liste vide', () async {
    whenFunctionReturns(<Object?, Object?>{});

    expect(await dataSource.search('rivoli', languageCode: 'fr'), isEmpty);
  });

  test(
    'lit si l\'adresse est certaine, faux quand ce n\'est pas dit',
    () async {
      whenFunctionReturns({
        'suggestions': [
          {'label': 'A', 'latitude': 1, 'longitude': 2, 'exact': true},
          {'label': 'B', 'latitude': 1, 'longitude': 2, 'exact': false},
          {'label': 'C', 'latitude': 1, 'longitude': 2},
        ],
      });

      final suggestions = await dataSource.search('rivoli', languageCode: 'fr');

      expect(suggestions.map((s) => s.isExact), [true, false, false]);
    },
  );
}
