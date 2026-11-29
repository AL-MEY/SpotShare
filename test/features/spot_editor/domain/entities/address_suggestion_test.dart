import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot_editor/domain/entities/address_suggestion.dart';

import '../../../../helpers/spot_draft_fixtures.dart';

AddressSuggestion _suggestion(String label, {bool isExact = false}) =>
    AddressSuggestion(label: label, position: paris, isExact: isExact);

void main() {
  group('clearChoice', () {
    test('aucune suggestion : rien à choisir', () {
      expect(AddressSuggestion.clearChoice(const []), isNull);
    });

    test('une seule suggestion, mais incertaine : il faut demander', () {
      final street = _suggestion('Rue de Rivoli, Paris');

      expect(AddressSuggestion.clearChoice([street]), isNull);
    });

    test('une adresse certaine parmi des incertaines est retenue', () {
      final exact = _suggestion('1 Rue de Rivoli, 75004 Paris', isExact: true);

      final choice = AddressSuggestion.clearChoice([
        _suggestion('Rue de Rivoli, Paris'),
        exact,
      ]);

      expect(choice, exact);
    });

    test('deux adresses certaines : il faut demander', () {
      final suggestions = [
        _suggestion('1 Rue de la Paix, Paris', isExact: true),
        _suggestion('1 Rue de la Paix, Lyon', isExact: true),
      ];

      expect(AddressSuggestion.clearChoice(suggestions), isNull);
    });

    test('plusieurs suggestions incertaines : il faut demander', () {
      final suggestions = [
        _suggestion('Rue de la Paix, Paris'),
        _suggestion('Rue de la Paix, Lyon'),
      ];

      expect(AddressSuggestion.clearChoice(suggestions), isNull);
    });
  });
}
