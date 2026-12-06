// Chiffres affichés sous le nom d'un profil, calculés à partir de ses spots.
class ProfileStats {
  const ProfileStats({
    this.spotCount = 0,
    this.favoritesReceived = 0,
    this.reviewsReceived = 0,
  });

  final int spotCount;
  final int favoritesReceived;
  final int reviewsReceived;

  @override
  bool operator ==(Object other) =>
      other is ProfileStats &&
      other.spotCount == spotCount &&
      other.favoritesReceived == favoritesReceived &&
      other.reviewsReceived == reviewsReceived;

  @override
  int get hashCode =>
      Object.hash(spotCount, favoritesReceived, reviewsReceived);
}
