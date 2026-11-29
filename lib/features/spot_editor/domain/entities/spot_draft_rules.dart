import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft_issue.dart';

// Règles de validation d'un brouillon : la seule source de vérité côté app (les règles Firestore les répètent côté serveur).
// Chaque règle renvoie null quand la valeur est valide. Les longueurs sont comptées comme size() dans les règles Firestore.
abstract final class SpotDraftRules {
  static final _leadingHashes = RegExp(r'^#+\s*');

  static SpotDraftIssue? title(String value) => switch (value.trim().length) {
    < Spot.titleMinLength => SpotDraftIssue.titleTooShort,
    > Spot.titleMaxLength => SpotDraftIssue.titleTooLong,
    _ => null,
  };

  static SpotDraftIssue? description(String value) {
    if (value.trim().length > Spot.descriptionMaxLength) {
      return SpotDraftIssue.descriptionTooLong;
    }
    return null;
  }

  // [allowEmpty] : hors ligne, l'adresse est complétée à la publication à partir de la position.
  static SpotDraftIssue? address(String value, {bool allowEmpty = false}) {
    final length = value.trim().length;
    if (length == 0) return allowEmpty ? null : SpotDraftIssue.addressMissing;
    if (length > Spot.addressMaxLength) return SpotDraftIssue.addressTooLong;
    return null;
  }

  static SpotDraftIssue? category(SpotCategory? value) =>
      value == null ? SpotDraftIssue.categoryMissing : null;

  static SpotDraftIssue? location(GeoPosition? value) =>
      value == null ? SpotDraftIssue.locationMissing : null;

  static SpotDraftIssue? media(List<DraftMedia> value) {
    if (value.isEmpty) return SpotDraftIssue.mediaMissing;
    if (value.length > Spot.maxMedia) return SpotDraftIssue.tooManyMedia;
    return null;
  }

  static SpotDraftIssue? tags(List<String> value) =>
      value.length > Spot.maxTags ? SpotDraftIssue.tooManyTags : null;

  // Tous les problèmes d'un brouillon ; vide = publiable.
  static Set<SpotDraftIssue> all(
    SpotDraft draft, {
    bool allowMissingAddress = false,
    bool allowMissingLocation = false,
  }) => {
    ?title(draft.title),
    ?description(draft.description),
    ?category(draft.category),
    ?address(draft.address, allowEmpty: allowMissingAddress),
    if (!allowMissingLocation) ?location(draft.location),
    ?media(draft.media),
    ?tags(draft.tags),
  };

  // Hors ligne, on ne peut ni chercher une adresse ni trouver celle d'une position : il suffit de savoir
  // où est le spot d'une des deux façons. L'autre sera complétée au retour du réseau.
  static Set<SpotDraftIssue> allOffline(SpotDraft draft) => all(
    draft,
    allowMissingAddress: draft.location != null,
    allowMissingLocation: draft.address.trim().isNotEmpty,
  );

  // « #Café » devient « café » ; null si le tag est vide, trop long ou contient une virgule (refusée par firestore.rules).
  static String? normalizeTag(String raw) {
    final tag = raw.trim().toLowerCase().replaceFirst(_leadingHashes, '');
    if (tag.isEmpty || tag.length > Spot.tagMaxLength) return null;
    if (tag.contains(',')) return null;
    return tag;
  }

  // Tags normalisés, sans doublon, dans l'ordre de saisie ; une virgule sépare deux tags.
  static List<String> cleanTags(Iterable<String> tags) {
    final unique = {
      for (final raw in tags)
        for (final part in raw.split(',')) ?normalizeTag(part),
    };
    return unique.toList();
  }

  // Brouillon tel qu'il sera enregistré : textes sans espaces autour, tags nettoyés.
  static SpotDraft clean(SpotDraft draft) => draft.copyWith(
    title: draft.title.trim(),
    description: draft.description.trim(),
    address: draft.address.trim(),
    tags: cleanTags(draft.tags),
  );

  // Brouillon nettoyé et vérifié. L'écran valide avant d'enregistrer : un brouillon invalide ici est une erreur de programmation.
  static SpotDraft validated(SpotDraft draft) => _checked(draft, all);

  // Même vérification, avec les règles d'un spot gardé hors ligne.
  static SpotDraft validatedOffline(SpotDraft draft) =>
      _checked(draft, allOffline);

  static SpotDraft _checked(
    SpotDraft draft,
    Set<SpotDraftIssue> Function(SpotDraft) issuesOf,
  ) {
    final cleaned = clean(draft);
    final issues = issuesOf(cleaned);
    if (issues.isNotEmpty) {
      throw ArgumentError.value(issues, 'draft', 'brouillon invalide');
    }
    return cleaned;
  }
}
