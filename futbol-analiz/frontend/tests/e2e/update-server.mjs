// Güncelleme akışı testleri için yardımcılar:
// - Node'da küçük bir ustar yazıcı + zlib.gzipSync ile veri paketi (docs/GUNCELLEME.md "Paket biçimi v1"),
// - manifest.json üretimi,
// - raw.githubusercontent.com'u taklit eden ikinci bir http sunucusu (başka port = başka köken,
//   "Access-Control-Allow-Origin: *" ile). Her senaryo /s/<ad>/manifest.json ve /s/<ad>/bundles/... altında.
import crypto from "node:crypto";
import http from "node:http";
import zlib from "node:zlib";

const BLOCK = 512;

function octal(n, width) {
  return `${n.toString(8).padStart(width - 1, "0")}\0`;
}

function header({ name, size, mtime, typeflag = "0", prefix = "" }) {
  const h = Buffer.alloc(BLOCK, 0);
  if (Buffer.byteLength(name) > 100 || Buffer.byteLength(prefix) > 155) throw new Error(`tar adı çok uzun: ${name}`);
  h.write(name, 0, "utf8");
  h.write(octal(typeflag === "5" ? 0o755 : 0o644, 8), 100, "ascii");
  h.write(octal(0, 8), 108, "ascii");
  h.write(octal(0, 8), 116, "ascii");
  h.write(octal(size, 12), 124, "ascii");
  h.write(octal(mtime, 12), 136, "ascii");
  h.write("        ", 148, "ascii");
  h.write(typeflag, 156, "ascii");
  h.write("ustar\0", 257, "ascii");
  h.write("00", 263, "ascii");
  if (prefix) h.write(prefix, 345, "utf8");
  let sum = 0;
  for (const b of h) sum += b;
  h.write(`${sum.toString(8).padStart(6, "0")}\0 `, 148, "ascii");
  return h;
}

function pad(data) {
  const rem = data.length % BLOCK;
  return rem ? Buffer.concat([data, Buffer.alloc(BLOCK - rem, 0)]) : data;
}

function paxData(records) {
  const parts = Object.entries(records).map(([k, v]) => {
    const body = ` ${k}=${v}\n`;
    let len = Buffer.byteLength(body) + 1;
    while (String(len).length + Buffer.byteLength(body) !== len) len = String(len).length + Buffer.byteLength(body);
    return `${len}${body}`;
  });
  return Buffer.from(parts.join(""), "utf8");
}

/**
 * entries: [{ path, data: Buffer, style?: "plain" | "prefix" | "pax" }]
 * Okuyucunun farklı biçimleri tanıdığını sınamak için isteğe bağlı: pax genel başlığı ('g') ve dizin girdisi ('5').
 */
export function buildTar(entries, { mtime = 0, globalPax = false, dirs = [] } = {}) {
  const out = [];
  if (globalPax) {
    const d = paxData({ comment: "test genel başlığı" });
    out.push(header({ name: "pax_global_header", size: d.length, mtime, typeflag: "g" }), pad(d));
  }
  for (const d of dirs) out.push(header({ name: d.endsWith("/") ? d : `${d}/`, size: 0, mtime, typeflag: "5" }));
  for (const e of entries) {
    const style = e.style ?? "plain";
    if (style === "pax") {
      const d = paxData({ path: e.path });
      out.push(header({ name: "PaxHeader/x", size: d.length, mtime, typeflag: "x" }), pad(d));
      out.push(header({ name: "yer-tutucu-ad", size: e.data.length, mtime }), pad(e.data));
    } else if (style === "prefix") {
      const i = e.path.lastIndexOf("/");
      out.push(header({ name: e.path.slice(i + 1), prefix: e.path.slice(0, i), size: e.data.length, mtime }), pad(e.data));
    } else {
      out.push(header({ name: e.path, size: e.data.length, mtime }), pad(e.data));
    }
  }
  out.push(Buffer.alloc(BLOCK * 2, 0));
  return Buffer.concat(out);
}

export function stampOf(generatedAt) {
  return new Date(generatedAt).toISOString().replace(/\.\d{3}Z$/, "Z").replace(/[-:]/g, "");
}

/** files: { "teams/T1.json": nesne | Buffer } → { gz, sha256, size, files, uncompressedSize, stamp, path } */
export function buildBundle(files, generatedAt, { styles = {}, globalPax = true, dirs = ["teams"] } = {}) {
  const entries = Object.keys(files)
    .sort()
    .map((p) => ({
      path: p,
      data: Buffer.isBuffer(files[p]) ? files[p] : Buffer.from(JSON.stringify(files[p]), "utf8"),
      style: styles[p],
    }));
  const mtime = Math.floor(Date.parse(generatedAt) / 1000);
  const tar = buildTar(entries, { mtime, globalPax, dirs });
  const gz = zlib.gzipSync(tar);
  const stamp = stampOf(generatedAt);
  return {
    gz,
    sha256: crypto.createHash("sha256").update(gz).digest("hex"),
    size: gz.length,
    files: entries.length,
    // arka uçla aynı anlam: gzip açıldıktan sonraki tar akışının bayt sayısı
    uncompressedSize: tar.length,
    stamp,
    path: `bundles/fa-${stamp}.tar.gz`,
  };
}

export function makeManifest(bundle, meta, overrides = {}) {
  return {
    format: 1,
    kind: "futbol-analiz-veri",
    version: bundle.stamp,
    generated_at: meta.generated_at,
    data_cutoff: meta.data_cutoff ?? null,
    models_trained_at: meta.models_trained_at ?? null,
    snapshot_stats: { leagues: 2, analyses: 1, n_failed: 0 },
    min_app_version: "0.2.0",
    bundle: {
      path: bundle.path,
      size: bundle.size,
      sha256: bundle.sha256,
      files: bundle.files,
      uncompressed_size: bundle.uncompressedSize,
    },
    published_at: "2026-12-07T06:30:00Z",
    pipeline: "daily",
    app: null,
    ...overrides,
  };
}

/** raw.githubusercontent.com taklidi. add(ad, { manifest, files: { "bundles/..": Buffer }, slowMs }) */
export function startUpdateServer() {
  const scenarios = new Map();
  const hits = new Map();
  const server = http.createServer((req, res) => {
    const cors = { "Access-Control-Allow-Origin": "*", "Cache-Control": "max-age=300" };
    if (req.method === "OPTIONS") {
      res.writeHead(204, { ...cors, "Access-Control-Allow-Methods": "GET", "Access-Control-Allow-Headers": "*" }).end();
      return;
    }
    const u = new URL(req.url, "http://127.0.0.1");
    const m = /^\/s\/([^/]+)\/(.+)$/.exec(u.pathname);
    const sc = m ? scenarios.get(m[1]) : null;
    if (!sc) {
      res.writeHead(404, { ...cors, "Content-Type": "text/plain; charset=utf-8" }).end("404: Not Found");
      return;
    }
    hits.get(m[1]).push(m[2]);
    if (m[2] === "manifest.json") {
      res.writeHead(200, { ...cors, "Content-Type": "text/plain; charset=utf-8" }).end(JSON.stringify(sc.manifest));
      return;
    }
    const body = sc.files?.[m[2]];
    if (!body) {
      res.writeHead(404, { ...cors, "Content-Type": "text/plain; charset=utf-8" }).end("404: Not Found");
      return;
    }
    res.writeHead(200, { ...cors, "Content-Type": "application/octet-stream", "Content-Length": String(body.length) });
    if (!sc.slowMs) {
      res.end(body);
      return;
    }
    // Yavaş indirme: ilerleme göstergesinin görülebilmesi için parça parça
    const chunk = Math.max(1, Math.ceil(body.length / 8));
    let off = 0;
    const tick = () => {
      if (off >= body.length) {
        res.end();
        return;
      }
      res.write(body.subarray(off, off + chunk));
      off += chunk;
      setTimeout(tick, sc.slowMs);
    };
    setTimeout(tick, sc.slowMs);
  });
  return new Promise((resolve, reject) => {
    server.on("error", reject);
    server.listen(0, "127.0.0.1", () => {
      const url = `http://127.0.0.1:${server.address().port}`;
      resolve({
        server,
        url,
        add(name, sc) {
          scenarios.set(name, sc);
          hits.set(name, []);
          return `${url}/s/${name}/manifest.json`;
        },
        hits: (name) => hits.get(name) ?? [],
      });
    });
  });
}
