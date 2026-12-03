import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/auth/domain/repositories/auth_repository.dart';
import 'package:spotshare/features/auth/domain/usecases/sign_up_with_email.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repository;
  late SignUpWithEmail signUp;
  const email = 'a@spotshare.app';

  setUp(() {
    repository = _MockAuthRepository();
    signUp = SignUpWithEmail(repository);
    when(
      () => repository.signUp(
        email: email,
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async {});
  });

  test('crée le compte avec un mot de passe valide', () async {
    await signUp(email: email, password: 'Spots2026');

    verify(() => repository.signUp(email: email, password: 'Spots2026'));
  });

  test('un mot de passe trop faible ne tente pas la création', () {
    expect(
      () => signUp(email: email, password: 'court'),
      throwsA(isA<WeakPasswordFailure>()),
    );
    verifyNever(
      () => repository.signUp(
        email: email,
        password: any(named: 'password'),
      ),
    );
  });
}
