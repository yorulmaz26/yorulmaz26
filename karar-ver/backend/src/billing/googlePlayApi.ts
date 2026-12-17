import { GoogleAuth } from "google-auth-library";
import { PlayApiError, type PlayApi, type PlaySubscription } from "./types.js";

const BASE = "https://androidpublisher.googleapis.com/androidpublisher/v3/applications";

function statusOf(err: unknown): number | undefined {
  if (typeof err === "object" && err !== null) {
    const r = (err as { response?: { status?: unknown }; status?: unknown }).response?.status ?? (err as { status?: unknown }).status;
    if (typeof r === "number") return r;
  }
  return undefined;
}

/**
 * Google Play Developer API client (service account, scope androidpublisher).
 * Errors are re-thrown as PlayApiError carrying only the HTTP status: the original
 * error can contain the request URL, which includes the raw purchase token.
 */
export class GooglePlayApi implements PlayApi {
  private readonly auth: GoogleAuth;

  constructor(
    credentials: Record<string, unknown>,
    private readonly packageName: string,
  ) {
    this.auth = new GoogleAuth({
      credentials: credentials as { client_email: string; private_key: string },
      scopes: ["https://www.googleapis.com/auth/androidpublisher"],
    });
  }

  async getSubscriptionV2(purchaseToken: string): Promise<PlaySubscription | null> {
    const url = `${BASE}/${encodeURIComponent(this.packageName)}/purchases/subscriptionsv2/tokens/${encodeURIComponent(purchaseToken)}`;
    try {
      const res = await this.auth.request<PlaySubscription>({ url, method: "GET", timeout: 15_000, retry: true });
      return res.data;
    } catch (err) {
      const status = statusOf(err);
      if (status === 404 || status === 410) return null;
      if (status === 400) return null; // malformed / not a token for this package
      throw new PlayApiError("play subscriptionsv2.get failed", status);
    }
  }

  async acknowledge(productId: string, purchaseToken: string): Promise<void> {
    const url = `${BASE}/${encodeURIComponent(this.packageName)}/purchases/subscriptions/${encodeURIComponent(productId)}/tokens/${encodeURIComponent(purchaseToken)}:acknowledge`;
    try {
      await this.auth.request({ url, method: "POST", data: {}, timeout: 15_000, retry: true });
    } catch (err) {
      throw new PlayApiError("play subscriptions.acknowledge failed", statusOf(err));
    }
  }
}
