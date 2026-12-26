// Rayons proposés pour une zone, avec le poids mesuré à Paris (le plus lourd), arrondi au-dessus.
// 10 km au plus : OpenFreeMap (serveur gratuit) demande de ne pas dépasser 50 Mo par téléchargement.
enum MapZoneRadius {
  km2(2000, 10),
  km3(3000, 15),
  km5(5000, 25),
  km8(8000, 40),
  km10(10000, 45);

  const MapZoneRadius(this.meters, this.bigCityMegabytes);

  static const initial = km5;

  final double meters;
  final int bigCityMegabytes;
}
