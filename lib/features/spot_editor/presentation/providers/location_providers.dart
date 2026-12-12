import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/providers/submit_controller.dart';
import 'package:spotshare/features/map/presentation/providers/map_providers.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot_editor/domain/entities/address_suggestion.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';

// Texte tapé dans le champ d'adresse, tant qu'on cherche ; vidé quand une adresse est choisie.
final addressQueryProvider = NotifierProvider.autoDispose
    .family<AddressQuery, String, String?>(AddressQuery.new);

class AddressQuery extends Notifier<String> {
  AddressQuery(this.spotId);

  final String? spotId;

  @override
  String build() => '';

  void set(String text) => state = text.trim();

  void clear() => state = '';
}

// Une recherche = un texte dans une langue. Un record a une égalité par valeur : il sert de clé au provider.
typedef AddressSearch = ({String text, String languageCode});

// Attente avant d'interroger le serveur : on ne cherche pas à chaque lettre tapée.
const addressSearchDelay = Duration(milliseconds: 400);

final addressSuggestionsProvider = FutureProvider.autoDispose
    .family<List<AddressSuggestion>, AddressSearch>((ref, search) async {
      // Si l'utilisateur tape encore, l'écran n'écoute plus cette recherche : elle est détruite pendant l'attente.
      var isAbandoned = false;
      ref.onDispose(() => isAbandoned = true);
      await Future<void>.delayed(addressSearchDelay);
      if (isAbandoned) return const [];
      return ref.read(searchAddressProvider)(
        search.text,
        languageCode: search.languageCode,
      );
    }, retry: (_, _) => null);

final previewUserPositionProvider = FutureProvider.autoDispose<GeoPosition>(
  (ref) => ref.watch(getCurrentPositionProvider)(),
  retry: (_, _) => null,
);

// État du bouton « Utiliser ma position ».
final locateControllerProvider =
    AsyncNotifierProvider.autoDispose<SubmitController, void>(
      SubmitController.new,
    );
