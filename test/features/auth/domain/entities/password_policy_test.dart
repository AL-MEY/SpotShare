import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/auth/domain/entities/password_policy.dart';

void main() {
  test(
    'exige 8 caractères et un chiffre, le caractère spécial est un bonus',
    () {
      expect(PasswordPolicy.isValid('Spots202'), isTrue);
      expect(PasswordPolicy.isValid('Spots20'), isFalse);
      expect(PasswordPolicy.isValid('SpotsSpots'), isFalse);
      expect(PasswordPolicy.score(''), 0);
      expect(PasswordPolicy.score('Spots2026'), 2);
      expect(PasswordPolicy.score('Spots2026!'), 3);
    },
  );
}
