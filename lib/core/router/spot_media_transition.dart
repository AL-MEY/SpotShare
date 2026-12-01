// Même tag côté liste et fiche : l'image du spot voyage d'un écran à l'autre.
String spotMediaHeroTag(String spotId, int index) =>
    'spot-media-$spotId-$index';

// Largeur des vignettes de liste : la fiche réutilise ce décodage en cache comme aperçu.
const spotListThumbnailSize = 96.0;
