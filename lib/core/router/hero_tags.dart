// Même tag côté liste et fiche : l'image du spot voyage d'un écran à l'autre.
String spotMediaHeroTag(String spotId, int index) =>
    index == 0 ? 'spot-image-$spotId' : 'spot-media-$spotId-$index';

// Côté logique de la vignette des listes : la fiche réutilise ce décodage comme aperçu instantané.
const spotListThumbnailSize = 60.0;
