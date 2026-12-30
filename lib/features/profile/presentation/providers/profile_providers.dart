import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:spotshare/core/providers/firebase_storage_provider.dart';
import 'package:spotshare/core/providers/image_picker_provider.dart';
import 'package:spotshare/core/providers/submit_controller.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:spotshare/features/profile/data/repositories/firebase_profile_repository.dart';
import 'package:spotshare/features/profile/domain/entities/profile_stats.dart';
import 'package:spotshare/features/profile/domain/entities/profile_tab.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/profile/domain/repositories/profile_repository.dart';
import 'package:spotshare/features/profile/domain/usecases/check_username.dart';
import 'package:spotshare/features/profile/domain/usecases/compute_profile_stats.dart';
import 'package:spotshare/features/profile/domain/usecases/create_profile.dart';
import 'package:spotshare/features/profile/domain/usecases/save_profile.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => FirebaseProfileRepository(
    ProfileRemoteDataSource(
      FirebaseFirestore.instance,
      ref.watch(firebaseStorageProvider),
    ),
  ),
);

// Pas de relance auto de Riverpod : l'erreur s'affiche tout de suite.
final currentProfileProvider = StreamProvider<UserProfile?>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(null);
  return ref.watch(profileRepositoryProvider).watchProfile(userId);
}, retry: (_, _) => null);

final saveProfileProvider = Provider(
  (ref) => SaveProfile(ref.watch(profileRepositoryProvider)),
);

final createProfileProvider = Provider(
  (ref) => CreateProfile(ref.watch(profileRepositoryProvider)),
);

final checkUsernameProvider = Provider(
  (ref) => CheckUsername(ref.watch(profileRepositoryProvider)),
);

// Disponibilité du nom en cours de saisie : attend une courte pause dans la frappe avant d'interroger Firestore.
final usernameAvailabilityProvider = FutureProvider.autoDispose
    .family<UsernameStatus, String>((ref, username) async {
      final pause = Completer<void>();
      final timer = Timer(const Duration(milliseconds: 400), pause.complete);
      // Nom remplacé par une nouvelle frappe : la requête n'est jamais envoyée.
      ref.onDispose(timer.cancel);
      await pause.future;
      return ref.read(checkUsernameProvider)(username);
    }, retry: (_, _) => null);

final profileSetupControllerProvider =
    AsyncNotifierProvider.autoDispose<SubmitController, void>(
      SubmitController.new,
    );

final profileEditControllerProvider =
    AsyncNotifierProvider.autoDispose<SubmitController, void>(
      SubmitController.new,
    );

// --- Page de profil -----------------------------------------------------------
// Les spots et les favoris viennent de la feature spot, par ses repositories
// (spotRepositoryProvider, favoriteRepositoryProvider) : jamais par ses widgets.
// Pas de relance auto de Riverpod (retry: null) : pendant ses essais la grille
// resterait en chargement. L'erreur s'affiche tout de suite, avec « Réessayer ».

// Le profil de n'importe quel utilisateur (le mien ou celui d'un auteur).
final userProfileProvider = StreamProvider.autoDispose
    .family<UserProfile?, String>(
      (ref, userId) =>
          ref.watch(profileRepositoryProvider).watchProfile(userId),
    );

// Spots publiés par [userId], du plus récent au plus ancien.
final authorSpotsProvider = StreamProvider.autoDispose
    .family<List<Spot>, String>(
      (ref, userId) =>
          ref.watch(spotRepositoryProvider).watchSpotsByAuthor(userId),
      retry: (_, _) => null,
    );

// Ids de mes favoris, du plus récent au plus ancien.
final favoriteSpotIdsProvider = StreamProvider.autoDispose<List<String>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref.watch(favoriteRepositoryProvider).watchFavoriteSpotIds(userId);
}, retry: (_, _) => null);

// Un spot de mes favoris : chaque case de la grille suit le sien.
final favoriteSpotProvider = StreamProvider.autoDispose.family<Spot, String>(
  (ref, spotId) => ref.watch(spotRepositoryProvider).watchSpot(spotId),
  retry: (_, _) => null,
);

final computeProfileStatsProvider = Provider(
  (ref) => const ComputeProfileStats(),
);

// null tant qu'aucun spot n'est connu. Calculé sur les mêmes spots que la grille,
// y compris ceux du cache quand le serveur répond par une erreur.
final profileStatsProvider = Provider.autoDispose.family<ProfileStats?, String>(
  (ref, userId) {
    final spots = ref.watch(authorSpotsProvider(userId)).value;
    return spots == null ? null : ref.watch(computeProfileStatsProvider)(spots);
  },
);

final profileTabProvider =
    NotifierProvider.autoDispose<ProfileTabController, ProfileTab>(
      ProfileTabController.new,
    );

class ProfileTabController extends Notifier<ProfileTab> {
  @override
  ProfileTab build() => ProfileTab.spots;

  void select(ProfileTab tab) => state = tab;
}

final pickedAvatarProvider =
    NotifierProvider.autoDispose<PickedAvatar, String?>(PickedAvatar.new);

class PickedAvatar extends Notifier<String?> {
  static const _maxSize = 512.0;

  @override
  String? build() => null;

  Future<void> pick(ImageSource source) async {
    final file = await ref
        .read(imagePickerProvider)
        .pickImage(
          source: source,
          maxWidth: _maxSize,
          maxHeight: _maxSize,
          imageQuality: 85,
        );
    if (file != null && ref.mounted) state = file.path;
  }
}

final tastesControllerProvider =
    AsyncNotifierProvider.autoDispose<SubmitController, void>(
      SubmitController.new,
    );

final selectedTastesProvider =
    NotifierProvider.autoDispose<SelectedTastes, List<SpotCategory>>(
      SelectedTastes.new,
    );

class SelectedTastes extends Notifier<List<SpotCategory>> {
  @override
  List<SpotCategory> build() => const [];

  void toggle(SpotCategory category) => state = state.contains(category)
      ? [...state.where((c) => c != category)]
      : [...state, category];
}
