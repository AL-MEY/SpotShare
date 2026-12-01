import 'package:spotshare/core/collection/list_equals.dart';

// Ce que la liste des avis affiche : seulement les ids, pour ne pas se reconstruire à chaque réponse.
class ReviewPage {
  const ReviewPage({required this.ids, required this.hasMore});

  final List<String> ids;
  final bool hasMore;

  @override
  bool operator ==(Object other) =>
      other is ReviewPage &&
      other.hasMore == hasMore &&
      listEquals(other.ids, ids);

  @override
  int get hashCode => Object.hash(Object.hashAll(ids), hasMore);
}
