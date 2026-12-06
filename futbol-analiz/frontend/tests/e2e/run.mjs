// Uçtan uca testler (düz Playwright kütüphanesiyle, @playwright/test gerekmez).
// Çalıştırma: npm run test:e2e   (önce `next build` ile out/ üretir)
//
// - out/ küçük bir node http sunucusuyla servis edilir.
// - /api/* ve /snapshot/* istekleri Playwright route interception ile tests/fixtures'tan karşılanır.
// - Masaüstü (1280x800) ve telefon (390x844) ekran görüntüleri test-results/ altına yazılır.
import fs from "node:fs";
import { createRequire } from "node:module";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { fixtures, installApiRoutes, installSnapshotRoutes } from "./mock-api.mjs";
import { startStaticServer } from "./static-server.mjs";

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
const results = [];
async function test(name, fn) {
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
