import { Firestore, FieldValue } from "firebase-admin/firestore";
import { Entitlement } from "./entitlement";

/** Sunucu durumuna erişim; iş kuralları bu arayüz üzerinden test edilir. */
export interface ServerStore {
  /** Token'ı hesaba bağlar. Başka hesaba bağlıysa false döner (bir satın alma = bir hesap). */
  bindToken(tokenHash: string, uid: string, productId: string, linkedTokenHash: string | null, now: number): Promise<boolean>;
  uidForToken(tokenHash: string): Promise<string | null>;
  writeEntitlement(uid: string, e: Entitlement): Promise<void>;
  readEntitlement(uid: string): Promise<Entitlement | null>;
  /** Aylık AI hakkından 1 düşer; hak yoksa null, varsa kalan hakkı döner. */
  reserveAi(uid: string, month: string, limit: number): Promise<number | null>;
  refundAi(uid: string, month: string): Promise<void>;
}

const entitlementDoc = (db: Firestore, uid: string) => db.doc(`users/${uid}/private/entitlement`);
const usageDoc = (db: Firestore, uid: string) => db.doc(`users/${uid}/private/usage`);

export class FirestoreServerStore implements ServerStore {
  constructor(private readonly db: Firestore) {}

  async bindToken(tokenHash: string, uid: string, productId: string, linked: string | null, now: number) {
    return this.db.runTransaction(async (tx) => {
      const ref = this.db.doc(`purchaseTokens/${tokenHash}`);
      const snap = await tx.get(ref);
      const owner = snap.exists ? (snap.get("uid") as string) : null;
      if (owner && owner !== uid) return false;
      if (!owner && linked) {
        // Yükseltme/yeniden abonelik: eski token başka hesaptaysa yeni token da ona aittir.
        const prev = await tx.get(this.db.doc(`purchaseTokens/${linked}`));
        if (prev.exists && prev.get("uid") !== uid) return false;
      }
      tx.set(ref, { uid, productId, linkedTokenHash: linked, boundAt: now }, { merge: true });
      return true;
    });
  }

  async uidForToken(tokenHash: string) {
    const snap = await this.db.doc(`purchaseTokens/${tokenHash}`).get();
    return snap.exists ? (snap.get("uid") as string) : null;
  }

  async writeEntitlement(uid: string, e: Entitlement) {
    await entitlementDoc(this.db, uid).set(e);
  }

  async readEntitlement(uid: string) {
    const snap = await entitlementDoc(this.db, uid).get();
    return snap.exists ? (snap.data() as Entitlement) : null;
  }

  async reserveAi(uid: string, month: string, limit: number) {
    return this.db.runTransaction(async (tx) => {
      const ref = usageDoc(this.db, uid);
      const snap = await tx.get(ref);
      const used = snap.exists && snap.get("aiMonth") === month ? (snap.get("aiCount") as number) : 0;
      if (used >= limit) return null;
      tx.set(ref, { aiMonth: month, aiCount: used + 1 }, { merge: true });
      return limit - used - 1;
    });
  }

  async refundAi(uid: string, month: string) {
    await this.db.runTransaction(async (tx) => {
      const ref = usageDoc(this.db, uid);
      const snap = await tx.get(ref);
      if (snap.exists && snap.get("aiMonth") === month && (snap.get("aiCount") as number) > 0) {
        tx.update(ref, { aiCount: FieldValue.increment(-1) });
      }
    });
  }
}

/** Testler için bellek içi uygulama. */
export class MemoryServerStore implements ServerStore {
  tokens = new Map<string, { uid: string; productId: string }>();
  entitlements = new Map<string, Entitlement>();
  ai = new Map<string, { month: string; count: number }>();

  async bindToken(tokenHash: string, uid: string, productId: string, linked: string | null) {
    const owner = this.tokens.get(tokenHash)?.uid;
    if (owner && owner !== uid) return false;
    if (!owner && linked) {
      const prev = this.tokens.get(linked)?.uid;
      if (prev && prev !== uid) return false;
    }
    this.tokens.set(tokenHash, { uid, productId });
    return true;
  }
  async uidForToken(tokenHash: string) { return this.tokens.get(tokenHash)?.uid ?? null; }
  async writeEntitlement(uid: string, e: Entitlement) { this.entitlements.set(uid, e); }
  async readEntitlement(uid: string) { return this.entitlements.get(uid) ?? null; }
  async reserveAi(uid: string, month: string, limit: number) {
    const cur = this.ai.get(uid);
    const used = cur && cur.month === month ? cur.count : 0;
    if (used >= limit) return null;
    this.ai.set(uid, { month, count: used + 1 });
    return limit - used - 1;
  }
  async refundAi(uid: string, month: string) {
    const cur = this.ai.get(uid);
    if (cur && cur.month === month && cur.count > 0) cur.count -= 1;
  }
}
