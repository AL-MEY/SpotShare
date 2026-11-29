import 'package:cloud_functions/cloud_functions.dart';
import 'package:spotshare/features/spot_editor/data/models/address_suggestion_dto.dart';

// Appelle les Cloud Functions de géocodage : la clé du service reste côté serveur, jamais dans l'app.
class GeocodingRemoteDataSource {
  GeocodingRemoteDataSource(this._functions);

  final FirebaseFunctions _functions;

  Future<List<AddressSuggestionDto>> search(
    String query, {
    required String languageCode,
  }) => _call('searchAddress', {'query': query, 'lang': languageCode});

  Future<List<AddressSuggestionDto>> reverse({
    required double latitude,
    required double longitude,
    required String languageCode,
  }) => _call('reverseGeocode', {
    'latitude': latitude,
    'longitude': longitude,
    'lang': languageCode,
  });

  Future<List<AddressSuggestionDto>> _call(
    String function,
    Map<String, Object> parameters,
  ) async {
    final result = await _functions
        .httpsCallable(function)
        .call<dynamic>(parameters);
    final data = result.data as Map<Object?, Object?>;
    final suggestions = data['suggestions'] as List<Object?>? ?? const [];
    return [
      for (final suggestion in suggestions)
        AddressSuggestionDto.fromMap(suggestion! as Map<Object?, Object?>),
    ];
  }
}
