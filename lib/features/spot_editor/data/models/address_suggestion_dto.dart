// Une suggestion telle que les Cloud Functions de géocodage la renvoient.
class AddressSuggestionDto {
  const AddressSuggestionDto({
    required this.label,
    required this.latitude,
    required this.longitude,
  });

  // Le canal natif renvoie des Map sans type et des nombres parfois entiers.
  factory AddressSuggestionDto.fromMap(Map<Object?, Object?> map) =>
      AddressSuggestionDto(
        label: map['label']! as String,
        latitude: (map['latitude']! as num).toDouble(),
        longitude: (map['longitude']! as num).toDouble(),
      );

  final String label;
  final double latitude;
  final double longitude;
}
