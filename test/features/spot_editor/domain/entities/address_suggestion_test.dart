import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot_editor/domain/entities/address_suggestion.dart';

import '../../../../helpers/spot_draft_fixtures.dart';

AddressSuggestion _suggestion(String label, [double confidence = 0]) =>
    AddressSuggestion(label: label, position: paris, confidence: confidence);

void main() {
  group('clearChoice', () {
    test('aucune suggestion : rien à choisir', () {
      expect(AddressSuggestion.clearChoice(const []), isNull);
    });

    test('une seule suggestion est retenue, même sans note de confiance', () {
      final only = _suggestion('Place du Tertre, Paris');

      expect(AddressSuggestion.clearChoice([only]), only);
    });

    test('plusieurs suggestions sans note : il faut demander', () {
      final suggestions = [
        _suggestion('Rue de la Paix, Paris'),
        _suggestion('Rue de la Paix, Lyon'),
      ];

      expect(AddressSuggestion.clearChoice(suggestions), isNull);
    });

    test('la première est retenue si elle seule est jugée exacte', () {
      final exact = _suggestion('1 Rue de Rivoli, Paris', 1);

      final choice = AddressSuggestion.clearChoice([
        exact,
        _suggestion('Rue de Rivoli, Paris', 0.6),
      ]);

      expect(choice, exact);
    });

    test('deux suggestions jugées exactes : il faut demander', () {
      final suggestions = [
        _suggestion('Rue de la Paix, Paris', 0.95),
        _suggestion('Rue de la Paix, Lyon', 0.95),
      ];

      expect(AddressSuggestion.clearChoice(suggestions), isNull);
    });

    test('une première suggestion peu sûre ne suffit pas', () {
      final suggestions = [
        _suggestion('Rue de la Paix, Paris', 0.5),
        _suggestion('Rue de la Paix, Lyon', 0.2),
      ];

      expect(AddressSuggestion.clearChoice(suggestions), isNull);
    });
  });
}
