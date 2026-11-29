// Une suggestion telle que les Cloud Functions de géocodage la renvoient.
class AddressSuggestionDto {
  const AddressSuggestionDto({
    required this.label,
    required this.latitude,
    required this.longitude,
    this.confidence = 0,
  });

  // Le canal natif renvoie des Map sans type et des nombres parfois entiers.
  factory AddressSuggestionDto.fromMap(Map<Object?, Object?> map) =>
      AddressSuggestionDto(
        label: map['label']! as String,
        latitude: (map['latitude']! as num).toDouble(),
        longitude: (map['longitude']! as num).toDouble(),
        // Absente si la Function déployée est plus ancienne : 0 = « on ne sait pas ».
        confidence: (map['confidence'] as num?)?.toDouble() ?? 0,
      );

  final String label;
  final double latitude;
  final double longitude;
  final double confidence;
}
