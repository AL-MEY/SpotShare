// Un spot en attente tel qu'il est écrit dans le fichier JSON de la file.
class PendingSpotDto {
  const PendingSpotDto({
    required this.spotId,
    required this.authorId,
    required this.queuedAtMillis,
    required this.status,
    required this.title,
    required this.description,
    required this.category,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.photoPaths,
    required this.tags,
  });

  factory PendingSpotDto.fromJson(Map<String, dynamic> json) => PendingSpotDto(
    spotId: json['spotId'] as String,
    authorId: json['authorId'] as String,
    queuedAtMillis: json['queuedAtMillis'] as int,
    status: json['status'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    category: json['category'] as String,
    address: json['address'] as String,
    latitude: (json['latitude'] as num?)?.toDouble(),
    longitude: (json['longitude'] as num?)?.toDouble(),
    photoPaths: (json['photoPaths'] as List<dynamic>).cast<String>(),
    tags: (json['tags'] as List<dynamic>).cast<String>(),
  );

  final String spotId;
  final String authorId;
  final int queuedAtMillis;
  final String status;
  final String title;
  final String description;
  final String category;
  final String address;
  // Absentes pour un spot enregistré avec une adresse tapée, pas encore placé.
  final double? latitude;
  final double? longitude;
  // Chemins des photos sur l'appareil : un spot créé hors ligne n'a encore rien en ligne.
  final List<String> photoPaths;
  final List<String> tags;

  Map<String, dynamic> toJson() => {
    'spotId': spotId,
    'authorId': authorId,
    'queuedAtMillis': queuedAtMillis,
    'status': status,
    'title': title,
    'description': description,
    'category': category,
    'address': address,
    'latitude': latitude,
    'longitude': longitude,
    'photoPaths': photoPaths,
    'tags': tags,
  };
}
