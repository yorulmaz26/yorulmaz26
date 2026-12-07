// Uçtan uca testler (düz Playwright kütüphanesiyle, @playwright/test gerekmez).
// Çalıştırma: npm run test:e2e   (önce `next build` ile out/ üretir; yalnızca bazı testler: E2E_ONLY=<düzenli ifade>)
//
// - out/ küçük bir node http sunucusuyla servis edilir.
// - /api/* ve /snapshot/* istekleri Playwright route interception ile tests/fixtures'tan karşılanır.
// - Veri güncellemesi testleri: test içinde üretilen tar.gz paketi + manifest, ayrı portta (başka köken,
//   CORS "*") çalışan ikinci bir sunucudan indirilir (raw.githubusercontent.com taklidi; update-server.mjs).
//   Güncelleme senaryosu verilmeyen testlerde otomatik güncelleme kapatılır (dış ağa istek gitmesin).
// - Masaüstü (1280x800) ve telefon (390x844) ekran görüntüleri test-results/ altına yazılır.
import fs from "node:fs";
import { createRequire } from "node:module";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { fixtures, installApiRoutes, installSnapshotRoutes } from "./mock-api.mjs";
import { startStaticServer } from "./static-server.mjs";
import { buildBundle, makeManifest, startUpdateServer } from "./update-server.mjs";

const require = createRequire(import.meta.url);
const here = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(here, "../..");
const OUT_DIR = path.join(ROOT, "out");
const RESULTS = path.join(ROOT, "test-results");

let chromium;
try {
  ({ chromium } = require("playwright"));
} catch {
  console.error("Playwright bulunamadı. `npm i -D playwright` ile kurun ya da önceden kurulu sürümü NODE_PATH ile gösterin.");
  process.exit(2);
}

if (!fs.existsSync(path.join(OUT_DIR, "index.html"))) {
  console.error("out/ yok. Önce `npm run build` çalıştırın (ya da `npm run test:e2e`).");
  process.exit(2);
}
fs.mkdirSync(RESULTS, { recursive: true });

const F = fixtures();
const DESKTOP = { viewport: { width: 1280, height: 800 }, deviceScaleFactor: 1 };
const PHONE = { viewport: { width: 390, height: 844 }, deviceScaleFactor: 1, isMobile: true, hasTouch: true };
const T = 20000;

// ---------------- küçük test çatısı ----------------
// E2E_ONLY=<düzenli ifade> verilirse yalnızca adı eşleşen testler çalışır (ör. E2E_ONLY=IndexedDB).
const ONLY = process.env.E2E_ONLY ? new RegExp(process.env.E2E_ONLY) : null;
const results = [];
async function test(name, fn) {
  if (ONLY && !ONLY.test(name)) return;
  const t0 = Date.now();
  try {
    await fn();
    results.push({ name, ok: true, ms: Date.now() - t0 });
    console.log(`  ✓ ${name} (${Date.now() - t0} ms)`);
  } catch (e) {
    results.push({ name, ok: false, ms: Date.now() - t0, error: e });
    console.log(`  ✕ ${name}\n      ${String(e?.stack ?? e).split("\n").slice(0, 6).join("\n      ")}`);
  }
}
function assert(cond, msg) {
  if (!cond) throw new Error(`Doğrulama başarısız: ${msg}`);
}

async function newContext(browser, opts, scenario = {}) {
  const context = await browser.newContext({ ...opts, locale: "tr-TR", timezoneId: "Europe/Istanbul" });
  if (scenario.dataMode) {
    await context.addInitScript((mode) => {
      try {
        window.localStorage.setItem("dataMode", mode);
      } catch {}
    }, scenario.dataMode);
  }
  // Güncelleme ayarları her sayfa yüklemesinden önce yazılır (yeniden yüklemede de aynı).
  await context.addInitScript((cfg) => {
    try {
      const ls = window.localStorage;
      if (cfg.url) ls.setItem("updateUrl", cfg.url);
      else ls.removeItem("updateUrl");
      if (cfg.auto === false) ls.setItem("updateAuto", "0");
      else ls.removeItem("updateAuto");
      if (cfg.lastCheckAgoH != null) {
        ls.setItem(
          "updateLastCheck",
          JSON.stringify({
            at: new Date(Date.now() - cfg.lastCheckAgoH * 3600 * 1000).toISOString(),
            result: "current",
            message: "Test: önceki denetim kaydı.",
            manual: false,
          }),
        );
      }
    } catch {}
  }, scenario.update ?? { auto: false });
  // Yavaş IndexedDB taklidi (ör. soğuk açılışta Android WebView): test localStorage'a "e2eIdbDelayMs" yazarsa
  // bir sonraki sayfa yüklemesinde uygulamanın "fa-guncelleme" veritabanını İLK açışının başarı bildirimi o kadar
  // geciktirilir. Değer bir kez kullanılıp silinir; diğer açılışlar (testlerin kendi okumaları dahil) etkilenmez.
  await context.addInitScript(() => {
    let ms = 0;
    try {
      ms = Number(window.localStorage.getItem("e2eIdbDelayMs") ?? 0) || 0;
      if (ms) window.localStorage.removeItem("e2eIdbDelayMs");
    } catch {}
    if (!ms || typeof IDBFactory === "undefined") return;
    const realOpen = IDBFactory.prototype.open;
    let used = false;
    IDBFactory.prototype.open = function (name, version) {
      const r = version === undefined ? realOpen.call(this, name) : realOpen.call(this, name, version);
      if (used || name !== "fa-guncelleme") return r;
      used = true;
      let handler = null;
      Object.defineProperty(r, "onsuccess", {
        configurable: true,
        get: () => handler,
        set: (fn) => {
          handler = fn;
        },
      });
      r.addEventListener("success", (ev) => {
        setTimeout(() => {
          if (typeof handler === "function") handler.call(r, ev);
        }, ms);
      });
      return r;
    };
  });
  if (scenario.noSubtle) {
    // Güvensiz (düz http, ör. yerel ağ adresi) bağlam taklidi: Web Crypto yok → saf JavaScript SHA-256 yolu
    await context.addInitScript(() => {
      try {
        Object.defineProperty(Crypto.prototype, "subtle", { get: () => undefined, configurable: true });
      } catch {}
    });
  }
  await installApiRoutes(context, F, scenario);
  await installSnapshotRoutes(context, F, scenario);
  const errors = [];
  context.on("weberror", (err) => errors.push({ type: "pageerror", text: String(err.error()) }));
  const page = await context.newPage();
  page.on("console", (msg) => {
    if (msg.type() === "error") errors.push({ type: "console", text: msg.text(), url: msg.location()?.url ?? "" });
  });
  page.on("pageerror", (err) => errors.push({ type: "pageerror", text: String(err) }));
  return { context, page, errors };
}

function assertNoErrors(errors, allow = []) {
  const bad = errors.filter((e) => !allow.some((re) => re.test(`${e.text} ${e.url ?? ""}`)));
  assert(bad.length === 0, `konsol/sayfa hatası: ${JSON.stringify(bad, null, 1)}`);
}

async function noHorizontalScroll(page, label, width = 390) {
  const info = await page.evaluate((vw) => {
    const de = document.documentElement;
    const offenders = [];
    for (const el of document.querySelectorAll("body *")) {
      const r = el.getBoundingClientRect();
      if (r.width === 0 || r.right <= vw + 0.5) continue;
      offenders.push({ right: Math.round(r.right), el: `${el.tagName.toLowerCase()}.${String(el.className).slice(0, 50)}`, pos: getComputedStyle(el).position });
    }
    offenders.sort((a, b) => b.right - a.right);
    return { sw: de.scrollWidth, bw: document.body.scrollWidth, offenders: offenders.slice(0, 6) };
  }, width);
  assert(
    info.sw <= width && info.bw <= width,
    `${label}: yatay kaydırma var (scrollWidth=${info.sw}, body=${info.bw}) ${JSON.stringify(info.offenders)}`,
  );
}

async function shot(page, name, fullPage = true) {
  // Yapışkan başlık tam sayfa görüntüde ortada çıkmasın diye en üste kaydır
  if (fullPage) await page.evaluate(() => window.scrollTo(0, 0));
  await page.waitForTimeout(150);
  await page.screenshot({ path: path.join(RESULTS, `${name}.png`), fullPage });
}

const text = (page, t) => page.getByText(t, { exact: false }).first();
async function see(page, t, timeout = T) {
  await text(page, t).waitFor({ state: "visible", timeout });
}

// ---------------- testler ----------------
async function main() {
  const { server, url } = await startStaticServer(OUT_DIR, 0);
  const browser = await chromium.launch();
  console.log(`Statik sunucu: ${url}\n`);

  await test("paket: out/ ve public/ içinde anlık görüntü verisi yok", async () => {
    assert(!fs.existsSync(path.join(OUT_DIR, "snapshot")), "out/snapshot bulunmamalı");
    assert(!fs.existsSync(path.join(ROOT, "public", "snapshot")), "public/snapshot bulunmamalı");
    const htmlFiles = fs.readdirSync(OUT_DIR, { recursive: true }).filter((f) => String(f).endsWith(".html"));
    for (const f of htmlFiles) {
      const s = fs.readFileSync(path.join(OUT_DIR, String(f)), "utf8");
      assert(!s.includes("gerçek değildir"), `${f} içinde test verisi izi var`);
    }
  });

  // ---------- Masaüstü gezinti ----------
  await test("masaüstü: ana ekran → maç → iki sekme → doğrulama → örüntüler → veri → ayarlar", async () => {
    const { context, page, errors } = await newContext(browser, DESKTOP);
    try {
      await page.goto(`${url}/`);
      await page.getByRole("heading", { name: "Test Ligi Bir" }).waitFor({ timeout: T });
      await page.locator('[data-testid="match-link"]').first().waitFor({ timeout: T });
      assert((await page.locator('[data-testid="snapshot-banner"]').count()) === 0, "canlı modda anlık görüntü şeridi olmamalı");
      assert(await text(page, "İstatistik").isVisible(), "kapsam rozeti görünmeli");
      // Saat Europe/Istanbul: 16:00Z → 19:00
      await see(page, "19:00");
      await shot(page, "masaustu-01-ana-ekran");

      // Takım filtresi
      // 103 → 9002 (ev) ve 9004 (deplasman); filtre yokken 3 analizli maç (9003 analizsiz, bağlantı değil)
      await page.selectOption("#takim", "103");
      await page.waitForFunction(() => document.querySelectorAll('[data-testid="match-link"]').length === 2, null, { timeout: T });
      assert((await page.locator('a[href="/mac/?id=9001"]').count()) === 0, "takım filtresi 9001'i elemeli");
      await page.selectOption("#takim", "");
      await page.waitForFunction(() => document.querySelectorAll('[data-testid="match-link"]').length === 3, null, { timeout: T });

      // Oynanmış maçlar sekmesi
      await page.getByRole("radio", { name: "Oynanmış maçlar" }).click();
      await page.locator('a[href="/mac/?id=8001"]').waitFor({ timeout: T });
      assert((await page.locator('a[href="/mac/?id=9001"]').count()) === 0, "oynanmış sekmesinde yaklaşan maç olmamalı");
      await shot(page, "masaustu-02-oynanmis-maclar", false);
      await page.getByRole("radio", { name: "Yaklaşan maçlar" }).click();
      await page.locator('a[href="/mac/?id=9001"]').waitFor({ timeout: T });

      // Maç sayfası
      await page.locator('a[href="/mac/?id=9001"]').click();
      await page.locator('[data-testid="comparison-panel"]').waitFor({ timeout: T });
      await see(page, "Olasılık tahminidir; kesin sonuç değildir. Bahis tavsiyesi değildir.");
      await see(page, "Test özet cümlesi");
      await see(page, "Test modu notu");
      await see(page, "Canlı model");
      await see(page, "Belirsizlik (Model A)");
      assert((await page.locator('[data-testid="validation-context"]').count()) === 1, "doğrulama bağlamı gösterilmeli");
      await see(page, "Test KG doğrulama metni.");
      assert((await page.getByRole("tab").count()) === 2, "tam olarak iki model sekmesi olmalı");
      await see(page, "MODEL A: İstatistiksel Analiz");
      await see(page, "MODEL B: İstatistik + Oran Örüntüsü");
      await page.locator('[data-testid="model-a-tab"]').waitFor({ timeout: T });
      await see(page, "Kullanılamayan değişkenler");
      await see(page, "gerçek xG");
      await see(page, "şut tabanlı tahmin (sxG)");
      await see(page, "Dixon-Coles");
      await see(page, "ev avantajı (log)");
      assert((await text(page, "home_advantage_log").count()) === 0, "ham parametre adı görünmemeli");
      await see(page, "%90 aralık");
      await see(page, "Test aralık notu");
      await shot(page, "masaustu-03-mac-model-a");

      await page.getByRole("tab", { name: /MODEL B/ }).click();
      await page.locator('[data-testid="model-b-tab"]').waitFor({ timeout: T });
      await see(page, "Şirket bazında oranlar");
      await see(page, "Oran değişim grafiği");
      await see(page, "Tarihsel benzer maçlar");
      await see(page, "Bulunan ilişkiler");
      await see(page, "Test sapma metni");
      await page.locator('[data-testid="pattern-gamma"]').waitFor({ timeout: T });
      await see(page, "Test örüntü kaynağı notu");
      await see(page, "Doğrulandı (düzeltmesiz holdout)");
      await see(page, "Model B'ye girdi");
      await page.locator('[data-testid="patterns-truncated"]').waitFor({ timeout: T });
      await page.locator('[data-testid="holdout-chance-note"]').waitFor({ timeout: T });
      await see(page, "Test seçim notu.");
      await see(page, "Test küme notu.");
      await see(page, "Test Model B skor matrisi notu");
      await see(page, "Test: Model B için ayrı bir belirsizlik aralığı hesaplanmıyor.");
      await see(page, "Geriye dönük doğrulama bağlamı");
      assert((await page.locator('svg[aria-label*="oran değişimi"]').count()) === 1, "oran grafiği çizilmeli");
      await page.selectOption("#oran-sirket", "B365");
      await see(page, "Test Şirketi 1");
      await shot(page, "masaustu-04-mac-model-b");

      // Kapanış modu: 503 ayrıntısı gösterilmeli
      await page.getByRole("radio", { name: "Kapanış analizi" }).click();
      await see(page, "Test 503 ayrıntısı: kapanış oranı henüz yayımlanmadı.");
      await shot(page, "masaustu-05-kapanis-503", false);
      await page.getByRole("radio", { name: "Erken analiz" }).click();
      await page.locator('[data-testid="comparison-panel"]').waitFor({ timeout: T });

      // Doğrulama
      await page.getByRole("navigation", { name: "Ana menü" }).getByRole("link", { name: "Doğrulama" }).click();
      await see(page, "Geriye dönük test");
      await see(page, "Piyasa referansı");
      await see(page, "Test sonuç cümlesi 1.");
      await see(page, "Holm p");
      assert((await page.locator('svg[aria-label^="Güvenilirlik eğrisi"]').count()) === 1, "kalibrasyon grafiği çizilmeli");
      // Gol pazarları ve kesin skor (Ü1.5/Ü3.5, skor) kartı
      await see(page, "Gol pazarları ve kesin skor");
      await see(page, "Test gol pazarı notu.");
      assert((await page.locator('svg[aria-label="Alt/Üst 1.5 kalibrasyon eğrisi"]').count()) === 1, "gol pazarı kalibrasyon grafiği");
      await page.locator('[data-testid="goal-markets"]').getByRole("radio", { name: "Kesin skor" }).click();
      await see(page, "En olası skor tuttu");
      await see(page, "Tekil skor kalibrasyonu");
      await see(page, "Test hücre notu.");
      await see(page, "aşırı güvenli");
      await see(page, "Lig taban frekansı");
      await shot(page, "masaustu-06-dogrulama");
      await page.getByRole("radio", { name: "Üst 2.5" }).click();
      await see(page, "Metrikler — Erken analiz, Üst 2.5");
      await page.getByRole("radio", { name: "Kapanış analizi" }).click();
      await see(page, "Metrikler — Kapanış analizi, Üst 2.5");

      // Örüntüler
      await page.getByRole("navigation", { name: "Ana menü" }).getByRole("link", { name: "Örüntüler" }).click();
      await see(page, "Çoklu test özeti");
      await see(page, "Test bulgu cümlesi B1.");
      await page.locator('[data-testid="null-check"]').waitFor({ timeout: T });
      await see(page, "kesin sıfır değil");
      await page.locator('[data-testid="holdout-chance"]').waitFor({ timeout: T });
      await see(page, "Test araştırma notu 2.");
      await page.selectOption("#oruntu-durum", "dogrulandi");
      await see(page, "1 örüntü gösteriliyor.");
      await shot(page, "masaustu-07-oruntuler");
      await page.getByRole("radio", { name: "Kapanış oranları" }).click();
      await see(page, "Test bulgu cümlesi B3.");

      // Veri
      await page.getByRole("navigation", { name: "Ana menü" }).getByRole("link", { name: "Veri" }).click();
      await see(page, "Lig kapsamı");
      await see(page, "Değişken erişilebilirliği");
      await see(page, "Test atıf metni (gerçek değildir).");
      await see(page, "Denetlenmedi");
      await shot(page, "masaustu-08-veri");

      // Ayarlar
      await page.getByRole("navigation", { name: "Ana menü" }).getByRole("link", { name: "Ayarlar" }).click();
      await see(page, "Canlı sunucu");
      await page.getByRole("button", { name: "Bağlantıyı test et" }).click();
      await page.locator('[data-testid="connection-ok"]').waitFor({ timeout: T });
      await shot(page, "masaustu-09-ayarlar");

      assertNoErrors(errors, [/mode=closing/]);
    } finally {
      await context.close();
    }
  });

  // ---------- Telefon gezintisi ----------
  await test("telefon (390px): tüm sayfalarda yatay kaydırma yok, alt sekme çubuğu çalışır", async () => {
    const { context, page, errors } = await newContext(browser, PHONE);
    try {
      await page.goto(`${url}/`);
      await page.locator('[data-testid="match-link"]').first().waitFor({ timeout: T });
      await noHorizontalScroll(page, "ana ekran");
      await shot(page, "telefon-01-ana-ekran");

      await page.locator('a[href="/mac/?id=9001"]').click();
      await page.locator('[data-testid="comparison-panel"]').waitFor({ timeout: T });
      await page.locator('[data-testid="model-a-tab"]').waitFor({ timeout: T });
      await page.waitForTimeout(300);
      await noHorizontalScroll(page, "maç / Model A");
      await page.screenshot({ path: path.join(RESULTS, "telefon-02-mac-karsilastirma.png"), fullPage: false });
      await shot(page, "telefon-03-mac-model-a");

      await page.getByRole("tab", { name: /MODEL B/ }).click();
      await page.locator('[data-testid="model-b-tab"]').waitFor({ timeout: T });
      await page.waitForTimeout(300);
      await noHorizontalScroll(page, "maç / Model B");
      await shot(page, "telefon-04-mac-model-b");

      const nav = page.getByRole("navigation", { name: "Alt menü" });
      assert(await nav.isVisible(), "alt sekme çubuğu görünmeli");
      assert(!(await page.getByRole("navigation", { name: "Ana menü" }).isVisible()), "üst menü telefonda gizli olmalı");

      for (const [label, check, file] of [
        ["Doğrulama", "Kalibrasyon (güvenilirlik eğrisi)", "telefon-05-dogrulama"],
        ["Örüntüler", "Çoklu test özeti", "telefon-06-oruntuler"],
        ["Veri", "Lig kapsamı", "telefon-07-veri"],
        ["Ayarlar", "Canlı sunucu", "telefon-08-ayarlar"],
        ["Maçlar", "Yaklaşan maçlar", "telefon-09-maclar-geri"],
      ]) {
        await nav.getByRole("link", { name: label }).click();
        await see(page, check);
        await page.waitForTimeout(300);
        await noHorizontalScroll(page, label);
        if (label !== "Maçlar") await shot(page, file);
      }
      assertNoErrors(errors);
    } finally {
      await context.close();
    }
  });

  // ---------- İsteğe bağlı alanlar silinmiş analiz ----------
  await test("varyant: isteğe bağlı alanlar eksik (similar=null, patterns=[], team_stats yok) → çökmez", async () => {
    for (const opts of [DESKTOP, PHONE]) {
      const { context, page, errors } = await newContext(browser, opts);
      try {
        await page.goto(`${url}/mac/?id=9004`);
        await page.locator('[data-testid="comparison-panel"]').waitFor({ timeout: T });
        await see(page, "Takım istatistiği yok");
        await see(page, "Kullanılamayan değişkenler");
        await page.getByRole("tab", { name: /MODEL B/ }).click();
        await see(page, "Benzer maç verisi yok");
        await see(page, "Örüntü yok");
        await see(page, "Oran geçmişi yok");
        if (opts === PHONE) {
          await noHorizontalScroll(page, "seyrek analiz");
          await shot(page, "telefon-10-seyrek-analiz-model-b");
        }
        assertNoErrors(errors);
      } finally {
        await context.close();
      }
    }
  });

  await test("varyant: model_b = null → model_b_unavailable_reason gösterilir", async () => {
    const { context, page, errors } = await newContext(browser, PHONE);
    try {
      await page.goto(`${url}/mac/?id=9002&sekme=b`);
      await page.locator('[data-testid="model-b-unavailable"]').waitFor({ timeout: T });
      await see(page, "Test nedeni: bu maç için oran verisi yok");
      assert((await page.getByRole("tab").count()) === 2, "iki sekme olmalı");
      await noHorizontalScroll(page, "model_b null");
      await shot(page, "telefon-11-model-b-yok", false);
      assertNoErrors(errors);
    } finally {
      await context.close();
    }
  });

  await test("oynanmış maç: gerçek skor ayrı gösterilir ve maç öncesi notu vardır", async () => {
    const { context, page, errors } = await newContext(browser, DESKTOP);
    try {
      await page.goto(`${url}/mac/?id=8001`);
      await see(page, "Gerçek skor: 2–1");
      await see(page, "maç öncesi bilgiyle üretildi");
      await see(page, "Örneklem dışı (walk-forward)");
      // Kapanış modu: erken → kapanış hareketi kutusu
      await page.goto(`${url}/mac/?id=8001&mod=kapanis&sekme=b`);
      await page.locator('[data-testid="odds-movement"]').waitFor({ timeout: T });
      await see(page, "Erken → kapanış hareketi");
      assertNoErrors(errors);
    } finally {
      await context.close();
    }
  });

  await test("doğrulanmamış lig/mod: Model B uyarısı karşılaştırma panelinde ve sekmede", async () => {
    const { context, page, errors } = await newContext(browser, PHONE);
    try {
      await page.goto(`${url}/mac/?id=8002&sekme=b`);
      await page.locator('[data-testid="model-b-unvalidated"]').waitFor({ timeout: T });
      await page.locator('[data-testid="model-b-validation-warning"]').waitFor({ timeout: T });
      await see(page, "Test: bu lig/mod geriye dönük testte yok.");
      await noHorizontalScroll(page, "doğrulanmamış Model B");
      assertNoErrors(errors);
    } finally {
      await context.close();
    }
  });

  await test("maç listesi: sonuç bekleyen maç rozeti ve analiz durumu bilinmeyen maç", async () => {
    const { context, page, errors } = await newContext(browser, DESKTOP);
    try {
      await page.goto(`${url}/`);
      await page.locator('[data-testid="match-link"]').first().waitFor({ timeout: T });
      await see(page, "Sonuç bekleniyor");
      await page.getByRole("radio", { name: "Oynanmış maçlar" }).click();
      // has_analysis = null → bilinmiyor; bağlantı yine de verilir
      await page.locator('a[href="/mac/?id=8003"]').waitFor({ timeout: T });
      assertNoErrors(errors);
    } finally {
      await context.close();
    }
  });

  // ---------- Anlık görüntü modu ----------
  await test("otomatik mod: canlı API yoksa anlık görüntüye düşer ve şerit gösterilir", async () => {
    const { context, page, errors } = await newContext(browser, PHONE, { apiDown: true });
    try {
      await page.goto(`${url}/`);
      const banner = page.locator('[data-testid="snapshot-banner"]');
      await banner.waitFor({ timeout: T });
      const bt = await banner.innerText();
      assert(/Anlık görüntü verisi — .*tarihli; güncel değildir/.test(bt), `şerit metni: ${bt}`);
      await page.locator('[data-testid="match-link"]').first().waitFor({ timeout: T });
      // Yaklaşan maçlar listesinde oynanmış maç olmamalı (status süzmesi)
      assert((await page.locator('a[href="/mac/?id=8001"]').count()) === 0, "oynanmış maç yaklaşanlarda görünmemeli");
      await shot(page, "telefon-12-anlik-goruntu", false);
      await page.locator('a[href="/mac/?id=9001"]').click();
      await page.locator('[data-testid="comparison-panel"]').waitFor({ timeout: T });
      assert(await banner.isVisible(), "şerit maç sayfasında da görünmeli");
      await page.getByRole("radio", { name: "Kapanış analizi" }).click();
      await see(page, "kapanış analizi yok");
      await noHorizontalScroll(page, "anlık görüntü maç");
      assertNoErrors(errors, [/\/api\//, /9001-closing\.json/]);
    } finally {
      await context.close();
    }
  });

  await test("anlık görüntü modu (ayar): takım filtresi istemci tarafında uygulanır", async () => {
    const { context, page, errors } = await newContext(browser, DESKTOP, { dataMode: "snapshot" });
    try {
      await page.goto(`${url}/?lig=T1&takim=101&durum=oynanmis`);
      await page.locator('[data-testid="snapshot-banner"]').waitFor({ timeout: T });
      await page.locator('a[href="/mac/?id=8001"]').waitFor({ timeout: T });
      assert((await page.locator('a[href="/mac/?id=8002"]').count()) === 0, "takım filtresi 8002'yi elemeli");
      assertNoErrors(errors);
    } finally {
      await context.close();
    }
  });

  await test("veri kaynağı yoksa uydurma veri yerine açık hata gösterilir", async () => {
    const { context, page, errors } = await newContext(browser, DESKTOP, { apiDown: true, snapshotMissing: true });
    try {
      await page.goto(`${url}/`);
      await see(page, "Veri kaynağı bulunamadı");
      await see(page, "Veri kaynağına bağlanılamadı");
      assert((await page.locator('[data-testid="match-link"]').count()) === 0, "maç listelenmemeli");
      assert((await text(page, "Lig verisi yok").count()) === 0, "kaynak yokken 'lig yok' denmemeli");
      await shot(page, "masaustu-10-veri-kaynagi-yok", false);
      assertNoErrors(errors, [/\/api\//, /\/snapshot\//]);
    } finally {
      await context.close();
    }
  });


  // ---------- Veri güncellemesi (indirilen paket) ----------
  const upd = await startUpdateServer();
  const NEW_GEN = "2026-12-07T06:00:00Z";
  const newMeta = { ...F.snapshotMeta, generated_at: NEW_GEN, data_cutoff: "2026-12-06", models_trained_at: "2026-12-07T05:40:00Z" };
  const bundleFiles = {
    "meta.json": newMeta,
    // Görünür fark: T1'in adı değişti
    "leagues.json": F.leagues.map((l) => (l.code === "T1" ? { ...l, name: "Test Ligi Güncel" } : l)),
    "teams/T1.json": F.teamsT1,
    "matches/T1.json": F.matches,
    "backtest.json": F.backtest,
    "research.json": F.research.early,
    "research-closing.json": F.research.closing,
    "data-quality.json": F.dataQuality,
    "analysis/9001.json": F.analysis[9001],
  };
  // ustar `prefix` alanı, pax 'x' path=, pax 'g' ve dizin girdisi de okuyucuda sınanır
  const bundle = buildBundle(bundleFiles, NEW_GEN, { styles: { "teams/T1.json": "prefix", "analysis/9001.json": "pax" } });
  const okManifest = makeManifest(bundle, newMeta);
  const bundleBody = { [bundle.path]: bundle.gz };
  const scenario = (name, extra = {}) => upd.add(name, { manifest: okManifest, files: bundleBody, ...extra });
  const APP_UPDATE = {
    version: "9.9.9",
    url: "https://ornek.invalid/indir/cift-model-futbol-9.9.9.apk",
    page: "https://ornek.invalid/surumler/9.9.9",
    sha256: null,
    published_at: "2026-12-07T06:30:00Z",
  };
  const bundleHits = (name) => upd.hits(name).filter((h) => h === bundle.path).length;
  const idbFileCount = (page) =>
    page.evaluate(
      () =>
        new Promise((resolve) => {
          const r = indexedDB.open("fa-guncelleme");
          r.onsuccess = () => {
            const db = r.result;
            if (!db.objectStoreNames.contains("files")) return resolve(0);
            const c = db.transaction("files").objectStore("files").count();
            c.onsuccess = () => resolve(c.result);
            c.onerror = () => resolve(-1);
          };
          r.onerror = () => resolve(-1);
        }),
    );

  await test("güncelleme: 'Şimdi güncelle' → doğrulanmış paket kurulur, yeni veri görünür ve yeniden yüklemede kalır", async () => {
    const manifestUrl = scenario("elle");
    const { context, page, errors } = await newContext(browser, DESKTOP, { apiDown: true, update: { url: manifestUrl, auto: false } });
    try {
      await page.goto(`${url}/ayarlar/`);
      const card = page.locator('[data-testid="updates-card"]');
      await card.waitFor({ timeout: T });
      await card.locator('[data-testid="update-active-origin"]', { hasText: "Gömülü veri" }).waitFor({ timeout: T });
      assert(upd.hits("elle").length === 0, "otomatik güncelleme kapalıyken istek gitmemeli");
      await card.getByRole("button", { name: "Şimdi güncelle" }).click();
      const notice = page.locator('[data-testid="update-notice"]');
      await notice.waitFor({ timeout: T });
      const nt = await notice.innerText();
      assert(/Veriler güncellendi — son maç: 6 Ara 2026/.test(nt), `bildirim metni: ${nt}`);
      await card.locator('[data-testid="update-result"]').waitFor({ timeout: T });
      await card.locator('[data-testid="update-active-origin"]', { hasText: "İndirilen güncelleme" }).waitFor({ timeout: T });
      await page.locator('[data-testid="active-snapshot-origin"]', { hasText: "İndirilen güncelleme" }).waitFor({ timeout: T });
      const sb = await card.locator('[data-testid="update-server-bundle"]').innerText();
      assert(/KB indirme/.test(sb), `paket boyutu gösterilmeli: ${sb}`);
      const banner = await page.locator('[data-testid="snapshot-banner"]').innerText();
      assert(/indirilen güncelleme/.test(banner) && /Son oynanmış maç: 6 Ara 2026/.test(banner), `şerit metni: ${banner}`);
      await shot(page, "masaustu-11-guncelleme-ayarlar");
      // Bildirim kapatılabilir
      await notice.getByRole("button", { name: "Bildirimi kapat" }).click();
      await notice.waitFor({ state: "detached", timeout: T });

      // Yeni veri ana ekranda; pax adlı analiz dosyası da okunur
      await page.getByRole("navigation", { name: "Ana menü" }).getByRole("link", { name: "Maçlar" }).click();
      await page.getByRole("heading", { name: "Test Ligi Güncel" }).waitFor({ timeout: T });
      await page.locator('a[href="/mac/?id=9001"]').click();
      await page.locator('[data-testid="comparison-panel"]').waitFor({ timeout: T });

      // Yeniden yükleme: veri IndexedDB'den gelir, paket yeniden indirilmez
      await page.goto(`${url}/`);
      await page.getByRole("heading", { name: "Test Ligi Güncel" }).waitFor({ timeout: T });
      await page.reload();
      await page.getByRole("heading", { name: "Test Ligi Güncel" }).waitFor({ timeout: T });
      assert(bundleHits("elle") === 1, `paket bir kez indirilmeli (${bundleHits("elle")})`);
      assert((await idbFileCount(page)) === bundle.files, "IndexedDB'de tam olarak paket dosyaları olmalı");
      await page.goto(`${url}/ayarlar/`);
      await page.locator('[data-testid="active-snapshot-origin"]', { hasText: "İndirilen güncelleme" }).waitFor({ timeout: T });
      assertNoErrors(errors, [/\/api\//]);
    } finally {
      await context.close();
    }
  });

  await test("güncelleme: SHA-256 uyuşmazlığı → hata gösterilir, veri değişmez", async () => {
    const manifestUrl = upd.add("bozuk-ozet", {
      manifest: { ...okManifest, bundle: { ...okManifest.bundle, sha256: "0".repeat(64) } },
      files: bundleBody,
    });
    const { context, page, errors } = await newContext(browser, PHONE, { apiDown: true, update: { url: manifestUrl, auto: false } });
    try {
      await page.goto(`${url}/ayarlar/`);
      const card = page.locator('[data-testid="updates-card"]');
      await card.locator('[data-testid="update-active-origin"]', { hasText: "Gömülü veri" }).waitFor({ timeout: T });
      await card.getByRole("button", { name: "Şimdi güncelle" }).click();
      const err = card.locator('[data-testid="update-error"]');
      await err.waitFor({ timeout: T });
      const et = await err.innerText();
      assert(/SHA-256/.test(et) && /kurulmadı/.test(et), `hata metni: ${et}`);
      assert(bundleHits("bozuk-ozet") === 1, "paket indirilmiş olmalı");
      assert((await page.locator('[data-testid="update-notice"]').count()) === 0, "başarı bildirimi olmamalı");
      await card.locator('[data-testid="update-active-origin"]', { hasText: "Gömülü veri" }).waitFor({ timeout: T });
      assert((await idbFileCount(page)) === 0, "IndexedDB'de dosya kalmamalı");
      await noHorizontalScroll(page, "güncelleme hatası");
      await shot(page, "telefon-13-guncelleme-hatasi");
      // Son denetim sonucu kalıcıdır (yeniden yüklemede uyarı olarak değil, düz metin olarak)
      await page.reload();
      const lm = card.locator('[data-testid="update-last-message"]');
      await lm.waitFor({ timeout: T });
      assert(/SHA-256/.test(await lm.innerText()), "son denetim iletisi SHA-256 hatasını anlatmalı");
      assert((await card.locator('[role="alert"]').count()) === 0, "kalıcı son denetim iletisi uyarı (alert) olmamalı");
      await page.goto(`${url}/`);
      await page.getByRole("heading", { name: "Test Ligi Bir" }).waitFor({ timeout: T });
      assertNoErrors(errors, [/\/api\//]);
    } finally {
      await context.close();
    }
  });

  await test("güncelleme: 'Gömülü veriye dön' indirilen paketi siler ve gömülü veriyi geri getirir", async () => {
    const manifestUrl = scenario("geri-don");
    const { context, page, errors } = await newContext(browser, DESKTOP, { apiDown: true, update: { url: manifestUrl, auto: false } });
    try {
      await page.goto(`${url}/ayarlar/`);
      const card = page.locator('[data-testid="updates-card"]');
      await card.locator('[data-testid="update-active-origin"]', { hasText: "Gömülü veri" }).waitFor({ timeout: T });
      await card.getByRole("button", { name: "Şimdi güncelle" }).click();
      await card.locator('[data-testid="update-active-origin"]', { hasText: "İndirilen güncelleme" }).waitFor({ timeout: T });
      await card.getByRole("button", { name: "Gömülü veriye dön" }).click();
      await card.locator('[data-testid="update-reset-result"]').waitFor({ timeout: T });
      await card.locator('[data-testid="update-active-origin"]', { hasText: "Gömülü veri" }).waitFor({ timeout: T });
      assert((await card.getByRole("button", { name: "Gömülü veriye dön" }).isDisabled()), "silinecek paket kalmamalı");
      assert((await idbFileCount(page)) === 0, "IndexedDB boşalmalı");
      const banner = await page.locator('[data-testid="snapshot-banner"]').innerText();
      assert(/güncel değildir/.test(banner) && !/indirilen/.test(banner), `şerit metni: ${banner}`);
      await page.goto(`${url}/`);
      await page.getByRole("heading", { name: "Test Ligi Bir" }).waitFor({ timeout: T });
      assertNoErrors(errors, [/\/api\//]);
    } finally {
      await context.close();
    }
  });

  await test("güncelleme: min_app_version uygulamadan yeni → uyumsuzluk bildirimi, hiçbir şey kurulmaz", async () => {
    const manifestUrl = scenario("uyumsuz", { manifest: { ...okManifest, min_app_version: "99.0.0" } });
    const { context, page, errors } = await newContext(browser, DESKTOP, { apiDown: true, update: { url: manifestUrl, auto: false } });
    try {
      await page.goto(`${url}/ayarlar/`);
      const card = page.locator('[data-testid="updates-card"]');
      await card.locator('[data-testid="update-active-origin"]', { hasText: "Gömülü veri" }).waitFor({ timeout: T });
      await card.getByRole("button", { name: "Şimdi güncelle" }).click();
      const inc = card.locator('[data-testid="update-incompatible"]');
      await inc.waitFor({ timeout: T });
      assert(/99\.0\.0/.test(await inc.innerText()), "gereken sürüm yazılmalı");
      assert(upd.hits("uyumsuz").includes("manifest.json"), "manifest okunmalı");
      assert(bundleHits("uyumsuz") === 0, "uyumsuz paket indirilmemeli");
      assert((await page.locator('[data-testid="update-notice"]').count()) === 0, "başarı bildirimi olmamalı");
      assert((await idbFileCount(page)) === 0, "IndexedDB boş kalmalı");
      await card.locator('[data-testid="update-active-origin"]', { hasText: "Gömülü veri" }).waitFor({ timeout: T });
      assertNoErrors(errors, [/\/api\//]);
    } finally {
      await context.close();
    }
  });

  await test("güncelleme (otomatik): son denetim 20 saatten eskiyse açılışta sessizce kurulur", async () => {
    const manifestUrl = scenario("otomatik");
    const { context, page, errors } = await newContext(browser, PHONE, { apiDown: true, update: { url: manifestUrl, lastCheckAgoH: 21 } });
    try {
      await page.goto(`${url}/`);
      await page.locator('[data-testid="update-notice"]').waitFor({ timeout: T });
      await page.getByRole("heading", { name: "Test Ligi Güncel" }).waitFor({ timeout: T });
      const banner = await page.locator('[data-testid="snapshot-banner"]').innerText();
      assert(/indirilen güncelleme/.test(banner), `şerit metni: ${banner}`);
      // Next.js'in boş rota duyurucusu (role=alert) dışında metin taşıyan uyarı olmamalı
      const alerts = await page.getByRole("alert").filter({ hasText: /\S/ }).allInnerTexts();
      assert(alerts.length === 0, `otomatik güncellemede uyarı (alert) olmamalı: ${JSON.stringify(alerts)}`);
      const lc = await page.evaluate(() => JSON.parse(window.localStorage.getItem("updateLastCheck") ?? "null"));
      assert(lc?.result === "updated" && lc?.manual === false, `son denetim kaydı: ${JSON.stringify(lc)}`);
      assert(bundleHits("otomatik") === 1, "paket bir kez indirilmeli");
      await noHorizontalScroll(page, "güncelleme bildirimi");
      await shot(page, "telefon-14-otomatik-guncelleme", false);
      assertNoErrors(errors, [/\/api\//]);
    } finally {
      await context.close();
    }
  });

  await test("güncelleme (otomatik): son denetim yeniyse ya da canlı sunucu varsa denetlenmez", async () => {
    const recentUrl = scenario("yeni-denetim");
    {
      const { context, page, errors } = await newContext(browser, DESKTOP, { apiDown: true, update: { url: recentUrl, lastCheckAgoH: 1 } });
      try {
        await page.goto(`${url}/`);
        await page.locator('[data-testid="match-link"]').first().waitFor({ timeout: T });
        await page.waitForTimeout(1200);
        assert(upd.hits("yeni-denetim").length === 0, "20 saat dolmadan denetlenmemeli");
        assertNoErrors(errors, [/\/api\//]);
      } finally {
        await context.close();
      }
    }
    const liveUrlM = scenario("canli");
    {
      const { context, page, errors } = await newContext(browser, DESKTOP, { update: { url: liveUrlM, lastCheckAgoH: 48 } });
      try {
        await page.goto(`${url}/`);
        await page.locator('[data-testid="match-link"]').first().waitFor({ timeout: T });
        await page.waitForTimeout(1200);
        assert(upd.hits("canli").length === 0, "canlı sunucu kullanılırken denetlenmemeli");
        assertNoErrors(errors);
      } finally {
        await context.close();
      }
    }
  });

  await test("güncelleme: manifestte daha yeni APK → bağlantılı uygulama güncellemesi bildirimi", async () => {
    // Veri yeni değil (gömülüyle aynı üretim zamanı): yalnızca APK bildirimi
    const manifestUrl = scenario("apk", {
      manifest: { ...okManifest, generated_at: F.snapshotMeta.generated_at, version: "20261201T093000Z", app: APP_UPDATE },
    });
    const { context, page, errors } = await newContext(browser, PHONE, { apiDown: true, update: { url: manifestUrl, auto: false } });
    try {
      await page.goto(`${url}/ayarlar/`);
      const card = page.locator('[data-testid="updates-card"]');
      await card.locator('[data-testid="update-active-origin"]', { hasText: "Gömülü veri" }).waitFor({ timeout: T });
      await card.getByRole("button", { name: "Şimdi güncelle" }).click();
      const app = card.locator('[data-testid="app-update"]');
      await app.waitFor({ timeout: T });
      assert(/9\.9\.9/.test(await app.innerText()), "yeni sürüm numarası yazılmalı");
      const link = app.getByRole("link", { name: "APK'yı indir" });
      assert((await link.getAttribute("href")) === APP_UPDATE.url, "APK bağlantısı manifestteki adres olmalı");
      assert((await link.getAttribute("target")) === "_blank", "bağlantı yeni pencerede açılmalı");
      assert((await app.getByRole("link", { name: "Sürüm sayfası" }).getAttribute("href")) === APP_UPDATE.page, "sürüm sayfası bağlantısı");
      const res = await card.locator('[data-testid="update-result"]').innerText();
      assert(/Veriler güncel/.test(res), `sonuç: ${res}`);
      assert(bundleHits("apk") === 0, "veri yeni değilken paket indirilmemeli");
      await noHorizontalScroll(page, "APK bildirimi");
      await shot(page, "telefon-15-apk-bildirimi");
      assertNoErrors(errors, [/\/api\//]);
    } finally {
      await context.close();
    }
  });

  await test("güncelleme: gömülü veri yokken ilk açılışta veri indirilir (ilerleme şeritte)", async () => {
    const manifestUrl = scenario("ilk-acilis", { slowMs: 250 });
    const { context, page, errors } = await newContext(browser, PHONE, {
      apiDown: true,
      snapshotMissing: true,
      update: { url: manifestUrl },
    });
    try {
      await page.goto(`${url}/`);
      const strip = page.locator('[data-testid="update-progress-strip"]');
      await strip.waitFor({ timeout: T });
      await page.waitForFunction(
        () => {
          const el = document.querySelector('[data-testid="update-progress-strip"]');
          return !!el && /Veriler indiriliyor… %\d+/.test(el.textContent ?? "") && !!el.querySelector('[role="progressbar"][aria-valuenow]');
        },
        null,
        { timeout: T },
      );
      assert((await text(page, "Veri kaynağına bağlanılamadı").count()) === 0, "indirme sürerken hata yerine yükleniyor gösterilmeli");
      await noHorizontalScroll(page, "indirme şeridi");
      await shot(page, "telefon-16-ilk-acilis-indirme", false);
      await page.locator('[data-testid="match-link"]').first().waitFor({ timeout: T });
      const banner = await page.locator('[data-testid="snapshot-banner"]').innerText();
      assert(/indirilen güncelleme/.test(banner), `şerit metni: ${banner}`);
      await page.locator('[data-testid="update-notice"]').waitFor({ timeout: T });
      assert(bundleHits("ilk-acilis") === 1, "paket bir kez indirilmeli");
      assertNoErrors(errors, [/\/api\//, /\/snapshot\//]);
    } finally {
      await context.close();
    }
  });

  await test("güncelleme: gömülü veri indirilenden yeniyse gömülü kullanılır, eski paket denetimde silinir", async () => {
    const manifestUrl = scenario("gomulu-yeni");
    const sc = { apiDown: true, update: { url: manifestUrl, auto: false } };
    const { context, page, errors } = await newContext(browser, DESKTOP, sc);
    try {
      await page.goto(`${url}/ayarlar/`);
      const card = page.locator('[data-testid="updates-card"]');
      await card.locator('[data-testid="update-active-origin"]', { hasText: "Gömülü veri" }).waitFor({ timeout: T });
      await card.getByRole("button", { name: "Şimdi güncelle" }).click();
      await card.locator('[data-testid="update-active-origin"]', { hasText: "İndirilen güncelleme" }).waitFor({ timeout: T });
      assert((await idbFileCount(page)) === bundle.files, "paket kurulmalı");
      // Uygulama güncellendi: yeni APK'daki gömülü veri indirilen paketten yeni
      sc.snapshotMeta = { ...F.snapshotMeta, generated_at: "2026-12-08T06:00:00Z", data_cutoff: "2026-12-07" };
      await page.reload();
      await card.locator('[data-testid="update-active-origin"]', { hasText: "Gömülü veri" }).waitFor({ timeout: T });
      await see(page, "kullanılmıyor (gömülü veri daha yeni ya da eşit)");
      const banner = await page.locator('[data-testid="snapshot-banner"]').innerText();
      assert(/güncel değildir/.test(banner) && !/indirilen/.test(banner), `şerit metni: ${banner}`);
      // Sunucudaki paket (12-07) gömülüden (12-08) eski: indirilmez, kullanılmayan eski paket silinir
      await card.getByRole("button", { name: "Şimdi güncelle" }).click();
      const res = card.locator('[data-testid="update-result"]');
      await res.waitFor({ timeout: T });
      assert(/Veriler güncel/.test(await res.innerText()), `sonuç: ${await res.innerText()}`);
      assert(bundleHits("gomulu-yeni") === 1, `paket yeniden indirilmemeli (${bundleHits("gomulu-yeni")})`);
      assert((await idbFileCount(page)) === 0, "kullanılmayan eski paket silinmeli");
      assert(await card.getByRole("button", { name: "Gömülü veriye dön" }).isDisabled(), "silinecek paket kalmamalı");
      await page.goto(`${url}/`);
      await page.getByRole("heading", { name: "Test Ligi Bir" }).waitFor({ timeout: T });
      assertNoErrors(errors, [/\/api\//]);
    } finally {
      await context.close();
    }
  });

  await test("güncelleme: Web Crypto yokken (güvensiz http bağlamı) saf JavaScript SHA-256 ile doğrulanıp kurulur", async () => {
    const manifestUrl = scenario("js-ozet");
    const badUrl = upd.add("js-ozet-bozuk", {
      manifest: { ...okManifest, bundle: { ...okManifest.bundle, sha256: "f".repeat(64) } },
      files: bundleBody,
    });
    const { context, page, errors } = await newContext(browser, PHONE, { apiDown: true, noSubtle: true, update: { url: badUrl, auto: false } });
    try {
      await page.goto(`${url}/ayarlar/`);
      assert((await page.evaluate(() => typeof globalThis.crypto?.subtle)) === "undefined", "crypto.subtle gizlenmeli");
      const card = page.locator('[data-testid="updates-card"]');
      await card.locator('[data-testid="update-active-origin"]', { hasText: "Gömülü veri" }).waitFor({ timeout: T });
      // Önce bozuk özet: yedek yol da uyuşmazlığı yakalamalı
      await card.getByRole("button", { name: "Şimdi güncelle" }).click();
      const err = card.locator('[data-testid="update-error"]');
      await err.waitFor({ timeout: T });
      assert(/SHA-256/.test(await err.innerText()), `hata metni: ${await err.innerText()}`);
      assert((await idbFileCount(page)) === 0, "bozuk özetli paket kurulmamalı");
      // Sonra doğru özet (adres Ayarlar > Gelişmiş alanından değiştirilir): saf JS özeti Node'unkiyle aynı olmalı
      await card.getByText("Gelişmiş: güncelleme adresi").click();
      await card.getByLabel("Manifest adresi").fill(manifestUrl);
      await card.getByRole("button", { name: "Adresi kaydet" }).click();
      await see(page, "Güncelleme adresi kaydedildi");
      await card.getByRole("button", { name: "Şimdi güncelle" }).click();
      await card.locator('[data-testid="update-active-origin"]', { hasText: "İndirilen güncelleme" }).waitFor({ timeout: T });
      assert((await idbFileCount(page)) === bundle.files, "paket kurulmalı");
      assertNoErrors(errors, [/\/api\//]);
    } finally {
      await context.close();
    }
  });

  await test("güncelleme: bir sekmede kurulan paket açık diğer sekmede de kullanılır (yeniden yüklemeden)", async () => {
    const manifestUrl = scenario("iki-sekme");
    const { context, page, errors } = await newContext(browser, DESKTOP, { apiDown: true, update: { url: manifestUrl, auto: false } });
    try {
      await page.goto(`${url}/`);
      await page.getByRole("heading", { name: "Test Ligi Bir" }).waitFor({ timeout: T });
      const other = await context.newPage();
      other.on("pageerror", (err) => errors.push({ type: "pageerror", text: String(err) }));
      await other.goto(`${url}/ayarlar/`);
      const card = other.locator('[data-testid="updates-card"]');
      await card.locator('[data-testid="update-active-origin"]', { hasText: "Gömülü veri" }).waitFor({ timeout: T });
      await card.getByRole("button", { name: "Şimdi güncelle" }).click();
      await card.locator('[data-testid="update-active-origin"]', { hasText: "İndirilen güncelleme" }).waitFor({ timeout: T });
      // İlk sekme duyuruyu alıp veri kaynağını yeniden çözmeli
      await page.getByRole("heading", { name: "Test Ligi Güncel" }).waitFor({ timeout: T });
      const banner = await page.locator('[data-testid="snapshot-banner"]').innerText();
      assert(/indirilen güncelleme/.test(banner), `şerit metni: ${banner}`);
      await page.locator('a[href="/mac/?id=9001"]').click();
      await page.locator('[data-testid="comparison-panel"]').waitFor({ timeout: T });
      assertNoErrors(errors, [/\/api\//]);
    } finally {
      await context.close();
    }
  });

  // ---------- Açılışta IndexedDB geç yanıt verirse (resolveSnapshot 5 sn bekler) ----------
  /** Bir sonraki sayfa yüklemesinde uygulamanın IndexedDB'yi ilk açışını `ms` geciktir (newContext'teki betik). */
  const delayNextIdbOpen = (page, ms) => page.evaluate((v) => window.localStorage.setItem("e2eIdbDelayMs", String(v)), ms);
  /** Sayfaya işaret koyar; işaret duruyorsa sayfa arada yeniden yüklenmemiştir. */
  const markDocument = (page) => page.evaluate(() => {
    window.__e2eAyniBelge = true;
  });
  const sameDocument = (page) => page.evaluate(() => window.__e2eAyniBelge === true);
  const manifestHits = (name) => upd.hits(name).filter((h) => h === "manifest.json").length;

  await test("güncelleme: açılışta IndexedDB geç yanıt verirse (gömülü veri eski) yeniden yüklemeden indirilen pakete geçilir", async () => {
    const manifestUrl = scenario("yavas-idb");
    const { context, page, errors } = await newContext(browser, DESKTOP, { apiDown: true, update: { url: manifestUrl, auto: false } });
    try {
      await page.goto(`${url}/ayarlar/`);
      const card = page.locator('[data-testid="updates-card"]');
      await card.locator('[data-testid="update-active-origin"]', { hasText: "Gömülü veri" }).waitFor({ timeout: T });
      await card.getByRole("button", { name: "Şimdi güncelle" }).click();
      await card.locator('[data-testid="update-active-origin"]', { hasText: "İndirilen güncelleme" }).waitFor({ timeout: T });
      // Sonraki açılışta IndexedDB 8 sn geç yanıt verir: resolveSnapshot 5 sn sonra gömülü (eski) veriye düşer
      // (gömülü veri varken yinelemez). Otomatik güncelleme kapalı: denetim yok, geçişi uzlaştırma yapmalı.
      await delayNextIdbOpen(page, 8000);
      await page.goto(`${url}/`);
      await markDocument(page);
      await page.getByRole("heading", { name: "Test Ligi Bir" }).waitFor({ timeout: T });
      const before = await page.locator('[data-testid="snapshot-banner"]').innerText();
      assert(/güncel değildir/.test(before), `önce gömülü veri gösterilmeli: ${before}`);
      await page.getByRole("heading", { name: "Test Ligi Güncel" }).waitFor({ timeout: T });
      assert(await sameDocument(page), "geçiş sayfa yeniden yüklenmeden olmalı");
      const banner = await page.locator('[data-testid="snapshot-banner"]').innerText();
      assert(/indirilen güncelleme/.test(banner), `şerit metni: ${banner}`);
      await page.locator('a[href="/mac/?id=9001"]').click();
      await page.locator('[data-testid="comparison-panel"]').waitFor({ timeout: T });
      assert(manifestHits("yavas-idb") === 1, `otomatik güncelleme kapalıyken yeni denetim yapılmamalı (${manifestHits("yavas-idb")})`);
      assert(bundleHits("yavas-idb") === 1, `paket yeniden indirilmemeli (${bundleHits("yavas-idb")})`);
      assertNoErrors(errors, [/\/api\//]);
    } finally {
      await context.close();
    }
  });

  await test("güncelleme: gömülü veri yokken IndexedDB geç yanıt verirse 'Veriler güncel' denetiminden sonra veri yeniden yüklemeden gelir", async () => {
    const manifestUrl = scenario("yavas-idb-gomulusuz");
    const { context, page, errors } = await newContext(browser, PHONE, {
      apiDown: true,
      snapshotMissing: true,
      update: { url: manifestUrl },
    });
    try {
      // CI APK'sı gibi: ilk açılışta veri indirilir
      await page.goto(`${url}/`);
      await page.locator('[data-testid="update-notice"]').waitFor({ timeout: T });
      await page.locator('[data-testid="match-link"]').first().waitFor({ timeout: T });
      // Gömülü veri yokken resolveSnapshot IndexedDB'yi iki kez 5'er sn bekler; 13 sn gecikmede "veri yok"a düşer.
      // IndexedDB yanıt verince otomatik denetim (hiç veri yok → hemen) sunucuda daha yeni paket bulamaz
      // ("Veriler güncel"); kurulu paket yine de yeniden çözmeyle kullanılmalı.
      await delayNextIdbOpen(page, 13000);
      await page.reload();
      await markDocument(page);
      await see(page, "Veri kaynağı bulunamadı");
      await page.locator('[data-testid="match-link"]').first().waitFor({ timeout: T });
      assert(await sameDocument(page), "veri sayfa yeniden yüklenmeden gelmeli");
      const banner = await page.locator('[data-testid="snapshot-banner"]').innerText();
      assert(/indirilen güncelleme/.test(banner), `şerit metni: ${banner}`);
      await page.waitForFunction(
        () => JSON.parse(window.localStorage.getItem("updateLastCheck") ?? "null")?.result === "current",
        null,
        { timeout: T },
      );
      assert(manifestHits("yavas-idb-gomulusuz") === 2, `ikinci açılışta bir denetim olmalı (${manifestHits("yavas-idb-gomulusuz")})`);
      assert(bundleHits("yavas-idb-gomulusuz") === 1, `paket yeniden indirilmemeli (${bundleHits("yavas-idb-gomulusuz")})`);
      assert((await page.locator('[data-testid="update-notice"]').count()) === 0, "yeni kurulum bildirimi olmamalı");
      assertNoErrors(errors, [/\/api\//, /\/snapshot\//]);
    } finally {
      await context.close();
    }
  });

  await test("güncelleme: gömülü veri yokken IndexedDB 5–10 sn geç yanıt verirse 'veri yok' gösterilmeden indirilen paket kullanılır", async () => {
    const manifestUrl = scenario("yavas-idb-yineleme");
    const { context, page, errors } = await newContext(browser, DESKTOP, {
      apiDown: true,
      snapshotMissing: true,
      update: { url: manifestUrl },
    });
    try {
      await page.goto(`${url}/`);
      await page.locator('[data-testid="update-notice"]').waitFor({ timeout: T });
      await page.locator('[data-testid="match-link"]').first().waitFor({ timeout: T });
      // Sayfa boyunca "veri yok" uyarısının bir an bile görünüp görünmediği kaydedilir (yeniden yüklemede de).
      await page.addInitScript(() => {
        const id = setInterval(() => {
          if ((document.body?.innerText ?? "").includes("Veri kaynağı bulunamadı")) window.__e2eVeriYokGoruldu = true;
        }, 50);
        window.addEventListener("pagehide", () => clearInterval(id));
      });
      // IndexedDB 7,5 sn geç yanıt verir: ilk 5 sn'lik bekleme dolar, gömülü veri olmadığından resolveSnapshot depoyu
      // bir kez daha bekler ve indirilen paketi doğrudan seçer. Yineleme olmasaydı 5 sn'de "Veri kaynağı bulunamadı"
      // görünür, ardından "hiç veri yok" denetimi yapılırdı.
      await delayNextIdbOpen(page, 7500);
      await page.reload();
      await page.locator('[data-testid="match-link"]').first().waitFor({ timeout: T });
      const banner = await page.locator('[data-testid="snapshot-banner"]').innerText();
      assert(/indirilen güncelleme/.test(banner), `şerit metni: ${banner}`);
      assert(!(await page.evaluate(() => window.__e2eVeriYokGoruldu === true)), "arada 'veri yok' uyarısı görünmemeli");
      assert(manifestHits("yavas-idb-yineleme") === 1, `ikinci açılışta denetim olmamalı (${manifestHits("yavas-idb-yineleme")})`);
      assert(bundleHits("yavas-idb-yineleme") === 1, `paket yeniden indirilmemeli (${bundleHits("yavas-idb-yineleme")})`);
      assertNoErrors(errors, [/\/api\//, /\/snapshot\//]);
    } finally {
      await context.close();
    }
  });

  await test("güncelleme: denetim kullanılan indirilen paketi silerse (gömülü veri daha yeni) sayfa yeniden yüklemeden gömülüye geçer", async () => {
    const manifestUrl = scenario("gomulu-yeni-acik");
    const sc = { apiDown: true, update: { url: manifestUrl, auto: false } };
    const { context, page, errors } = await newContext(browser, DESKTOP, sc);
    try {
      await page.goto(`${url}/ayarlar/`);
      const card = page.locator('[data-testid="updates-card"]');
      await card.locator('[data-testid="update-active-origin"]', { hasText: "Gömülü veri" }).waitFor({ timeout: T });
      await card.getByRole("button", { name: "Şimdi güncelle" }).click();
      await card.locator('[data-testid="update-active-origin"]', { hasText: "İndirilen güncelleme" }).waitFor({ timeout: T });
      // Açılışta gömülü anlık görüntü okunamadı (geçici hata) → indirilen paket seçilir
      sc.snapshotMissing = true;
      await page.reload();
      await card.locator('[data-testid="update-active-origin"]', { hasText: "İndirilen güncelleme" }).waitFor({ timeout: T });
      // Gömülü veri yeniden okunabilir ve (yeni APK gibi) indirilen paketten yeni: denetim paketi siler
      sc.snapshotMissing = false;
      sc.snapshotMeta = { ...F.snapshotMeta, generated_at: "2026-12-08T06:00:00Z", data_cutoff: "2026-12-07" };
      await markDocument(page);
      await card.getByRole("button", { name: "Şimdi güncelle" }).click();
      const res = card.locator('[data-testid="update-result"]');
      await res.waitFor({ timeout: T });
      assert(/Veriler güncel/.test(await res.innerText()), `sonuç: ${await res.innerText()}`);
      assert((await idbFileCount(page)) === 0, "kullanılmayan eski paket silinmeli");
      // Silinen yuvadan okumaya devam edilmemeli: veri kaynağı yeniden çözülür → gömülü
      await card.locator('[data-testid="update-active-origin"]', { hasText: "Gömülü veri" }).waitFor({ timeout: T });
      const banner = await page.locator('[data-testid="snapshot-banner"]').innerText();
      assert(/güncel değildir/.test(banner) && !/indirilen/.test(banner), `şerit metni: ${banner}`);
      await page.getByRole("navigation", { name: "Ana menü" }).getByRole("link", { name: "Maçlar" }).click();
      await page.getByRole("heading", { name: "Test Ligi Bir" }).waitFor({ timeout: T });
      await page.locator('a[href="/mac/?id=9001"]').click();
      await page.locator('[data-testid="comparison-panel"]').waitFor({ timeout: T });
      assert(await sameDocument(page), "geçiş sayfa yeniden yüklenmeden olmalı");
      assert(bundleHits("gomulu-yeni-acik") === 1, `paket yeniden indirilmemeli (${bundleHits("gomulu-yeni-acik")})`);
      assertNoErrors(errors, [/\/api\//, /\/snapshot\//]);
    } finally {
      await context.close();
    }
  });

  upd.server.close();

  await browser.close();
  server.close();

  const failed = results.filter((r) => !r.ok);
  console.log(`\n${results.length - failed.length}/${results.length} test geçti. Ekran görüntüleri: ${RESULTS}`);
  process.exit(failed.length ? 1 : 0);
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
