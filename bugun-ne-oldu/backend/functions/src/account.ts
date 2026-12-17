import { getAuth } from "firebase-admin/auth";
import { getFirestore } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";
import { hashId, safeLog } from "./safeLog";

/**
 * Kullanıcının tüm bulut verisini siler: Firestore alt ağacı, Storage dosyaları, token bağları, Auth kaydı.
 * Sıra önemlidir: Auth en son silinir, böylece yarıda kalırsa kullanıcı tekrar deneyebilir (idempotent).
 * Cihazdaki yerel veriye dokunulmaz.
 */
export async function deleteAccountData(uid: string): Promise<void> {
  const db = getFirestore();
  await db.recursiveDelete(db.doc(`users/${uid}`));
  const tokens = await db.collection("purchaseTokens").where("uid", "==", uid).get();
  await Promise.all(tokens.docs.map((d) => d.ref.delete()));
  await getStorage().bucket().deleteFiles({ prefix: `users/${uid}/` });
  try {
    await getAuth().deleteUser(uid);
  } catch (e: unknown) {
    if ((e as { code?: string }).code !== "auth/user-not-found") throw e;
  }
  safeLog.info("account deleted", { fn: "deleteAccount", uidHash: hashId(uid), count: tokens.size });
}
