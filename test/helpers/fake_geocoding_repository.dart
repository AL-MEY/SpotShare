import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot_editor/domain/entities/address_suggestion.dart';
import 'package:spotshare/features/spot_editor/domain/repositories/geocoding_repository.dart';

class FakeGeocodingRepository implements GeocodingRepository {
  FakeGeocodingRepository({
    this.suggestions = const [],
    this.address = '1 rue de Rivoli, Paris',
  });

  List<AddressSuggestion> suggestions;
  String address;
  Failure? failure;
  final queries = <({String query, String languageCode})>[];
  final reversed = <({GeoPosition position, String languageCode})>[];

  @override
  Future<List<AddressSuggestion>> search(
    String query, {
    required String languageCode,
  }) async {
    final failure = this.failure;
    if (failure != null) throw failure;
    queries.add((query: query, languageCode: languageCode));
    return suggestions;
  }

  @override
  Future<String> addressOf(
    GeoPosition position, {
    required String languageCode,
  }) async {
    final failure = this.failure;
    if (failure != null) throw failure;
    reversed.add((position: position, languageCode: languageCode));
    return address;
  }
}
