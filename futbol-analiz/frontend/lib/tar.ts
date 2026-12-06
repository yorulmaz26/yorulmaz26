// En küçük POSIX ustar okuyucu (yalnızca veri paketi için; docs/GUNCELLEME.md "Paket biçimi v1").
// Desteklenenler: ad + `prefix` alanı, sekizlik boyut, normal dosya ('0' ya da NUL), dizin ('5', atlanır),
// pax 'x' başlığındaki `path=` (sonraki girdinin adını ezer), pax 'g' (yok sayılır), GNU 'L' uzun ad.
// Diğer türler (bağlantı, aygıt vb.), "..", mutlak yollar ve sınır dışı boyutlar reddedilir.

export interface TarEntry {
  /** Paket içindeki göreli POSIX yolu (ör. "teams/E0.json"). */
  path: string;
  /** Dosya içeriği (kaynak tamponun bir görünümü; kopyalanmaz). */
  bytes: Uint8Array;
}

export class TarError extends Error {
  constructor(message: string) {
    super(message);
    this.name = "TarError";
  }
}

const BLOCK = 512;
const utf8 = new TextDecoder("utf-8");

function field(h: Uint8Array, off: number, len: number): string {
  let end = off;
  const max = off + len;
  while (end < max && h[end] !== 0) end++;
  return utf8.decode(h.subarray(off, end));
}

function octal(h: Uint8Array, off: number, len: number, what: string): number {
  if (h[off] & 0x80) throw new TarError(`Tar başlığında desteklenmeyen ikili (base-256) ${what} alanı.`);
  const s = field(h, off, len).trim();
  if (s === "") return 0;
  if (!/^[0-7]+$/.test(s)) throw new TarError(`Tar başlığında geçersiz ${what} alanı: "${s}".`);
  const v = parseInt(s, 8);
  if (!Number.isSafeInteger(v)) throw new TarError(`Tar başlığında aşırı büyük ${what} alanı.`);
  return v;
}

function isZeroBlock(b: Uint8Array, off: number): boolean {
  for (let i = off; i < off + BLOCK; i++) if (b[i] !== 0) return false;
  return true;
}

function checksumOk(b: Uint8Array, off: number): boolean {
  const stored = octal(b, off + 148, 8, "sağlama toplamı");
  let sum = 0;
  for (let i = 0; i < BLOCK; i++) sum += i >= 148 && i < 156 ? 0x20 : b[off + i];
  return sum === stored;
}

/** pax kayıtları: "<uzunluk> <anahtar>=<değer>\n" */
function parsePax(data: Uint8Array): Record<string, string> {
  const out: Record<string, string> = {};
  let i = 0;
  while (i < data.length) {
    let sp = i;
    while (sp < data.length && data[sp] !== 0x20) sp++;
    if (sp >= data.length) break;
    const len = parseInt(utf8.decode(data.subarray(i, sp)), 10);
    if (!Number.isFinite(len) || len <= 0 || i + len > data.length) throw new TarError("Tar pax başlığı bozuk.");
    const rec = utf8.decode(data.subarray(sp + 1, i + len - 1)); // sondaki "\n" hariç
    const eq = rec.indexOf("=");
    if (eq > 0) out[rec.slice(0, eq)] = rec.slice(eq + 1);
    i += len;
  }
  return out;
}

/** Yolu doğrular ve normalleştirir; güvensizse hata fırlatır. */
export function safeTarPath(raw: string): string {
  let p = raw;
  while (p.startsWith("./")) p = p.slice(2);
  if (!p) throw new TarError("Tar girdisinin adı boş.");
  if (p.startsWith("/") || /^[A-Za-z]:/.test(p)) throw new TarError(`Tar girdisinde mutlak yol reddedildi: "${raw}".`);
  if (p.includes("\\") || /[\u0000-\u001f\u007f]/.test(p)) throw new TarError(`Tar girdisinde geçersiz karakter: "${raw}".`);
  const parts = p.split("/");
  if (parts.some((s) => s === "..")) throw new TarError(`Tar girdisinde ".." içeren yol reddedildi: "${raw}".`);
  const clean = parts.filter((s) => s !== "" && s !== ".");
  if (!clean.length) throw new TarError(`Tar girdisinin adı geçersiz: "${raw}".`);
  return clean.join("/");
}

/** Sıkıştırılmamış tar arşivini okur; yalnızca normal dosyaları döndürür. */
export function untar(buf: Uint8Array): TarEntry[] {
  const entries: TarEntry[] = [];
  const seen = new Set<string>();
  let off = 0;
  let paxPath: string | null = null;
  let longName: string | null = null;

  while (off + BLOCK <= buf.length) {
    if (isZeroBlock(buf, off)) {
      // Arşiv sonu: iki sıfır blok (tek blokla biten ya da kısa kesilen arşivler de kabul edilir)
      break;
    }
    if (!checksumOk(buf, off)) throw new TarError(`Tar başlığının sağlama toplamı tutmuyor (konum ${off}).`);
    const typeflag = String.fromCharCode(buf[off + 156] || 0x30); // NUL → '0'
    const size = octal(buf, off + 124, 12, "boyut");
    const dataStart = off + BLOCK;
    const dataEnd = dataStart + size;
    if (dataEnd > buf.length) throw new TarError("Tar arşivi kesik: girdi boyutu arşiv sınırını aşıyor.");
    const data = buf.subarray(dataStart, dataEnd);
    const next = dataStart + Math.ceil(size / BLOCK) * BLOCK;

    if (typeflag === "x") {
      const pax = parsePax(data);
      paxPath = pax.path ?? null;
    } else if (typeflag === "g") {
      // pax genel başlığı: yok sayılır
    } else if (typeflag === "L") {
      longName = field(data, 0, data.length);
    } else {
      const magic = field(buf, off + 257, 6);
      const name = field(buf, off, 100);
      const prefix = magic.startsWith("ustar") ? field(buf, off + 345, 155) : "";
      const raw = paxPath ?? longName ?? (prefix ? `${prefix}/${name}` : name);
      paxPath = null;
      longName = null;
      if (typeflag === "5") {
        safeTarPath(raw); // dizin: atlanır, ama yine de güvenli olmalı
      } else if (typeflag === "0" || typeflag === "7") {
        const path = safeTarPath(raw);
        if (seen.has(path)) throw new TarError(`Tar arşivinde aynı dosya iki kez var: "${path}".`);
        seen.add(path);
        entries.push({ path, bytes: data });
      } else {
        throw new TarError(`Tar arşivinde desteklenmeyen girdi türü ('${typeflag}'): "${raw}".`);
      }
    }
    off = next;
  }
  if (paxPath !== null || longName !== null) throw new TarError("Tar arşivi uzun ad başlığından sonra bitiyor.");
  return entries;
}
