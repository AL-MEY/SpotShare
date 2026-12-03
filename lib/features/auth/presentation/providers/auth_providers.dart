import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:spotshare/core/providers/firebase_functions_provider.dart';
import 'package:spotshare/core/providers/submit_controller.dart';
import 'package:spotshare/features/auth/data/repositories/firebase_auth_repository.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/auth/domain/repositories/auth_repository.dart';
import 'package:spotshare/features/auth/domain/usecases/is_email_registered.dart';
import 'package:spotshare/features/auth/domain/usecases/send_password_reset_email.dart';
import 'package:spotshare/features/auth/domain/usecases/sign_in_with_email.dart';
import 'package:spotshare/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:spotshare/features/auth/domain/usecases/sign_out.dart';
import 'package:spotshare/features/auth/domain/usecases/sign_up_with_email.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(
    FirebaseAuth.instance,
    GoogleSignIn.instance,
    ref.watch(firebaseFunctionsProvider),
  ),
);

final authStateProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(authRepositoryProvider).watchUser(),
);

final currentUserIdProvider = Provider<String?>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(authRepositoryProvider).currentUser?.id;
});

// Relu à chaque changement d'utilisateur ; sert à montrer un bouton, les règles Firestore restent la vraie protection.
final isAdminProvider = FutureProvider<bool>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(authRepositoryProvider).isAdmin();
});

final isEmailRegisteredProvider = Provider(
  (ref) => IsEmailRegistered(ref.watch(authRepositoryProvider)),
);

final signInWithEmailProvider = Provider(
  (ref) => SignInWithEmail(ref.watch(authRepositoryProvider)),
);

final signUpWithEmailProvider = Provider(
  (ref) => SignUpWithEmail(ref.watch(authRepositoryProvider)),
);

final signOutProvider = Provider(
  (ref) => SignOut(ref.watch(authRepositoryProvider)),
);

final sendPasswordResetEmailProvider = Provider(
  (ref) => SendPasswordResetEmail(ref.watch(authRepositoryProvider)),
);

final signInWithGoogleProvider = Provider(
  (ref) => SignInWithGoogle(ref.watch(authRepositoryProvider)),
);

final emailControllerProvider =
    AsyncNotifierProvider.autoDispose<SubmitController, void>(
      SubmitController.new,
    );

final passwordControllerProvider =
    AsyncNotifierProvider.autoDispose<SubmitController, void>(
      SubmitController.new,
    );

final passwordResetControllerProvider =
    AsyncNotifierProvider.autoDispose<SubmitController, void>(
      SubmitController.new,
    );
