import 'dart:async';

import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/auth/domain/repositories/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository([this._user]);

  static const user = AppUser(id: 'uid', email: 'test@spotshare.app');

  AppUser? _user;
  Failure? failure;
  String? resetEmail;
  bool admin = false;
  bool registered = true;
  final _controller = StreamController<AppUser?>.broadcast();

  void _throwIfFailing() {
    final failure = this.failure;
    if (failure != null) throw failure;
  }

  void emit(AppUser? user) {
    _user = user;
    _controller.add(user);
  }

  Future<void> dispose() => _controller.close();

  @override
  AppUser? get currentUser => _user;

  @override
  Stream<AppUser?> watchUser() => _controller.stream;

  @override
  Future<bool> isAdmin() async => _user != null && admin;

  @override
  Future<bool> isEmailRegistered(String email) async {
    _throwIfFailing();
    return registered;
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    _throwIfFailing();
    emit(user);
  }

  @override
  Future<void> signInWithGoogle() async {
    _throwIfFailing();
    emit(user);
  }

  @override
  Future<void> signUp({required String email, required String password}) async {
    _throwIfFailing();
    emit(user);
  }

  @override
  Future<void> signOut() async => emit(null);

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    _throwIfFailing();
    resetEmail = email;
  }
}
