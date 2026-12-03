import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/firebase_failure.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/auth/domain/repositories/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, this._google, this._functions);

  final FirebaseAuth _auth;
  final GoogleSignIn _google;
  final FirebaseFunctions _functions;
  late final Future<void> _googleReady = _google.initialize();

  @override
  AppUser? get currentUser => _toAppUser(_auth.currentUser);

  @override
  Stream<AppUser?> watchUser() => _auth.authStateChanges().map(_toAppUser);

  @override
  Future<bool> isAdmin() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    try {
      final token = await user.getIdTokenResult();
      return token.claims?['admin'] == true;
    } catch (e) {
      throw _authFailure(e);
    }
  }

  @override
  Future<bool> isEmailRegistered(String email) async {
    try {
      final result = await _functions
          .httpsCallable('isEmailRegistered')
          .call<dynamic>({'email': email});
      return (result.data as Map<Object?, Object?>)['registered'] == true;
    } catch (e) {
      throw _authFailure(e);
    }
  }

  @override
  Future<void> signIn({required String email, required String password}) =>
      _guard(
        () =>
            _auth.signInWithEmailAndPassword(email: email, password: password),
      );

  @override
  Future<void> signInWithGoogle() => _guard(() async {
    try {
      await _googleReady;
      final account = await _google.authenticate();
      await _auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: account.authentication.idToken),
      );
    } on GoogleSignInException catch (e) {
      if (e.code != GoogleSignInExceptionCode.canceled) rethrow;
    }
  });

  @override
  Future<void> signUp({required String email, required String password}) =>
      _guard(
        () => _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        ),
      );

  @override
  Future<void> signOut() => _guard(() async {
    await _auth.signOut();
    await _googleReady;
    await _google.signOut();
  });

  @override
  Future<void> sendPasswordResetEmail(String email) => _guard(() async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      if (e.code != 'user-not-found') rethrow;
    }
  });
}

AppUser? _toAppUser(User? user) =>
    user == null ? null : AppUser(id: user.uid, email: user.email ?? '');

Future<void> _guard(Future<void> Function() action) async {
  try {
    await action();
  } catch (e) {
    throw _authFailure(e);
  }
}

Failure _authFailure(Object error) => switch (error) {
  FirebaseAuthException(
    code: 'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' ||
        'invalid-email',
  ) =>
    const InvalidCredentialsFailure(),
  FirebaseAuthException(code: 'email-already-in-use') =>
    const EmailAlreadyUsedFailure(),
  FirebaseAuthException(code: 'weak-password') => const WeakPasswordFailure(),
  _ => failureFrom(error),
};
