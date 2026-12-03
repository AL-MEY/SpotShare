import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/auth/domain/repositories/auth_repository.dart';
import 'package:spotshare/features/auth/domain/usecases/continue_with_email.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repository;
  late ContinueWithEmail continueWithEmail;
  const email = 'a@spotshare.app';

  Future<void> run(String password) =>
      continueWithEmail(email: email, password: password);

  void signInFails() => when(
    () => repository.signIn(
      email: email,
      password: any(named: 'password'),
    ),
  ).thenThrow(const InvalidCredentialsFailure());

  setUp(() {
    repository = _MockAuthRepository();
    continueWithEmail = ContinueWithEmail(repository);
    when(
      () => repository.signIn(
        email: email,
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => repository.signUp(
        email: email,
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async {});
  });

  test('un compte existant se connecte sans création', () async {
    await run('ancien');

    verifyNever(
      () => repository.signUp(
        email: email,
        password: any(named: 'password'),
      ),
    );
  });

  test('un e-mail inconnu crée le compte', () async {
    signInFails();

    await run('Spots2026');

    verify(() => repository.signUp(email: email, password: 'Spots2026'));
  });

  test('un e-mail déjà utilisé signifie un mauvais mot de passe', () async {
    signInFails();
    when(
      () => repository.signUp(
        email: email,
        password: any(named: 'password'),
      ),
    ).thenThrow(const EmailAlreadyUsedFailure());

    expect(run('Spots2026'), throwsA(isA<InvalidCredentialsFailure>()));
  });

  test('un mot de passe trop faible ne tente pas la création', () async {
    signInFails();

    await expectLater(run('court'), throwsA(isA<WeakPasswordFailure>()));
    verifyNever(
      () => repository.signUp(
        email: email,
        password: any(named: 'password'),
      ),
    );
  });

  test('une autre erreur de connexion remonte telle quelle', () async {
    when(
      () => repository.signIn(
        email: email,
        password: any(named: 'password'),
      ),
    ).thenThrow(const NetworkFailure());

    expect(run('Spots2026'), throwsA(isA<NetworkFailure>()));
  });
}
