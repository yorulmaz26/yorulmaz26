import { OAuth2Client } from "google-auth-library";
import type { GoogleIdentity, GoogleIdVerifier, PubSubVerifier } from "../deps.js";

const GOOGLE_ISSUERS = new Set(["accounts.google.com", "https://accounts.google.com"]);

/** Google Sign-In ID token verification (signature via Google certs, aud, exp, iss). */
export class GoogleIdTokenVerifier implements GoogleIdVerifier {
  private readonly client = new OAuth2Client();
  constructor(private readonly webClientId: string) {}

  async verify(idToken: string): Promise<GoogleIdentity> {
    const ticket = await this.client.verifyIdToken({ idToken, audience: this.webClientId });
    const p = ticket.getPayload();
    if (!p || !p.sub || !p.iss || !GOOGLE_ISSUERS.has(p.iss)) throw new Error("invalid google id token");
    return { sub: p.sub, emailVerified: p.email_verified === true };
  }
}

/** Verifies the OIDC token Pub/Sub push attaches (iss, aud, signer service account). */
export class GooglePubSubVerifier implements PubSubVerifier {
  private readonly client = new OAuth2Client();
  constructor(
    private readonly audience: string,
    private readonly serviceAccountEmail: string,
  ) {}

  async verify(bearerToken: string): Promise<void> {
    const ticket = await this.client.verifyIdToken({ idToken: bearerToken, audience: this.audience });
    const p = ticket.getPayload();
    if (!p || !p.iss || !GOOGLE_ISSUERS.has(p.iss)) throw new Error("bad issuer");
    if (p.email !== this.serviceAccountEmail || p.email_verified !== true) throw new Error("bad signer");
  }
}
