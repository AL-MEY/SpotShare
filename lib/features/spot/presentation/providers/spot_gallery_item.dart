import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_media.dart';
import 'package:spotshare/features/spot/domain/entities/spot_review.dart';

class SpotGalleryItem {
  const SpotGalleryItem({
    required this.media,
    required this.authorId,
    this.review,
  });

  final SpotMedia media;
  final String authorId;
  final SpotReview? review;

  bool get isFromReview => review != null;

  @override
  bool operator ==(Object other) =>
      other is SpotGalleryItem &&
      other.media == media &&
      other.authorId == authorId &&
      other.review == review;

  @override
  int get hashCode => Object.hash(media, authorId, review);
}

List<SpotGalleryItem> spotGalleryOf(Spot spot, List<SpotReview> reviews) => [
  for (final media in spot.media)
    SpotGalleryItem(media: media, authorId: spot.authorId),
  for (final review in reviews)
    for (final url in review.photos)
      SpotGalleryItem(
        media: SpotPhoto(url: url),
        authorId: review.authorId,
        review: review,
      ),
];

int galleryIndexOf(
  List<SpotGalleryItem> gallery, {
  required String authorId,
  required String url,
}) {
  final index = gallery.indexWhere(
    (item) =>
        item.isFromReview && item.authorId == authorId && item.media.url == url,
  );
  return index < 0 ? 0 : index;
}
