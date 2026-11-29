import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { parseAdminArgs, withAdminClaim } from './admin_args.js';

// Donne ou retire le rôle administrateur : npm run set-admin -- --project <id> --uid <uid> [--revoke]
// Le rôle est un « custom claim » du jeton de connexion, lu par firestore.rules (isAdmin) et par l'app.
async function main() {
  const args = parseAdminArgs(process.argv.slice(2));
  if ('error' in args) {
    console.error(`Refus : ${args.error}.`);
    console.error('Usage : npm run set-admin -- --project <id> --uid <uid> [--revoke]');
    process.exit(1);
  }

  initializeApp({ projectId: args.projectId });
  const auth = getAuth();
  const user = await auth.getUser(args.uid);
  await auth.setCustomUserClaims(args.uid, withAdminClaim(user.customClaims, args.revoke));

  const who = user.email ?? args.uid;
  console.log(
    args.revoke
      ? `${who} n'est plus administrateur sur ${args.projectId}.`
      : `${who} est administrateur sur ${args.projectId}.`,
  );
  console.log('Le changement est visible dans l\'app à la prochaine connexion (ou au plus tard une heure après).');
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
