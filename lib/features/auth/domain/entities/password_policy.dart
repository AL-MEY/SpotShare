// Règles d'un nouveau mot de passe ; la politique Firebase (console) doit exiger le même minimum.
abstract final class PasswordPolicy {
  static const minLength = 8;

  static final _digit = RegExp(r'\d');
  static final _special = RegExp(r'[^A-Za-z0-9]');

  static bool hasMinLength(String password) => password.length >= minLength;

  static bool hasDigit(String password) => password.contains(_digit);

  static bool hasSpecial(String password) => password.contains(_special);

  static bool isValid(String password) =>
      hasMinLength(password) && hasDigit(password);

  // De 0 à 3 : une règle remplie par point, la dernière (caractère spécial) étant facultative.
  static int score(String password) => [
    hasMinLength(password),
    hasDigit(password),
    hasSpecial(password),
  ].where((met) => met).length;
}
