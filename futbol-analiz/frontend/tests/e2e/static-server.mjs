// out/ dizinini servis eden küçük statik sunucu (nginx'teki try_files davranışına benzer).
// Doğrudan çalıştırma: node tests/e2e/static-server.mjs [port]
import fs from "node:fs";
import http from "node:http";
import path from "node:path";
import { fileURLToPath } from "node:url";

const TYPES = {
  ".html": "text/html; charset=utf-8",
  ".js": "application/javascript; charset=utf-8",
  ".mjs": "application/javascript; charset=utf-8",
  ".css": "text/css; charset=utf-8",
  ".json": "application/json; charset=utf-8",
  ".txt": "text/plain; charset=utf-8",
  ".svg": "image/svg+xml",
  ".png": "image/png",
  ".ico": "image/x-icon",
  ".woff2": "font/woff2",
  ".map": "application/json",
};

function isFile(p) {
  try {
    return fs.statSync(p).isFile();
  } catch {
    return false;
  }
}

export function createStaticServer(root) {
  const absRoot = path.resolve(root);
  return http.createServer((req, res) => {
    let pathname;
    try {
      pathname = decodeURIComponent(new URL(req.url, "http://localhost").pathname);
    } catch {
      res.writeHead(400).end();
      return;
    }
    const target = path.normalize(path.join(absRoot, pathname));
    if (!target.startsWith(absRoot)) {
      res.writeHead(403).end();
      return;
    }
    const candidates = pathname.endsWith("/")
      ? [path.join(target, "index.html")]
      : [target, `${target}.html`, path.join(target, "index.html")];
    const file = candidates.find(isFile);
    if (!file) {
      const nf = path.join(absRoot, "404.html");
      res.writeHead(404, { "Content-Type": TYPES[".html"] });
      res.end(isFile(nf) ? fs.readFileSync(nf) : "404");
      return;
    }
    // /mac → /mac/ (trailingSlash ile tutarlı)
    if (!pathname.endsWith("/") && file === path.join(target, "index.html")) {
      res.writeHead(308, { Location: `${pathname}/` }).end();
      return;
    }
    const type = TYPES[path.extname(file).toLowerCase()] ?? "application/octet-stream";
    res.writeHead(200, { "Content-Type": type, "Cache-Control": "no-store" });
    fs.createReadStream(file).pipe(res);
  });
}

export function startStaticServer(root, port = 0) {
  return new Promise((resolve, reject) => {
    const server = createStaticServer(root);
    server.on("error", reject);
    server.listen(port, "127.0.0.1", () => {
      const addr = server.address();
      resolve({ server, url: `http://127.0.0.1:${addr.port}` });
    });
  });
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const here = path.dirname(fileURLToPath(import.meta.url));
  const root = path.resolve(here, "../../out");
  const port = Number(process.argv[2] ?? 3000);
  startStaticServer(root, port).then(({ url }) => console.log(`out/ servis ediliyor: ${url}`));
}
