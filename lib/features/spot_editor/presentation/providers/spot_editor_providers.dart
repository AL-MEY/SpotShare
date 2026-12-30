import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:spotshare/core/providers/firebase_functions_provider.dart';
import 'package:spotshare/core/providers/firebase_storage_provider.dart';
import 'package:spotshare/core/providers/image_picker_provider.dart';
import 'package:spotshare/core/providers/submit_controller.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot_editor/data/datasources/geocoding_remote_data_source.dart';
import 'package:spotshare/features/spot_editor/data/datasources/spot_editor_remote_data_source.dart';
import 'package:spotshare/features/spot_editor/data/repositories/firebase_geocoding_repository.dart';
import 'package:spotshare/features/spot_editor/data/repositories/firebase_spot_editor_repository.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft_rules.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_save_result.dart';
import 'package:spotshare/features/spot_editor/domain/repositories/geocoding_repository.dart';
import 'package:spotshare/features/spot_editor/domain/repositories/spot_editor_repository.dart';
import 'package:spotshare/features/spot_editor/domain/usecases/create_spot.dart';
import 'package:spotshare/features/spot_editor/domain/usecases/delete_spot.dart';
import 'package:spotshare/features/spot_editor/domain/usecases/reverse_geocode.dart';
import 'package:spotshare/features/spot_editor/domain/usecases/search_address.dart';
import 'package:spotshare/features/spot_editor/domain/usecases/update_spot.dart';

final spotEditorRepositoryProvider = Provider<SpotEditorRepository>(
  (ref) => FirebaseSpotEditorRepository(
    SpotEditorRemoteDataSource(
      FirebaseFirestore.instance,
      ref.watch(firebaseStorageProvider),
    ),
  ),
);

final geocodingRepositoryProvider = Provider<GeocodingRepository>(
  (ref) => FirebaseGeocodingRepository(
    GeocodingRemoteDataSource(ref.watch(firebaseFunctionsProvider)),
  ),
);

final createSpotProvider = Provider(
  (ref) => CreateSpot(ref.watch(spotEditorRepositoryProvider)),
);

final updateSpotProvider = Provider(
  (ref) => UpdateSpot(ref.watch(spotEditorRepositoryProvider)),
);

final deleteSpotProvider = Provider(
  (ref) => DeleteSpot(ref.watch(spotEditorRepositoryProvider)),
);

final searchAddressProvider = Provider(
  (ref) => SearchAddress(ref.watch(geocodingRepositoryProvider)),
);

final reverseGeocodeProvider = Provider(
  (ref) => ReverseGeocode(ref.watch(geocodingRepositoryProvider)),
);

// Spot à modifier, lu une seule fois : un compteur qui change ne doit pas réinitialiser le formulaire.
final editedSpotProvider = FutureProvider.autoDispose.family<Spot, String>(
  (ref, spotId) => ref.watch(spotRepositoryProvider).watchSpot(spotId).first,
  retry: (_, _) => null,
);

// Brouillon du formulaire ; l'argument est l'id du spot modifié, null pour une création.
final spotDraftProvider = NotifierProvider.autoDispose
    .family<SpotDraftNotifier, SpotDraft, String?>(SpotDraftNotifier.new);

// Ce qui ne se saisit pas au clavier ; titre, description et adresse vivent dans les champs de texte.
class SpotDraftNotifier extends Notifier<SpotDraft> {
  SpotDraftNotifier(this.spotId);

  // Plus grand côté d'une photo de spot, en pixels.
  static const maxPhotoSize = 1600.0;
  static const _photoQuality = 85;

  final String? spotId;

  @override
  SpotDraft build() {
    final id = spotId;
    if (id == null) return const SpotDraft();
    final spot = ref.watch(editedSpotProvider(id)).value;
    return spot == null ? const SpotDraft() : SpotDraft.fromSpot(spot);
  }

  void setCategory(SpotCategory category) =>
      state = state.copyWith(category: category);

  // Ouvre l'appareil photo ou la galerie. Les photos sont réduites à la source : envoi plus léger, sous la limite de Storage.
  Future<void> pickPhotos(ImageSource source) async {
    final room = Spot.maxMedia - state.media.length;
    if (room <= 0) return;
    final picker = ref.read(imagePickerProvider);
    // La galerie multiple exige une limite d'au moins 2 : pour une seule place, on choisit une seule image.
    final files = source == ImageSource.camera || room == 1
        ? [
            ?await picker.pickImage(
              source: source,
              maxWidth: maxPhotoSize,
              maxHeight: maxPhotoSize,
              imageQuality: _photoQuality,
            ),
          ]
        : await picker.pickMultiImage(
            maxWidth: maxPhotoSize,
            maxHeight: maxPhotoSize,
            imageQuality: _photoQuality,
            limit: room,
          );
    if (ref.mounted) addPhotos([for (final file in files) file.path]);
  }

  // Les photos au-delà de la limite sont ignorées.
  void addPhotos(Iterable<String> paths) {
    final room = Spot.maxMedia - state.media.length;
    if (room <= 0) return;
    final added = [for (final path in paths.take(room)) LocalPhoto(path)];
    state = state.copyWith(media: [...state.media, ...added]);
  }

  void removeMedia(DraftMedia media) => state = state.copyWith(
    media: [
      for (final m in state.media)
        if (m != media) m,
    ],
  );

  void movePhoto(int from, int to) {
    final media = [...state.media];
    if (from == to || from < 0 || to < 0) return;
    if (from >= media.length || to >= media.length) return;
    media.insert(to, media.removeAt(from));
    state = state.copyWith(media: media);
  }

  // Après annotation : la photo dessinée prend la place de l'originale.
  void replaceMedia(DraftMedia old, String newPath) => state = state.copyWith(
    media: [for (final m in state.media) m == old ? LocalPhoto(newPath) : m],
  );

  void setLocation(GeoPosition location) =>
      state = state.copyWith(location: location);

  // Faux si le tag est invalide, déjà présent, ou si la limite est atteinte.
  bool addTag(String raw) {
    final tags = SpotDraftRules.cleanTags([...state.tags, raw]);
    if (tags.length == state.tags.length || tags.length > Spot.maxTags) {
      return false;
    }
    state = state.copyWith(tags: tags);
    return true;
  }

  void removeTag(String tag) => state = state.copyWith(
    tags: [
      for (final t in state.tags)
        if (t != tag) t,
    ],
  );
}

// Les erreurs des sections sans champ de texte (photos, catégorie, lieu) n'apparaissent qu'après un premier essai d'envoi.
final draftIssuesVisibleProvider = NotifierProvider.autoDispose
    .family<DraftIssuesVisible, bool, String?>(DraftIssuesVisible.new);

class DraftIssuesVisible extends Notifier<bool> {
  DraftIssuesVisible(this.spotId);

  final String? spotId;

  @override
  bool build() => false;

  void show() => state = true;

  void hide() => state = false;
}

final spotEditorControllerProvider =
    AsyncNotifierProvider.autoDispose<SpotEditorController, SpotSaveResult?>(
      SpotEditorController.new,
    );

// Comme SubmitController, mais garde le résultat : id du spot, enregistré en ligne ou mis en file.
class SpotEditorController extends AsyncNotifier<SpotSaveResult?> {
  @override
  FutureOr<SpotSaveResult?> build() => null;

  Future<void> save(Future<SpotSaveResult> Function() action) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard<SpotSaveResult?>(action);
    if (ref.mounted) state = result;
  }
}

// État de la suppression d'un spot depuis sa fiche.
final deleteSpotControllerProvider =
    AsyncNotifierProvider.autoDispose<SubmitController, void>(
      SubmitController.new,
    );
