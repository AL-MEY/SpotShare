import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

// Une adresse proposée par la recherche, avec sa position.
class AddressSuggestion {
  const AddressSuggestion({required this.label, required this.position});

  final String label;
  final GeoPosition position;

  @override
  bool operator ==(Object other) =>
      other is AddressSuggestion &&
      other.label == label &&
      other.position == position;

  @override
  int get hashCode => Object.hash(label, position);
}
