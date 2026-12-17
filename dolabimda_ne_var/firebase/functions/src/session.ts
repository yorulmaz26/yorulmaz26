import { CallableRequest, HttpsError } from 'firebase-functions/v2/https';
import { auth } from './admin';
import { tokenRevoked } from './lib/revocation';

/** Rejects disabled users and tokens issued before the last "sign out everywhere". */
export async function requireNotRevoked(req: CallableRequest<unknown>, uid: string): Promise<void> {
  const u = await auth().getUser(uid);
  if (u.disabled || tokenRevoked(req.auth?.token.auth_time, u.tokensValidAfterTime)) {
    throw new HttpsError('unauthenticated', 'session_revoked');
  }
}
