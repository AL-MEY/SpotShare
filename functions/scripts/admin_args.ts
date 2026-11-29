// Projets Firebase connus : une faute de frappe ne doit pas viser un autre projet.
export const PROJECT_IDS = ['spotshare-dev-b6185', 'spotshare-b7f94'];

export type AdminArgs =
  | { projectId: string; uid: string; revoke: boolean }
  | { error: string };

function valueOf(argv: string[], flag: string): string | undefined {
  const i = argv.indexOf(flag);
  const value = i >= 0 ? argv[i + 1] : undefined;
  return value && !value.startsWith('--') ? value : undefined;
}

// Lit « --project <id> --uid <uid> [--revoke] ».
export function parseAdminArgs(argv: string[]): AdminArgs {
  const projectId = valueOf(argv, '--project');
  const uid = valueOf(argv, '--uid');
  if (!projectId || !PROJECT_IDS.includes(projectId)) {
    return { error: `--project doit valoir ${PROJECT_IDS.join(' ou ')}` };
  }
  if (!uid) return { error: '--uid est obligatoire (Console Firebase → Authentication)' };
  return { projectId, uid, revoke: argv.includes('--revoke') };
}

// Garde les autres claims de l'utilisateur ; seul « admin » est posé ou retiré.
export function withAdminClaim(
  claims: Record<string, unknown> | undefined,
  revoke: boolean,
): Record<string, unknown> {
  const { admin: _admin, ...others } = claims ?? {};
  return revoke ? others : { ...others, admin: true };
}
