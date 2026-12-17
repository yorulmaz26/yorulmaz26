import { GoogleAuth } from "google-auth-library";
import { ANDROID_PACKAGE } from "./config";
import { SubscriptionPurchaseV2 } from "./entitlement";

/** Play Developer API'nin kullandığımız iki çağrısı; testlerde sahtesi verilir. */
export interface PlayApi {
  getSubscription(purchaseToken: string): Promise<SubscriptionPurchaseV2>;
  acknowledge(productId: string, purchaseToken: string): Promise<void>;
}

export class PlayApiError extends Error {
  constructor(readonly status: number, message: string) { super(message); }
}

/**
 * Gerçek uygulama: Functions servis hesabı (Play Console'da yetkilendirilmiş olmalı [sizde]) ile REST çağrısı.
 * Anahtar dosyası gerekmez; uygulama varsayılan kimlik bilgileri kullanılır.
 */
export class GooglePlayApi implements PlayApi {
  private readonly auth = new GoogleAuth({ scopes: ["https://www.googleapis.com/auth/androidpublisher"] });
  private readonly base =
    `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${ANDROID_PACKAGE}/purchases`;

  async getSubscription(purchaseToken: string): Promise<SubscriptionPurchaseV2> {
    const client = await this.auth.getClient();
    try {
      const res = await client.request<SubscriptionPurchaseV2>({
        url: `${this.base}/subscriptionsv2/tokens/${encodeURIComponent(purchaseToken)}`,
        timeout: 15_000,
      });
      return res.data;
    } catch (e: unknown) {
      const status = (e as { response?: { status?: number } }).response?.status ?? 0;
      throw new PlayApiError(status, "play_get_failed");
    }
  }

  async acknowledge(productId: string, purchaseToken: string): Promise<void> {
    const client = await this.auth.getClient();
    try {
      await client.request({
        url: `${this.base}/subscriptions/${encodeURIComponent(productId)}/tokens/${encodeURIComponent(purchaseToken)}:acknowledge`,
        method: "POST",
        data: {},
        timeout: 15_000,
      });
    } catch (e: unknown) {
      const status = (e as { response?: { status?: number } }).response?.status ?? 0;
      throw new PlayApiError(status, "play_ack_failed");
    }
  }
}
