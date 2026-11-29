import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

// Une adresse proposée par la recherche, avec sa position.
class AddressSuggestion {
  const AddressSuggestion({
    required this.label,
    required this.position,
    this.confidence = 0,
  });

  // À partir de cette note, le service estime que l'adresse trouvée est bien celle demandée.
  static const confidentMatch = 0.9;

  final String label;
  final GeoPosition position;
  // Note du service, de 0 à 1 ; 0 quand il ne la donne pas.
  final double confidence;

  // La seule adresse plausible parmi [suggestions] ; null s'il n'y en a aucune ou s'il faut demander à l'utilisateur.
  static AddressSuggestion? clearChoice(List<AddressSuggestion> suggestions) {
    if (suggestions.isEmpty) return null;
    final first = suggestions.first;
    if (suggestions.length == 1) return first;
    final othersAreUnlikely = suggestions
        .skip(1)
        .every((other) => other.confidence < confidentMatch);
    return first.confidence >= confidentMatch && othersAreUnlikely
        ? first
        : null;
  }

  @override
  bool operator ==(Object other) =>
      other is AddressSuggestion &&
      other.label == label &&
      other.position == position &&
      other.confidence == confidence;

  @override
  int get hashCode => Object.hash(label, position, confidence);
}
