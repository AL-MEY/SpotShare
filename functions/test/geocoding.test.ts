import assert from 'node:assert/strict';
import { test } from 'node:test';
import {
  fetchSuggestions,
  isExactMatch,
  parseReverse,
  parseSearch,
  reverseUrl,
  searchUrl,
  suggestionsFrom,
} from '../src/geocoding.js';

const rivoli = { formatted: '1 Rue de Rivoli, 75004 Paris, France', lat: 48.8553, lon: 2.3601 };

test('parseSearch nettoie le texte et prend le français par défaut', () => {
  assert.deepEqual(parseSearch({ query: '  rue de rivoli ' }), { text: 'rue de rivoli', lang: 'fr' });
  assert.deepEqual(parseSearch({ query: 'rivoli', lang: 'en' }), { text: 'rivoli', lang: 'en' });
  assert.deepEqual(parseSearch({ query: 'rivoli', lang: 'xx' }), { text: 'rivoli', lang: 'fr' });
});

test('parseSearch refuse un texte absent, trop court ou trop long', () => {
  for (const data of [null, 'rivoli', {}, { query: 42 }, { query: ' ab ' }, { query: 'a'.repeat(201) }]) {
    assert.equal(parseSearch(data), null);
  }
});

test('parseReverse accepte des coordonnées valides', () => {
  assert.deepEqual(parseReverse({ latitude: 48.85, longitude: 2.35, lang: 'en' }), {
    latitude: 48.85,
    longitude: 2.35,
    lang: 'en',
  });
});

test('parseReverse refuse des coordonnées absentes ou hors bornes', () => {
  for (const data of [
    null,
    {},
    { latitude: '48', longitude: 2 },
    { latitude: 91, longitude: 2 },
    { latitude: 48, longitude: -181 },
    { latitude: Number.NaN, longitude: 2 },
  ]) {
    assert.equal(parseReverse(data), null);
  }
});

test('searchUrl encode le texte et limite le nombre de résultats', () => {
  const url = new URL(searchUrl({ text: 'café & thé', lang: 'fr' }, 'KEY'));

  assert.equal(url.origin + url.pathname, 'https://api.geoapify.com/v1/geocode/autocomplete');
  assert.equal(url.searchParams.get('text'), 'café & thé');
  assert.equal(url.searchParams.get('lang'), 'fr');
  assert.equal(url.searchParams.get('limit'), '5');
  assert.equal(url.searchParams.get('format'), 'json');
  assert.equal(url.searchParams.get('apiKey'), 'KEY');
});

test('reverseUrl envoie la position', () => {
  const url = new URL(reverseUrl({ latitude: 48.85, longitude: 2.35, lang: 'en' }, 'KEY'));

  assert.equal(url.origin + url.pathname, 'https://api.geoapify.com/v1/geocode/reverse');
  assert.equal(url.searchParams.get('lat'), '48.85');
  assert.equal(url.searchParams.get('lon'), '2.35');
  assert.equal(url.searchParams.get('lang'), 'en');
});

test('suggestionsFrom ne garde que le libellé et la position', () => {
  const body = { results: [{ ...rivoli, country: 'France', rank: { confidence: 1 } }] };

  assert.deepEqual(suggestionsFrom(body), [
    { label: rivoli.formatted, latitude: 48.8553, longitude: 2.3601, exact: false },
  ]);
});

test('suggestionsFrom ignore un résultat incomplet et une réponse inattendue', () => {
  const body = { results: [{ formatted: 'Sans position' }, null, { lat: 1, lon: 2 }, rivoli] };

  assert.equal(suggestionsFrom(body).length, 1);
  assert.deepEqual(suggestionsFrom(null), []);
  assert.deepEqual(suggestionsFrom({ results: 'x' }), []);
});

test('suggestionsFrom renvoie 5 résultats au plus', () => {
  const body = { results: Array.from({ length: 8 }, () => rivoli) };

  assert.equal(suggestionsFrom(body).length, 5);
});

test('fetchSuggestions transforme la réponse du service', async () => {
  const fetcher = async () => ({ ok: true, status: 200, json: async () => ({ results: [rivoli] }) });

  const suggestions = await fetchSuggestions('https://exemple', fetcher);

  assert.equal(suggestions[0].label, rivoli.formatted);
});

test('fetchSuggestions échoue sans révéler l\'URL, qui contient la clé', async () => {
  const fetcher = async () => ({ ok: false, status: 401, json: async () => ({}) });

  await assert.rejects(
    fetchSuggestions('https://exemple?apiKey=SECRET', fetcher),
    (err: Error) => !err.message.includes('SECRET') && err.message.includes('401'),
  );
});

const building = { result_type: 'building', rank: { confidence: 1, match_type: 'full_match' } };

test('isExactMatch : un bâtiment reconnu en entier avec une confiance de 1', () => {
  assert.equal(isExactMatch(building), true);
  assert.equal(isExactMatch({ ...building, result_type: 'amenity' }), true);
});

test('isExactMatch refuse une rue ou une ville, même reconnues en entier', () => {
  assert.equal(isExactMatch({ ...building, result_type: 'street' }), false);
  assert.equal(isExactMatch({ ...building, result_type: 'city' }), false);
});

test('isExactMatch refuse une confiance imparfaite ou une adresse reconnue en partie', () => {
  assert.equal(isExactMatch({ ...building, rank: { confidence: 0.99, match_type: 'full_match' } }), false);
  assert.equal(isExactMatch({ ...building, rank: { confidence: 1, match_type: 'match_by_street' } }), false);
});

test('isExactMatch est faux quand le service ne se prononce pas', () => {
  assert.equal(isExactMatch({}), false);
  assert.equal(isExactMatch({ result_type: 'building' }), false);
  assert.equal(isExactMatch({ rank: { confidence: 1, match_type: 'full_match' } }), false);
});

test('suggestionsFrom marque seulement le résultat certain', () => {
  const body = { results: [{ ...rivoli, ...building }, { ...rivoli, result_type: 'street' }] };

  assert.deepEqual(
    suggestionsFrom(body).map((s) => s.exact),
    [true, false],
  );
});
