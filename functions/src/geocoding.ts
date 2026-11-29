// Géocodage par Geoapify. Tout ici est pur ou reçoit `fetch` en paramètre : testable sans réseau ni clé.
const API = 'https://api.geoapify.com/v1/geocode';
const LANGUAGES = ['fr', 'en'];
export const MIN_QUERY_LENGTH = 3;
export const MAX_QUERY_LENGTH = 200;
export const MAX_SUGGESTIONS = 5;

// confidence : note du service de 0 à 1 (0 s'il ne la donne pas). L'app s'en sert pour savoir
// si une adresse tapée hors ligne peut être placée sans demander confirmation.
export type Suggestion = { label: string; latitude: number; longitude: number; confidence: number };
export type SearchQuery = { text: string; lang: string };
export type ReverseQuery = { latitude: number; longitude: number; lang: string };
type Fetcher = (url: string) => Promise<{ ok: boolean; status: number; json(): Promise<unknown> }>;

function langOf(data: Record<string, unknown>): string {
  return typeof data.lang === 'string' && LANGUAGES.includes(data.lang) ? data.lang : 'fr';
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null;
}

function inRange(value: unknown, max: number): value is number {
  return typeof value === 'number' && Number.isFinite(value) && Math.abs(value) <= max;
}

// null = entrée refusée : on ne relaie jamais une requête mal formée au service payant.
export function parseSearch(data: unknown): SearchQuery | null {
  if (!isRecord(data) || typeof data.query !== 'string') return null;
  const text = data.query.trim();
  if (text.length < MIN_QUERY_LENGTH || text.length > MAX_QUERY_LENGTH) return null;
  return { text, lang: langOf(data) };
}

export function parseReverse(data: unknown): ReverseQuery | null {
  if (!isRecord(data)) return null;
  const { latitude, longitude } = data;
  if (!inRange(latitude, 90) || !inRange(longitude, 180)) return null;
  return { latitude, longitude, lang: langOf(data) };
}

export function searchUrl(query: SearchQuery, apiKey: string): string {
  const params = new URLSearchParams({
    text: query.text,
    lang: query.lang,
    limit: String(MAX_SUGGESTIONS),
    format: 'json',
    apiKey,
  });
  return `${API}/autocomplete?${params}`;
}

export function reverseUrl(query: ReverseQuery, apiKey: string): string {
  const params = new URLSearchParams({
    lat: String(query.latitude),
    lon: String(query.longitude),
    lang: query.lang,
    limit: '1',
    format: 'json',
    apiKey,
  });
  return `${API}/reverse?${params}`;
}

// Ne garde que ce dont l'app a besoin ; un résultat incomplet est ignoré plutôt que de faire échouer l'appel.
export function suggestionsFrom(body: unknown): Suggestion[] {
  if (!isRecord(body) || !Array.isArray(body.results)) return [];
  const suggestions: Suggestion[] = [];
  for (const result of body.results) {
    if (!isRecord(result)) continue;
    const { formatted, lat, lon } = result;
    if (typeof formatted !== 'string' || formatted.length === 0) continue;
    if (!inRange(lat, 90) || !inRange(lon, 180)) continue;
    const rank = isRecord(result.rank) ? result.rank.confidence : undefined;
    const confidence = inRange(rank, 1) && rank >= 0 ? rank : 0;
    suggestions.push({ label: formatted, latitude: lat, longitude: lon, confidence });
  }
  return suggestions.slice(0, MAX_SUGGESTIONS);
}

// L'URL contient la clé : elle ne doit jamais apparaître dans un message d'erreur ni un log.
export async function fetchSuggestions(url: string, fetcher: Fetcher = fetch): Promise<Suggestion[]> {
  const response = await fetcher(url);
  if (!response.ok) throw new Error(`Geoapify a répondu ${response.status}`);
  return suggestionsFrom(await response.json());
}
