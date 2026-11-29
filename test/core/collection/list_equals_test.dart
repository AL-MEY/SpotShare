import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/collection/list_equals.dart';

void main() {
  test('vrai pour les mêmes éléments dans le même ordre', () {
    expect(listEquals([1, 2], [1, 2]), isTrue);
  });

  test('faux si l’ordre ou la longueur diffère', () {
    expect(listEquals([1, 2], [2, 1]), isFalse);
    expect(listEquals([1], [1, 2]), isFalse);
  });
}
