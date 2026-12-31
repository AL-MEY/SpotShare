import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/profile/presentation/providers/profile_providers.dart';

// Vrai quand le premier écran a ce qu'il lui faut : le profil, puis les spots proches.
// Une erreur compte comme une réponse : c'est l'écran suivant qui l'affiche.
final startupReadyProvider = Provider.autoDispose<bool>((ref) {
  if (ref.watch(currentUserIdProvider) == null) return true;
  final profile = ref.watch(currentProfileProvider);
  if (profile.isLoading) return false;
  if (profile.value == null) return true;
  final spots = ref.watch(nearbySpotsProvider);
  return spots.hasValue || spots.hasError;
});
