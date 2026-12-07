// Playwright route interception: /api/* ve /snapshot/* isteklerini tests/fixtures ile karşılar.
// Fixture'lar YALNIZCA testlerde kullanılır; uygulama paketine (out/) girmez.
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const FIX = path.resolve(here, "../fixtures");

function load(name) {
  const raw = JSON.parse(fs.readFileSync(path.join(FIX, name), "utf8"));
  // Dizi yanıtları {_note, _body: [...]} biçiminde saklanır
  return raw && typeof raw === "object" && "_body" in raw ? raw._body : raw;
}

const clone = (x) => JSON.parse(JSON.stringify(x));

export function fixtures() {
  const analysis = load("analysis-9001.json");
  const matches = load("matches-T1.json");
  const byId = (id) => matches.find((m) => m.id === id);

  // Varyant 1: Model B yok (oran yok)
  const noB = clone(analysis);
  noB.match = byId(9002);
  noB.model_b = null;
  noB.model_b_unavailable_reason = "Test nedeni: bu maç için oran verisi yok (model_b_unavailable_reason).";
  noB.comparison = { diff: null, markets_diff: null, max_abs_diff: null, agreement: null, summary: "Model B bu maç için hesaplanamadı (oran verisi yok)." };

  // Varyant 2: isteğe bağlı alanlar silinmiş
  const sparse = clone(analysis);
  sparse.match = byId(9004);
  for (const k of ["team_stats", "h2h", "style_matchup", "features_used", "unavailable", "components", "stacking", "uncertainty", "top_scores", "score_matrix", "markets", "expected_goals"]) {
    delete sparse.model_a[k];
  }
  sparse.model_b.similar = null;
  sparse.model_b.patterns = [];
  for (const k of ["odds_history", "market", "cluster", "explanation", "sources", "combiner", "top_scores", "score_matrix", "markets", "expected_goals"]) {
    delete sparse.model_b[k];
  }
  delete sparse.comparison;
  delete sparse.data_quality;
  delete sparse.mode_note;
  delete sparse.disclaimer;

  // Oynanmış maç: analiz maç öncesi bilgiyle; skor yalnızca karşılaştırma için
  const played = clone(analysis);
  played.match = byId(8001);
  played.analysis_basis = "walk_forward_oos";

  // Oynanmış maç, kapanış modu: erken → kapanış hareketi dolu
  const playedClosing = clone(played);
  playedClosing.analysis_mode = "closing";
  playedClosing.model_b.market.phase = "closing";
  playedClosing.model_b.market.early_consensus = { probs: { home: 0.48, draw: 0.27, away: 0.25 }, bookmaker: "AVG", method: "shin" };
  playedClosing.model_b.market.movement = {
    bookmaker: "AVG",
    probs_change: { home: -0.02, draw: 0.01, away: 0.01 },
    magnitude: 0.02,
    sharp: false,
  };

  // Geriye dönük doğrulanmamış lig/mod: uyarı gösterilmeli
  const unvalidated = clone(analysis);
  unvalidated.match = byId(8002);
  unvalidated.analysis_basis = "walk_forward_oos";
  unvalidated.model_b.validation = {
    ...unvalidated.model_b.validation,
    evaluated: false,
    reason: "Test: bu lig/mod geriye dönük testte yok.",
    league_kind: "extra",
  };
  unvalidated.model_b.combiner.coverage = "dogrulanmamis";

  return {
    meta: load("meta.json"),
    snapshotMeta: load("snapshot-meta.json"),
    leagues: load("leagues.json"),
    teamsT1: load("teams-T1.json"),
    matches,
    analysis: { 9001: analysis, 9002: noB, 9004: sparse, 8001: played, 8002: unvalidated },
    analysisClosing: { 8001: playedClosing },
    backtest: load("backtest.json"),
    research: { early: load("research.json"), closing: load("research-closing.json") },
    dataQuality: load("data-quality.json"),
  };
}

function json(route, status, body) {
  return route.fulfill({
    status,
    contentType: "application/json; charset=utf-8",
    headers: { "Access-Control-Allow-Origin": "*" },
    body: JSON.stringify(body),
  });
}

function filterMatches(all, { status, teamId, limit }) {
  const played = status === "played";
  const list = all
    .filter((m) => (played ? m.status === "played" : m.status !== "played"))
    .filter((m) => teamId == null || m.home.id === teamId || m.away.id === teamId)
    .sort((a, b) => (`${a.date}${a.kickoff_utc ?? "~"}` < `${b.date}${b.kickoff_utc ?? "~"}` ? -1 : 1));
  if (played) list.reverse();
  return list.slice(0, limit ?? 50);
}

/** Canlı API taklidi. scenario.apiDown=true ise bağlantı reddedilir. */
export async function installApiRoutes(context, F, scenario = {}) {
  await context.route(/\/api\//, async (route) => {
    if (scenario.apiDown) return route.abort("connectionrefused");
    const url = new URL(route.request().url());
    const p = url.pathname;
    if (p === "/api/meta") return json(route, 200, F.meta);
    if (p === "/api/leagues") return json(route, 200, F.leagues);
    let m = /^\/api\/leagues\/([^/]+)\/teams$/.exec(p);
    if (m) return m[1] === "T1" ? json(route, 200, F.teamsT1) : json(route, 200, []);
    if (p === "/api/matches") {
      if (url.searchParams.get("league") !== "T1") return json(route, 200, []);
      const team = url.searchParams.get("team_id");
      return json(
        route,
        200,
        filterMatches(F.matches, {
          status: url.searchParams.get("status") ?? "upcoming",
          teamId: team ? Number(team) : null,
          limit: Number(url.searchParams.get("limit") ?? 50),
        }),
      );
    }
    m = /^\/api\/matches\/(\d+)\/analysis$/.exec(p);
    if (m) {
      const mode = url.searchParams.get("mode") ?? "early";
      if (mode === "closing") {
        const c = F.analysisClosing[m[1]];
        if (c) return json(route, 200, c);
        return json(route, 503, { detail: "Test 503 ayrıntısı: kapanış oranı henüz yayımlanmadı." });
      }
      const a = F.analysis[m[1]];
      return a ? json(route, 200, a) : json(route, 404, { detail: "Maç bulunamadı" });
    }
    if (p === "/api/backtest/summary") return json(route, 200, F.backtest);
    if (p === "/api/research/summary") {
      return json(route, 200, url.searchParams.get("mode") === "closing" ? F.research.closing : F.research.early);
    }
    if (p === "/api/data-quality") return json(route, 200, F.dataQuality);
    return json(route, 404, { detail: "Not Found" });
  });
}

/**
 * Statik anlık görüntü taklidi (docs/API.md §9). scenario.snapshotMissing=true ise hepsi 404.
 * scenario.snapshotMeta verilirse gömülü meta.json yerine o döner (istek anında okunur: test sırasında değiştirilebilir).
 */
export async function installSnapshotRoutes(context, F, scenario = {}) {
  await context.route(/\/snapshot\//, async (route) => {
    if (scenario.snapshotMissing) return route.fulfill({ status: 404, contentType: "text/html", body: "<!doctype html><title>404</title>" });
    const p = new URL(route.request().url()).pathname.replace(/^.*\/snapshot\//, "");
    const map = {
      "meta.json": scenario.snapshotMeta ?? F.snapshotMeta,
      "leagues.json": F.leagues,
      "teams/T1.json": F.teamsT1,
      "matches/T1.json": F.matches,
      "backtest.json": F.backtest,
      "research.json": F.research.early,
      "research-closing.json": F.research.closing,
      "data-quality.json": F.dataQuality,
      "analysis/9001.json": F.analysis[9001],
    };
    if (p in map) return json(route, 200, map[p]);
    return route.fulfill({ status: 404, contentType: "text/html", body: "<!doctype html><title>404</title>" });
  });
}
