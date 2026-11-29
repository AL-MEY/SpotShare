import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft.dart';

const paris = GeoPosition(latitude: 48.8566, longitude: 2.3522);

// Brouillon valide par défaut : chaque test ne change que ce qu'il vérifie.
SpotDraft buildDraft({
  String title = 'Café du coin',
  String description = 'Un café tranquille',
  SpotCategory? category = SpotCategory.cafe,
  String address = '1 rue de Rivoli, Paris',
  GeoPosition? location = paris,
  List<DraftMedia> media = const [LocalPhoto('/tmp/photo1.jpg')],
  List<String> tags = const ['calme'],
}) => SpotDraft(
  title: title,
  description: description,
  category: category,
  address: address,
  location: location,
  media: media,
  tags: tags,
);

// Spot en attente de publication, valide par défaut.
PendingSpot buildPending({
  String spotId = 'p1',
  String authorId = 'uid',
  SpotDraft? draft,
  DateTime? queuedAt,
  PendingSpotStatus status = PendingSpotStatus.waiting,
}) => PendingSpot(
  spotId: spotId,
  authorId: authorId,
  draft: draft ?? buildDraft(),
  queuedAt: queuedAt ?? DateTime(2026, 11, 29),
  status: status,
);

// Spot enregistré hors ligne avec une adresse tapée : il n'a pas encore de position.
PendingSpot buildUnplacedPending({
  String spotId = 'p1',
  String address = 'place du tertre',
}) => PendingSpot(
  spotId: spotId,
  authorId: 'uid',
  draft: SpotDraft(
    title: 'Belvédère',
    category: SpotCategory.viewpoint,
    address: address,
    media: const [LocalPhoto('/tmp/photo1.jpg')],
  ),
  queuedAt: DateTime(2026, 11, 29),
  status: PendingSpotStatus.needsLocation,
);
