import assert from 'node:assert/strict';
import { test } from 'node:test';
import { isRegistered, parseEmail } from '../src/accounts.js';

test('accepte un e-mail, sans les espaces autour', () => {
  assert.equal(parseEmail({ email: ' a@spotshare.app ' }), 'a@spotshare.app');
});

test('refuse une entrée qui n’est pas un e-mail', () => {
  for (const data of [null, 'a@spotshare.app', {}, { email: 42 }, { email: 'pas-un-email' }]) {
    assert.equal(parseEmail(data), null);
  }
  assert.equal(parseEmail({ email: `${'a'.repeat(250)}@b.fr` }), null);
});

test('un compte trouvé est enregistré', async () => {
  assert.equal(await isRegistered('a@spotshare.app', async () => ({})), true);
});

test('un compte introuvable ne l’est pas', async () => {
  const notFound = async () => {
    throw Object.assign(new Error(), { code: 'auth/user-not-found' });
  };
  assert.equal(await isRegistered('a@spotshare.app', notFound), false);
});

test('une autre erreur remonte', async () => {
  const failing = async () => {
    throw new Error('panne');
  };
  await assert.rejects(isRegistered('a@spotshare.app', failing), /panne/);
});
