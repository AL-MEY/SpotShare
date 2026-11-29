import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_permissions.dart';

import '../../../../helpers/spot_fixtures.dart';

void main() {
  final spot = buildSpot();

  group('canEdit', () {
    test('vrai pour l\'auteur seulement', () {
      expect(SpotPermissions.canEdit(spot, userId: 'author'), isTrue);
      expect(SpotPermissions.canEdit(spot, userId: 'other'), isFalse);
      expect(SpotPermissions.canEdit(spot, userId: null), isFalse);
    });
  });

  group('canDelete', () {
    test('vrai pour l\'auteur', () {
      expect(
        SpotPermissions.canDelete(spot, userId: 'author', isAdmin: false),
        isTrue,
      );
    });

    test('vrai pour un admin qui n\'est pas l\'auteur', () {
      expect(
        SpotPermissions.canDelete(spot, userId: 'other', isAdmin: true),
        isTrue,
      );
    });

    test('faux pour un autre utilisateur ou un visiteur', () {
      expect(
        SpotPermissions.canDelete(spot, userId: 'other', isAdmin: false),
        isFalse,
      );
      expect(
        SpotPermissions.canDelete(spot, userId: null, isAdmin: true),
        isFalse,
      );
    });
  });
}
