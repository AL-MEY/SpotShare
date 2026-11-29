import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';

// Ce que l'utilisateur saisit dans le formulaire, avant publication.
class SpotDraft {
  const SpotDraft({
    this.title = '',
    this.description = '',
    this.category,
    this.address = '',
    this.location,
    this.media = const [],
    this.tags = const [],
  });

  // Brouillon pré-rempli pour modifier un spot existant.
  factory SpotDraft.fromSpot(Spot spot) => SpotDraft(
    title: spot.title,
    description: spot.description,
    category: spot.category,
    address: spot.address,
    location: spot.location,
    media: [for (final media in spot.media) ExistingMedia(media)],
    tags: spot.tags,
  );

  final String title;
  final String description;
  // null tant que rien n'est choisi.
  final SpotCategory? category;
  final String address;
  final GeoPosition? location;
  final List<DraftMedia> media;
  final List<String> tags;

  SpotDraft copyWith({
    String? title,
    String? description,
    SpotCategory? category,
    String? address,
    GeoPosition? location,
    List<DraftMedia>? media,
    List<String>? tags,
  }) => SpotDraft(
    title: title ?? this.title,
    description: description ?? this.description,
    category: category ?? this.category,
    address: address ?? this.address,
    location: location ?? this.location,
    media: media ?? this.media,
    tags: tags ?? this.tags,
  );

  @override
  bool operator ==(Object other) =>
      other is SpotDraft &&
      other.title == title &&
      other.description == description &&
      other.category == category &&
      other.address == address &&
      other.location == location &&
      _listEquals(other.media, media) &&
      _listEquals(other.tags, tags);

  @override
  int get hashCode => Object.hash(
    title,
    description,
    category,
    address,
    location,
    Object.hashAll(media),
    Object.hashAll(tags),
  );
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
