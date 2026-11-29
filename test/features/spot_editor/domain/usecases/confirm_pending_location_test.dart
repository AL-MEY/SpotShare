import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot_editor/domain/entities/address_suggestion.dart';
import 'package:spotshare/features/spot_editor/domain/entities/pending_spot.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft.dart';
import 'package:spotshare/features/spot_editor/domain/usecases/confirm_pending_location.dart';

import '../../../../helpers/fake_pending_spot_repository.dart';
import '../../../../helpers/spot_draft_fixtures.dart';

const _montmartre = GeoPosition(latitude: 48.8867, longitude: 2.3431);

void main() {
  test(
    'place le spot à l\'adresse choisie et le remet en attente d\'envoi',
    () async {
      final unplaced = buildPending(
        draft: SpotDraft(
          title: 'Belvédère',
          category: buildDraft().category,
          address: 'place du tertre',
          media: buildDraft().media,
        ),
        status: PendingSpotStatus.needsLocation,
      );
      final queue = FakePendingSpotRepository([unplaced]);

      final located = await ConfirmPendingLocation(queue)(
        unplaced,
        const AddressSuggestion(
          label: 'Place du Tertre, 75018 Paris',
          position: _montmartre,
        ),
      );

      expect(located.status, PendingSpotStatus.waiting);
      expect(located.draft.location, _montmartre);
      expect(located.draft.address, 'Place du Tertre, 75018 Paris');
      expect(located.draft.title, 'Belvédère');
      expect(queue.spots, [located]);
    },
  );
}
