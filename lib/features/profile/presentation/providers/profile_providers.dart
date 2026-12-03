import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:spotshare/core/providers/image_picker_provider.dart';
import 'package:spotshare/core/providers/submit_controller.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:spotshare/features/profile/data/repositories/firebase_profile_repository.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/profile/domain/repositories/profile_repository.dart';
import 'package:spotshare/features/profile/domain/usecases/check_username.dart';
import 'package:spotshare/features/profile/domain/usecases/create_profile.dart';
import 'package:spotshare/features/profile/domain/usecases/save_profile.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => FirebaseProfileRepository(
    ProfileRemoteDataSource(
      FirebaseFirestore.instance,
      FirebaseStorage.instance,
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
