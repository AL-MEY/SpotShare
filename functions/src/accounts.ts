// Dit si un e-mail a déjà un compte. Pur ou reçoit la recherche en paramètre : testable sans Firebase.
const MAX_EMAIL_LENGTH = 254;
const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

// null = entrée refusée : on n'interroge pas Auth avec autre chose qu'un e-mail plausible.
export function parseEmail(data: unknown): string | null {
  if (typeof data !== 'object' || data === null) return null;
  const { email } = data as Record<string, unknown>;
  if (typeof email !== 'string') return null;
  const trimmed = email.trim();
  return trimmed.length <= MAX_EMAIL_LENGTH && EMAIL_PATTERN.test(trimmed) ? trimmed : null;
}

export async function isRegistered(
  email: string,
  getUserByEmail: (email: string) => Promise<unknown>,
): Promise<boolean> {
  try {
    await getUserByEmail(email);
    return true;
  } catch (error) {
    if ((error as { code?: unknown }).code === 'auth/user-not-found') return false;
    throw error;
  }
}
