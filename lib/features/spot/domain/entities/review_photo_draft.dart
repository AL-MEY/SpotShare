sealed class ReviewPhotoDraft {
  const ReviewPhotoDraft();
}

final class NewReviewPhoto extends ReviewPhotoDraft {
  const NewReviewPhoto(this.path);

  final String path;

  @override
  bool operator ==(Object other) =>
      other is NewReviewPhoto && other.path == path;

  @override
  int get hashCode => path.hashCode;
}

final class PublishedReviewPhoto extends ReviewPhotoDraft {
  const PublishedReviewPhoto(this.url);

  final String url;

  @override
  bool operator ==(Object other) =>
      other is PublishedReviewPhoto && other.url == url;

  @override
  int get hashCode => url.hashCode;
}
