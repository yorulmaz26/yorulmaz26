// İndirilen veri paketinin IndexedDB deposu ("fa-guncelleme").
//
// Şema (sürüm 1):
//   files : anahtar "<yuva>|<göreli yol>" (ör. "s1abc|teams/E0.json") → dosyanın JSON metni (string)
//   state : anahtar "active" → ActiveBundle (etkin yuvanın kaydı)
//
// Kurulum sırası: tüm dosyalar YENİ bir yuvaya yazılır (≈200 dosyalık işlemlerle) → "active" kaydı tek bir
// işlemde yeni yuvaya çevrilir (atomik geçiş) → eski yuva silinir. Yarıda kalan kurulumların ve silinemeyen
// eski yuvaların dosyaları ("yetim yuvalar") açılışta temizlenir. IndexedDB yoksa özellik kapalıdır.

export interface ActiveBundle {
  slot: string;
  /** Manifest sürümü (YYYYMMDDTHHMMSSZ). */
  version: string;
  generated_at: string;
  data_cutoff: string | null;
  models_trained_at: string | null;
  /** Kurulum zamanı (ISO, UTC). */
  installed_at: string;
  files: number;
  /** Açılmış dosyaların toplam boyutu (bayt). */
  bytes: number;
  /** Paketin indirildiği manifest adresi. */
  source: string;
}

const DB_NAME = "fa-guncelleme";
const DB_VERSION = 1;
const FILES = "files";
const STATE = "state";
const ACTIVE_KEY = "active";
const BATCH = 200;

export class StoreUnavailableError extends Error {
  constructor(message: string) {
    super(message);
    this.name = "StoreUnavailableError";
  }
}

export function storeSupported(): boolean {
  try {
    return typeof indexedDB !== "undefined" && indexedDB !== null;
  } catch {
    return false;
  }
}

function req<T>(r: IDBRequest<T>): Promise<T> {
  return new Promise((resolve, reject) => {
    r.onsuccess = () => resolve(r.result);
    r.onerror = () => reject(r.error ?? new Error("IndexedDB isteği başarısız"));
  });
}

function done(tx: IDBTransaction): Promise<void> {
  return new Promise((resolve, reject) => {
    tx.oncomplete = () => resolve();
    tx.onerror = () => reject(tx.error ?? new Error("IndexedDB işlemi başarısız"));
    tx.onabort = () => reject(tx.error ?? new Error("IndexedDB işlemi iptal edildi (depolama alanı yetersiz olabilir)"));
  });
}

let dbPromise: Promise<IDBDatabase> | null = null;

function openDb(): Promise<IDBDatabase> {
  if (dbPromise) return dbPromise;
  if (!storeSupported()) {
    return Promise.reject(
      new StoreUnavailableError("Bu tarayıcıda IndexedDB kullanılamıyor; veri güncellemeleri indirilemez ve saklanamaz."),
    );
  }
  dbPromise = new Promise<IDBDatabase>((resolve, reject) => {
    let r: IDBOpenDBRequest;
    try {
      r = indexedDB.open(DB_NAME, DB_VERSION);
    } catch (e) {
      reject(new StoreUnavailableError(`IndexedDB açılamadı (${e instanceof Error ? e.message : "bilinmeyen hata"}).`));
      return;
    }
    r.onupgradeneeded = () => {
      const db = r.result;
      if (!db.objectStoreNames.contains(FILES)) db.createObjectStore(FILES);
      if (!db.objectStoreNames.contains(STATE)) db.createObjectStore(STATE);
    };
    r.onsuccess = () => {
      const db = r.result;
      // Başka bir sekme sürüm yükseltirse bağlantıyı bırak; sonraki çağrı yeniden açar.
      db.onversionchange = () => {
        db.close();
        dbPromise = null;
      };
      resolve(db);
    };
    r.onerror = () =>
      reject(new StoreUnavailableError(`IndexedDB açılamadı (${r.error?.message ?? "bilinmeyen hata"}).`));
    r.onblocked = () =>
      reject(new StoreUnavailableError("IndexedDB başka bir sekme tarafından kilitli; uygulamanın diğer sekmelerini kapatın."));
  }).catch((e) => {
    dbPromise = null;
    throw e;
  });
  return dbPromise;
}

const fileKey = (slot: string, path: string) => `${slot}|${path}`;
const slotRange = (slot: string) => IDBKeyRange.bound(`${slot}|`, `${slot}|\uffff`);

function isActiveBundle(x: unknown): x is ActiveBundle {
  if (!x || typeof x !== "object") return false;
  const o = x as Record<string, unknown>;
  return typeof o.slot === "string" && !!o.slot && typeof o.generated_at === "string" && !!o.generated_at;
}

/** Yeni, benzersiz yuva adı ("|" içermez). */
export function newSlotId(): string {
  const rnd = Math.floor(Math.random() * 0x100000000).toString(36);
  return `s${Date.now().toString(36)}${rnd}`;
}

/** Etkin paket kaydı; yoksa null. */
export async function getActive(): Promise<ActiveBundle | null> {
  const db = await openDb();
  const tx = db.transaction(STATE, "readonly");
  const v = await req(tx.objectStore(STATE).get(ACTIVE_KEY));
  return isActiveBundle(v) ? v : null;
}

/** Yuvadaki bir dosyanın metni; yoksa null. */
export async function readFile(slot: string, path: string): Promise<string | null> {
  const db = await openDb();
  const tx = db.transaction(FILES, "readonly");
  const v = await req(tx.objectStore(FILES).get(fileKey(slot, path)));
  return typeof v === "string" ? v : null;
}

/**
 * Dosyaları yuvaya yazar (BATCH dosyalık işlemlerle). `text` her dosyanın metnini üretir; böylece
 * tüm paket aynı anda bellekte metne çevrilmez.
 */
export async function writeFiles<T extends { path: string }>(
  slot: string,
  items: T[],
  text: (item: T) => string,
  onProgress?: (written: number, total: number) => void,
): Promise<void> {
  const db = await openDb();
  for (let i = 0; i < items.length; i += BATCH) {
    const tx = db.transaction(FILES, "readwrite");
    const st = tx.objectStore(FILES);
    const finished = done(tx);
    try {
      for (const it of items.slice(i, i + BATCH)) st.put(text(it), fileKey(slot, it.path));
    } catch (e) {
      try {
        tx.abort();
      } catch {
        /* zaten bitmiş olabilir */
      }
      finished.catch(() => undefined);
      throw e;
    }
    await finished;
    onProgress?.(Math.min(i + BATCH, items.length), items.length);
  }
}

/** "active" kaydını tek işlemde yeni yuvaya çevirir; önceki yuvanın adını döndürür. */
export async function activate(rec: ActiveBundle): Promise<string | null> {
  const db = await openDb();
  const tx = db.transaction(STATE, "readwrite");
  const st = tx.objectStore(STATE);
  const finished = done(tx);
  const read = new Promise<unknown>((resolve, reject) => {
    const g = st.get(ACTIVE_KEY);
    g.onerror = () => reject(g.error);
    g.onsuccess = () => {
      // Okuma ve yazma aynı işlemde: araya başka bir geçiş giremez.
      st.put(rec, ACTIVE_KEY);
      resolve(g.result);
    };
  });
  const [prev] = await Promise.all([read, finished]);
  return isActiveBundle(prev) ? prev.slot : null;
}

/** Bir yuvanın tüm dosyalarını siler. */
export async function deleteSlot(slot: string): Promise<void> {
  const db = await openDb();
  const tx = db.transaction(FILES, "readwrite");
  const finished = done(tx);
  tx.objectStore(FILES).delete(slotRange(slot));
  await finished;
}

/** Depodaki yuva adları (anahtar imleciyle yuva başına bir adım) ve biçimsiz anahtarlar. */
async function listSlots(db: IDBDatabase): Promise<{ slots: string[]; stray: IDBValidKey[] }> {
  const tx = db.transaction(FILES, "readonly");
  const finished = done(tx);
  const slots: string[] = [];
  const stray: IDBValidKey[] = [];
  const walk = new Promise<void>((resolve, reject) => {
    const r = tx.objectStore(FILES).openKeyCursor();
    r.onerror = () => reject(r.error);
    r.onsuccess = () => {
      const c = r.result;
      if (!c) {
        resolve();
        return;
      }
      const key = c.key;
      const i = typeof key === "string" ? key.indexOf("|") : -1;
      if (typeof key !== "string" || i <= 0) {
        stray.push(key);
        c.continue();
        return;
      }
      const slot = key.slice(0, i);
      slots.push(slot);
      c.continue(`${slot}|\uffff`);
    };
  });
  await Promise.all([walk, finished]);
  return { slots, stray };
}

/** Etkin olmayan (yarıda kalmış ya da eski) yuvaları siler; silinen yuva sayısını döndürür. */
export async function cleanupOrphans(): Promise<number> {
  const db = await openDb();
  const active = await getActive();
  const { slots, stray } = await listSlots(db);
  let n = 0;
  for (const s of slots) {
    if (active && s === active.slot) continue;
    await deleteSlot(s);
    n++;
  }
  if (stray.length) {
    const tx = db.transaction(FILES, "readwrite");
    const finished = done(tx);
    for (const k of stray) tx.objectStore(FILES).delete(k);
    await finished;
  }
  return n;
}

/** İndirilen her şeyi siler (gömülü veriye dönüş). Etkin kayıt ve dosyalar tek işlemde silinir. */
export async function clearAll(): Promise<void> {
  const db = await openDb();
  const tx = db.transaction([FILES, STATE], "readwrite");
  const finished = done(tx);
  tx.objectStore(STATE).delete(ACTIVE_KEY);
  tx.objectStore(FILES).clear();
  await finished;
}
