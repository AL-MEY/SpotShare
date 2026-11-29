import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';

void main() {
  late ProviderContainer container;
  late List<AsyncValue<String?>> states;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
    states = [];
    container.listen(
      spotEditorControllerProvider,
      (_, next) => states.add(next),
    );
  });

  SpotEditorController controller() =>
      container.read(spotEditorControllerProvider.notifier);

  test('part de l\'état initial : aucune valeur, aucun chargement', () {
    final state = container.read(spotEditorControllerProvider);

    expect(state.value, isNull);
    expect(state.isLoading, isFalse);
  });

  test('passe de loading à data avec l\'id du spot enregistré', () async {
    final done = Completer<String>();

    final saving = controller().save(() => done.future);
    expect(states.single.isLoading, isTrue);
    done.complete('s1');
    await saving;

    expect(states.last, const AsyncData<String?>('s1'));
  });

  test('passe de loading à error quand l\'enregistrement échoue', () async {
    await controller().save(() async => throw const NetworkFailure());

    expect(states.first.isLoading, isTrue);
    expect(states.last.error, isA<NetworkFailure>());
  });
}
