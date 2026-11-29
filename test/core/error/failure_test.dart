import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';

void main() {
  test('asFailure renvoie une Failure telle quelle', () {
    expect(asFailure(const NetworkFailure()), isA<NetworkFailure>());
  });

  test('asFailure convertit une autre erreur en UnknownFailure', () {
    expect(asFailure(StateError('boom')), isA<UnknownFailure>());
  });
}
