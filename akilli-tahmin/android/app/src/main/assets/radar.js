/* Son 15 Dakika Radarı — telefonda çalışan MODEL A pencere hesabı ve canlı veri yardımcıları.
 *
 * Python karşılığı: akilli_tahmin/radar/window_radar.py ve live_goal_radar.py (aynı formüller):
 *   λ_pencere = (λ_ev·k_ev + λ_dep·k_dep) · yarı_payı · pencere_payı · kalan_oran
 *   p_A = 1 − (1 + λ_pencere/(κ + E))^(−(κ + G))   (gama–Poisson; G: şimdiye kadarki gol, E: beklenen)
 * Eşiğe ulaşma şansı (istek kapısı): pencere başına kadarki gol sayısı negatif binom dağılır.
 * Tarayıcıda window.Radar, Node'da module.exports olarak kullanılır (testler Python ile karşılaştırır).
 */
(function (root) {
  'use strict';

  function remainingShare(minute, ht) {
    var m = Math.min(Math.max(Number(minute), 0), 90);
    var first = ht * Math.max(0, 45 - m) / 45;
    var second = (1 - ht) * Math.min(45, 90 - Math.max(m, 45)) / 45;
    return first + second;
  }

  function windowLength(w) {
    return (w.end - w.start) + w.stoppage;
  }

  /** {lam, remaining}: değerlendirme anından devre sonuna kadar beklenen gol ve kalan dakika. */
  function windowIntensity(lh, la, ht, w, minute, homeRed, awayRed, model) {
    var half = w.code === 'H1' ? ht : 1 - ht;
    var t = Math.max(Number(minute), w.start);
    var len = windowLength(w);
    var remaining = Math.min(Math.max(w.end + w.stoppage - t, 0), len);
    var base = half * w.share_of_half * (remaining / len);
    var own = model.red_card_own, opp = model.red_card_opponent;
    var hr = homeRed | 0, ar = awayRed | 0;
    var lamH = lh * base * Math.pow(own, hr) * Math.pow(opp, ar);
    var lamA = la * base * Math.pow(own, ar) * Math.pow(opp, hr);
    return { lam: lamH + lamA, remaining: remaining };
  }

  function expectedBefore(total, ht, minute) {
    return total * (1 - remainingShare(Math.min(Number(minute), 90), ht));
  }

  function noGoal(lam, k, g, e) {
    lam = Math.max(lam, 0);
    return Math.pow(1 + lam / (k + Math.max(e, 0)), -(k + Math.max(g, 0)));
  }

  /** Canlı MODEL A pencere olasılığı. state: {minute, extra, homeGoals, awayGoals, homeRed, awayRed}. */
  function liveProbability(rd, w, state, model) {
    var minute = Number(state.minute || 0) + Number(state.extra || 0);
    var wi = windowIntensity(rd.lam_home, rd.lam_away, rd.ht_share, w, minute, state.homeRed, state.awayRed, model);
    var goals = (state.homeGoals | 0) + (state.awayGoals | 0);
    var e = expectedBefore(rd.lam_home + rd.lam_away, rd.ht_share, Math.min(minute, w.end));
    return { p: 1 - noGoal(wi.lam, model.dispersion, goals, e), remaining: wi.remaining };
  }

  function prematchProbability(rd, w, model) {
    var wi = windowIntensity(rd.lam_home, rd.lam_away, rd.ht_share, w, w.start, 0, 0, model);
    return 1 - noGoal(wi.lam, model.dispersion, 0, 0);
  }

  // Lanczos yaklaşımıyla log Γ(x) (x > 0).
  var LG = [676.5203681218851, -1259.1392167224028, 771.32342877765313, -176.61502916214059,
    12.507343278686905, -0.13857109526572012, 9.9843695780195716e-6, 1.5056327351493116e-7];
  function lgamma(x) {
    if (x < 0.5) return Math.log(Math.PI / Math.abs(Math.sin(Math.PI * x))) - lgamma(1 - x);
    x -= 1;
    var a = 0.99999999999980993;
    var t = x + 7.5;
    for (var i = 0; i < 8; i++) a += LG[i] / (x + i + 1);
    return 0.5 * Math.log(2 * Math.PI) + (x + 0.5) * Math.log(t) - t + Math.log(a);
  }

  /** İstek kapısı: pencere başında canlı olasılığın eşiğe (≥) ulaşma olasılığı. */
  function reachProbability(rd, w, threshold, model) {
    var wi = windowIntensity(rd.lam_home, rd.lam_away, rd.ht_share, w, w.start, 0, 0, model);
    var e = expectedBefore(rd.lam_home + rd.lam_away, rd.ht_share, w.start);
    var k = model.dispersion;
    var gStar = -1;
    for (var g = 0; g <= 40; g++) {
      if (1 - noGoal(wi.lam, k, g, e) >= threshold) { gStar = g; break; }
    }
    if (gStar < 0) return 0;
    if (gStar === 0) return 1;
    var logQ = Math.log(k / (k + e)), logR = e > 0 ? Math.log(e / (k + e)) : -Infinity;
    var below = 0;
    for (var j = 0; j < gStar; j++) {
      below += Math.exp(lgamma(k + j) - lgamma(k) - lgamma(j + 1) + k * logQ + j * logR);
    }
    return Math.min(Math.max(1 - below, 0), 1);
  }

  // ───────────── takım adı eşleştirme (Python: window_radar.normalize_team / team_similarity) ─────────────
  var STOP = ['fc', 'sk', 'fk', 'ac', 'as', 'cf', 'sc', 'afc', 'cd', 'ud', 'rc', 'club', 'sv', 'vfb', 'vfl', 'tsg',
    'ss', 'us', 'ssc', 'kv', 'krc', 'bk', 'if', 'aik', 'sl', 'jk', '1', 'de', 'the', 'and'];
  var ALIASES = {
    'buyuksehyr': 'basaksehir', 'man united': 'manchester united', 'man city': 'manchester city',
    'nott m forest': 'nottingham forest', 'ath madrid': 'atletico madrid', 'ath bilbao': 'athletic bilbao',
    'ein frankfurt': 'eintracht frankfurt', 'm gladbach': 'monchengladbach', 'paris sg': 'paris saint germain',
    'espanol': 'espanyol', 'sociedad': 'real sociedad', 'vallecano': 'rayo vallecano',
    'la coruna': 'deportivo la coruna', 'st etienne': 'saint etienne', 'ad demirspor': 'adana demirspor',
    'wolves': 'wolverhampton', 'goztep': 'goztepe', 'sheffield weds': 'sheffield wednesday',
    'qpr': 'queens park rangers', 'west brom': 'west bromwich', 'bayern munich': 'bayern munchen',
    'fc koln': 'koln', 'leverkusen': 'bayer leverkusen', 'inter': 'inter milan', 'milan': 'ac milan',
  };

  function normalizeTeam(name) {
    var s = String(name || '').replace(/ı/g, 'i').replace(/İ/g, 'I');
    s = s.normalize('NFKD').replace(/[̀-ͯ]/g, '').toLowerCase();
    s = s.replace(/'/g, ' ').replace(/[^a-z0-9]+/g, ' ').trim();
    if (ALIASES[s]) s = ALIASES[s];
    var toks = s.split(' ').filter(function (t) { return t && STOP.indexOf(t) < 0; });
    return toks.length ? toks.join(' ') : s;
  }

  function levRatio(a, b) {
    if (a === b) return 1;
    var n = a.length, m = b.length;
    if (!n || !m) return 0;
    var prev = [], cur = [];
    for (var j = 0; j <= m; j++) prev[j] = j;
    for (var i = 1; i <= n; i++) {
      cur = [i];
      for (j = 1; j <= m; j++) {
        cur[j] = Math.min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + (a[i - 1] === b[j - 1] ? 0 : 1));
      }
      prev = cur;
    }
    return 1 - prev[m] / Math.max(n, m);
  }

  function teamSimilarity(a, b) {
    var na = normalizeTeam(a), nb = normalizeTeam(b);
    if (!na || !nb) return 0;
    if (na === nb) return 1;
    var ca = na.replace(/ /g, ''), cb = nb.replace(/ /g, '');
    var ratio = levRatio(ca, cb);
    var short = ca.length <= cb.length ? ca : cb, long = ca.length <= cb.length ? cb : ca;
    var contain = short.length >= 4 && long.indexOf(short) >= 0 ? 0.9 : 0;
    var ta = na.split(' '), tb = nb.split(' ');
    var st = ta.length <= tb.length ? ta : tb, lt = ta.length <= tb.length ? tb : ta;
    var hits = 0;
    st.forEach(function (t) {
      if (t.length >= 3 && lt.some(function (u) { return u.length >= 3 && (u.indexOf(t) === 0 || t.indexOf(u) === 0); })) hits++;
    });
    var token = st.length ? 0.85 * hits / st.length : 0;
    return Math.max(ratio, contain, token);
  }

  /** API-Football maçını bülten maçına bağlar: aynı lig, ±3 saat, iki takım adı benzerliği. */
  function linkFixture(item, fixtures) {
    var lid = item.league && item.league.id;
    var ko = Date.parse(item.fixture && item.fixture.date);
    var home = item.teams && item.teams.home && item.teams.home.name;
    var away = item.teams && item.teams.away && item.teams.away.name;
    var scored = [];
    fixtures.forEach(function (f) {
      if (f.apif_league_id !== lid || !isFinite(ko)) return;
      if (Math.abs(Date.parse(f.kickoff_at) - ko) > 3 * 3600 * 1000) return;
      var sh = Math.max(teamSimilarity(home, f.home.name), teamSimilarity(home, f.home.display));
      var sa = Math.max(teamSimilarity(away, f.away.name), teamSimilarity(away, f.away.display));
      scored.push({ min: Math.min(sh, sa), avg: (sh + sa) / 2, f: f });
    });
    scored.sort(function (x, y) { return y.min - x.min || y.avg - x.avg; });
    if (!scored.length || scored[0].min < 0.5 || scored[0].avg < 0.62) return null;
    if (scored.length > 1 && scored[1].avg > scored[0].avg - 0.08 && scored[0].avg < 0.95) return null;
    return scored[0].f;
  }

  function parseLive(item) {
    var st = (item.fixture && item.fixture.status) || {};
    var homeId = item.teams && item.teams.home && item.teams.home.id;
    var reds = { home: 0, away: 0 };
    (item.events || []).forEach(function (ev) {
      if (ev && ev.type === 'Card' && ev.detail === 'Red Card') {
        reds[(ev.team && ev.team.id) === homeId ? 'home' : 'away'] += 1;
      }
    });
    return {
      apifId: item.fixture && item.fixture.id, status: st.short, minute: st.elapsed | 0, extra: st.extra | 0,
      homeGoals: (item.goals && item.goals.home) | 0, awayGoals: (item.goals && item.goals.away) | 0,
      homeRed: reds.home, awayRed: reds.away,
    };
  }

  function currentWindow(state, windows) {
    if (state.status === windows.H1.period && state.minute >= windows.H1.start) return 'H1';
    if (state.status === windows.H2.period && state.minute >= windows.H2.start) return 'H2';
    return null;
  }

  /** Canlı oran öğesinden (gol + 0,5) çizgisinde marjı ayrılmış "Üst" olasılığı. */
  function marketProbability(oddsItem, w, goals, nowMs, maxAgeSec) {
    if (!oddsItem) return { ok: false, reason: 'Canlı oran listesinde bu maç yok' };
    var st = oddsItem.status || {};
    if (st.stopped || st.blocked || st.finished) return { ok: false, reason: 'Canlı oran askıya alınmış' };
    var line = String(goals + 0.5);
    var over = null, under = null;
    (oddsItem.odds || []).forEach(function (bet) {
      if (Number(bet.id) !== w.market_id) return;
      (bet.values || []).forEach(function (v) {
        if (String(v.handicap) !== line || v.suspended) return;
        var price = parseFloat(v.odd);
        if (!(price > 1)) return;
        if (v.value === 'Over') over = price;
        if (v.value === 'Under') under = price;
      });
    });
    if (over == null || under == null) return { ok: false, reason: 'Üst/Alt ' + line + ' fiyatı yok' };
    var age = (nowMs - Date.parse(oddsItem.update)) / 1000;
    var p = (1 / over) / (1 / over + 1 / under);
    return { ok: isFinite(age) && age >= -5 && age <= maxAgeSec, p: p, over: over, under: under, line: line, age: age };
  }

  var Radar = {
    remainingShare: remainingShare, windowIntensity: windowIntensity, expectedBefore: expectedBefore,
    noGoal: noGoal, liveProbability: liveProbability, prematchProbability: prematchProbability,
    reachProbability: reachProbability, lgamma: lgamma, normalizeTeam: normalizeTeam,
    teamSimilarity: teamSimilarity, linkFixture: linkFixture, parseLive: parseLive,
    currentWindow: currentWindow, marketProbability: marketProbability,
  };
  if (typeof module !== 'undefined' && module.exports) module.exports = Radar;
  else root.Radar = Radar;
})(this);
