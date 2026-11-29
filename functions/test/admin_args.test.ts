import assert from 'node:assert/strict';
import { test } from 'node:test';
import { parseAdminArgs, withAdminClaim } from '../scripts/admin_args.js';

const DEV = 'spotshare-dev-b6185';

test('parseAdminArgs lit le projet et l\'uid', () => {
  assert.deepEqual(parseAdminArgs(['--project', DEV, '--uid', 'abc']), {
    projectId: DEV,
    uid: 'abc',
    revoke: false,
  });
});

test('parseAdminArgs reconnaît --revoke', () => {
  const args = parseAdminArgs(['--uid', 'abc', '--revoke', '--project', DEV]);

  assert.deepEqual(args, { projectId: DEV, uid: 'abc', revoke: true });
});

test('parseAdminArgs refuse un projet inconnu ou absent', () => {
  assert.ok('error' in parseAdminArgs(['--project', 'autre', '--uid', 'abc']));
  assert.ok('error' in parseAdminArgs(['--uid', 'abc']));
});

test('parseAdminArgs refuse un uid absent', () => {
  assert.ok('error' in parseAdminArgs(['--project', DEV]));
  assert.ok('error' in parseAdminArgs(['--project', DEV, '--uid', '--revoke']));
});

test('withAdminClaim pose admin sans toucher aux autres claims', () => {
  assert.deepEqual(withAdminClaim({ beta: true }, false), { beta: true, admin: true });
  assert.deepEqual(withAdminClaim(undefined, false), { admin: true });
});

test('withAdminClaim retire admin sans toucher aux autres claims', () => {
  assert.deepEqual(withAdminClaim({ beta: true, admin: true }, true), { beta: true });
});
