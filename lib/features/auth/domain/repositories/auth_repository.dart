import 'package:spotshare/features/auth/domain/entities/app_user.dart';

abstract interface class AuthRepository {
  AppUser? get currentUser;

  Stream<AppUser?> watchUser();

  // Rôle posé côté serveur dans le jeton de connexion ; faux pour un visiteur.
  Future<bool> isAdmin();

  // Ouvre l'énumération des comptes, compromis accepté (voir isEmailRegistered côté functions).
  Future<bool> isEmailRegistered(String email);

  Future<void> signIn({required String email, required String password});

  Future<void> signInWithGoogle();

  Future<void> signUp({required String email, required String password});

  Future<void> signOut();

  Future<void> sendPasswordResetEmail(String email);
}
