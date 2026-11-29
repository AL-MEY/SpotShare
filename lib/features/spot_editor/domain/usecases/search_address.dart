import 'package:spotshare/features/spot_editor/domain/entities/address_suggestion.dart';
import 'package:spotshare/features/spot_editor/domain/repositories/geocoding_repository.dart';

class SearchAddress {
  const SearchAddress(this._repository);

  // En dessous, la recherche est trop vague : on n'appelle pas le serveur.
  static const minQueryLength = 3;

  final GeocodingRepository _repository;

  Future<List<AddressSuggestion>> call(
    String query, {
    required String languageCode,
  }) async {
    final trimmed = query.trim();
    if (trimmed.length < minQueryLength) return const [];
    return _repository.search(trimmed, languageCode: languageCode);
  }
}
