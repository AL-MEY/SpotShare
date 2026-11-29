import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

// Une adresse proposée par la recherche, avec sa position.
class AddressSuggestion {
  const AddressSuggestion({
    required this.label,
    required this.position,
    this.isExact = false,
  });

  final String label;
  final GeoPosition position;
  // Vrai si le service est certain d'avoir trouvé le lieu précis demandé (un bâtiment, pas une rue entière).
  // Faux dans le doute, y compris quand le service ne se prononce pas.
  final bool isExact;

  // L'adresse à retenir sans demander à l'utilisateur : seulement si elle est certaine et la seule à l'être.
  // null dans tous les autres cas : aucune suggestion, simple rue, plusieurs candidats.
  static AddressSuggestion? clearChoice(List<AddressSuggestion> suggestions) {
    final exact = [
      for (final suggestion in suggestions)
        if (suggestion.isExact) suggestion,
    ];
    return exact.length == 1 ? exact.single : null;
  }

  @override
  bool operator ==(Object other) =>
      other is AddressSuggestion &&
      other.label == label &&
      other.position == position &&
      other.isExact == isExact;

  @override
  int get hashCode => Object.hash(label, position, isExact);
}
