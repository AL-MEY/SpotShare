import { geohashFor, locationChanged, type LatLng } from './geohash.js';

type SpotData = { location?: LatLng } | undefined;
type Fields = Record<string, unknown>;

// Champs réservés au serveur à écrire après une écriture de spot. Vide = rien à faire :
// c'est ce qui évite la boucle, puisque l'écriture de ces champs relance la function.
export async function spotServerFields(
  before: SpotData,
  after: SpotData,
  readStats: () => Promise<Fields>,
): Promise<Fields> {
  if (!after) return {};
  const location = after.location;
  const geohash =
    location && locationChanged(before?.location, location)
      ? { geohash: geohashFor(location.latitude, location.longitude) }
      : {};
  // Les compteurs ne sont posés qu'à la création ; ensuite chaque avis ou favori les recalcule.
  const stats = before ? {} : await readStats();
  return { ...geohash, ...stats };
}
