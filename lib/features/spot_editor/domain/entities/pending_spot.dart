import 'package:spotshare/features/spot_editor/domain/entities/address_suggestion.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft.dart';

enum PendingSpotStatus {
  // Attend le réseau : sera publié au prochain essai.
  waiting,
  // Enregistré avec une adresse tapée mais sans position : il faut d'abord trouver où il est.
  needsLocation,
  // Refusé pour une autre raison que le réseau : ne repart que si l'utilisateur le demande.
  failed,
}

// Un spot créé hors ligne, gardé sur l'appareil en attendant d'être publié.
class PendingSpot {
  const PendingSpot({
    required this.spotId,
    required this.authorId,
    required this.draft,
    required this.queuedAt,
    this.status = PendingSpotStatus.waiting,
  });

  // Fixé dès la mise en attente : rejouer l'envoi réécrit le même spot au lieu d'en créer un second.
  final String spotId;
  final String authorId;
  final SpotDraft draft;
  final DateTime queuedAt;
  final PendingSpotStatus status;

  PendingSpot copyWith({SpotDraft? draft, PendingSpotStatus? status}) =>
      PendingSpot(
        spotId: spotId,
        authorId: authorId,
        draft: draft ?? this.draft,
        queuedAt: queuedAt,
        status: status ?? this.status,
      );

  // Le même spot une fois son adresse retrouvée : il a une position, il peut partir.
  PendingSpot locatedAt(AddressSuggestion choice) => copyWith(
    draft: draft.copyWith(address: choice.label, location: choice.position),
    status: PendingSpotStatus.waiting,
  );

  @override
  bool operator ==(Object other) =>
      other is PendingSpot &&
      other.spotId == spotId &&
      other.authorId == authorId &&
      other.draft == draft &&
      other.queuedAt == queuedAt &&
      other.status == status;

  @override
  int get hashCode => Object.hash(spotId, authorId, draft, queuedAt, status);
}
