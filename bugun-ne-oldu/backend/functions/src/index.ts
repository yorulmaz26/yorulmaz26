import { initializeApp } from "firebase-admin/app";
import { FieldValue, getFirestore } from "firebase-admin/firestore";
import { setGlobalOptions } from "firebase-functions/v2";
import { defineSecret } from "firebase-functions/params";
import { CallableRequest, HttpsError, onCall } from "firebase-functions/v2/https";
import { onMessagePublished } from "firebase-functions/v2/pubsub";
import { onObjectDeleted, onObjectFinalized } from "firebase-functions/v2/storage";
import { deleteAccountData } from "./account";
import { requireRecentLogin } from "./guards";
import { aiGenerateCore, claudeLlm, parseAiRequest } from "./ai";
import { handleRtdnCore, parseVerifyInput, RtdnMessage, verifyPurchaseCore } from "./billing";
import { REGION } from "./config";
import { AppError } from "./errors";
import { GooglePlayApi } from "./play";
import { FirestoreServerStore } from "./stores";
import { ownerOfMediaPath } from "./usage";

initializeApp();
setGlobalOptions({ region: REGION, maxInstances: 10 });

const ANTHROPIC_API_KEY = defineSecret("ANTHROPIC_API_KEY");
/** Play RTDN konusu; Play Console'da bu konu tanımlanmalı [sizde]. */
const RTDN_TOPIC = "play-rtdn";

const store = () => new FirestoreServerStore(getFirestore());
const play = new GooglePlayApi();

/** Çekirdek hatalarını istemcinin anlayacağı callable hatasına çevirir; beklenmeyen hata ayrıntısı dışarı sızmaz. */
async function callable<T>(fn: () => Promise<T>): Promise<T> {
  try {
    return await fn();
  } catch (e) {
    if (e instanceof AppError) throw new HttpsError(e.code, e.message);
    if (e instanceof HttpsError) throw e;
    throw new HttpsError("internal", "internal");
  }
}

function uidOf(req: CallableRequest): string {
  const uid = req.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "sign_in_required");
  return uid;
}

/** App Check: dağıtımda zorunlu tutulması önerilir (APP_CHECK_ENFORCE=true). */
const enforceAppCheck = process.env.APP_CHECK_ENFORCE === "true";

export const verifyPurchase = onCall({ enforceAppCheck }, (req) => callable(async () => {
  const uid = uidOf(req);
  const entitlement = await verifyPurchaseCore(store(), play, uid, parseVerifyInput(req.data), Date.now());
  return { entitlement };
}));

export const aiGenerate = onCall(
  { enforceAppCheck, secrets: [ANTHROPIC_API_KEY], timeoutSeconds: 90, memory: "512MiB" },
  (req) => callable(async () => {
    const uid = uidOf(req);
    return aiGenerateCore(store(), claudeLlm(ANTHROPIC_API_KEY.value()), uid, parseAiRequest(req.data), Date.now());
  }),
);

export const deleteAccount = onCall({ enforceAppCheck, timeoutSeconds: 300 }, (req) => callable(async () => {
  const uid = uidOf(req);
  requireRecentLogin(req.auth?.token.auth_time, Math.floor(Date.now() / 1000));
  await deleteAccountData(uid);
  return { status: "DELETED" };
}));

export const playRtdn = onMessagePublished(RTDN_TOPIC, async (event) => {
  const msg = event.data.message.json as RtdnMessage;
  await handleRtdnCore(store(), play, msg, Date.now());
});

export const onMediaFinalize = onObjectFinalized(async (event) => {
  const uid = ownerOfMediaPath(event.data.name);
  if (!uid) return;
  await getFirestore().doc(`users/${uid}/private/usage`)
    .set({ storageBytes: FieldValue.increment(Number(event.data.size ?? 0)) }, { merge: true });
});

export const onMediaDelete = onObjectDeleted(async (event) => {
  const uid = ownerOfMediaPath(event.data.name);
  if (!uid) return;
  // update(): belge yoksa (ör. hesap silindi) yeniden oluşturulmaz.
  await getFirestore().doc(`users/${uid}/private/usage`)
    .update({ storageBytes: FieldValue.increment(-Number(event.data.size ?? 0)) })
    .catch((e: { code?: number }) => { if (e.code !== 5) throw e; }); // 5 = NOT_FOUND
});
