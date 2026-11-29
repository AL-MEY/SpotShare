// Une suggestion telle que les Cloud Functions de géocodage la renvoient.
class AddressSuggestionDto {
  const AddressSuggestionDto({
    required this.label,
    required this.latitude,
    required this.longitude,
    this.isExact = false,
  });

  // Le canal natif renvoie des Map sans type et des nombres parfois entiers.
  factory AddressSuggestionDto.fromMap(Map<Object?, Object?> map) =>
      AddressSuggestionDto(
        label: map['label']! as String,
        latitude: (map['latitude']! as num).toDouble(),
        longitude: (map['longitude']! as num).toDouble(),
        // Absent si la Function déployée est plus ancienne : dans le doute, l'adresse n'est pas certaine.
        isExact: map['exact'] == true,
      );

  final String label;
  final double latitude;
  final double longitude;
  final bool isExact;
}
