/* Akıllı Tahmin — telefon uygulaması (bilgisayarsız).
 *
 * - Maçlar: her sabah bulutta hesaplanan bülten (veri/bulten/bulten.json, GitHub) indirilir ve gösterilir.
 * - Canlı Radar: kullanıcının API-Football anahtarıyla, uygulama açıkken pencere başlarında canlı veri istenir
 *   ve MODEL A pencere olasılığı telefonda hesaplanır (radar.js). Günlük istek bütçesi (100) korunur.
 * - Bildirim yok: v6.3 kuralına göre bildirim için MODEL B ve kalibrasyon gerekir; telefonda MODEL B yok.
 * Güvenlik: veriler textContent ile eklenir (innerHTML yok). API anahtarı JavaScript'e geri verilmez; yalnızca
 * uygulamanın Java tarafı API-Football isteklerine ekler.
 */
(function () {
  'use strict';

  var BULLETIN_URL = 'https://raw.githubusercontent.com/yorulmaz26/yorulmaz26/ccr-0bed25e9-5zihfo/akilli-tahmin/veri/bulten/bulten.json';
  var APIF = 'https://v3.football.api-sports.io';
  var DAILY_LIMIT = 100, RESERVE = 5, TICK_MS = 30000, BATCH_MIN = 4, STALE_HOURS = 30;
  var MONTHS = ['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'];
  var DAYS = ['Pazar', 'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi'];
  var THRESHOLDS = [0.9, 0.8, 0.7, 0.6, 0.5];
  var app = window.AkilliTahminApp || null;
  var R = window.Radar;

  // ───────────── yardımcılar ─────────────
  function h(tag, props) {
    var el = document.createElement(tag);
    if (props) {
      Object.keys(props).forEach(function (k) {
        var v = props[k];
        if (v == null || v === false) return;
        if (k === 'class') el.className = v;
        else if (k.indexOf('on') === 0 && typeof v === 'function') el.addEventListener(k.slice(2), v);
        else if (v === true) el.setAttribute(k, '');
        else el.setAttribute(k, String(v));
      });
    }
    for (var i = 2; i < arguments.length; i++) add(el, arguments[i]);
    return el;
  }
  function add(el, kid) {
    if (kid == null || kid === false) return;
    if (Array.isArray(kid)) { kid.forEach(function (k) { add(el, k); }); return; }
    el.appendChild(kid instanceof Node ? kid : document.createTextNode(String(kid)));
  }
  function pct(p, digits) {
    if (typeof p !== 'number' || !isFinite(p)) return '—';
    return '%' + (p * 100).toFixed(digits || 0).replace('.', ',');
  }
  function tsi(ms) { return new Date(ms + 3 * 3600 * 1000); }
  function hhmm(iso) {
    var d = tsi(Date.parse(iso));
    return String(d.getUTCHours()).padStart(2, '0') + ':' + String(d.getUTCMinutes()).padStart(2, '0');
  }
  function dayLabel(iso) {
    var d = tsi(Date.parse(iso));
    return DAYS[d.getUTCDay()] + ', ' + d.getUTCDate() + ' ' + MONTHS[d.getUTCMonth()];
  }
  function dayKey(iso) { return tsi(Date.parse(iso)).toISOString().slice(0, 10); }
  function stamp(iso) { return iso ? tsi(Date.parse(iso)).getUTCDate() + ' ' + MONTHS[tsi(Date.parse(iso)).getUTCMonth()] + ' ' + hhmm(iso) + ' TSİ' : '—'; }
  function utcDay() { return new Date().toISOString().slice(0, 10); }
  function teamName(t) { return (t && (t.display || t.name)) || '?'; }
  function matchName(f) { return teamName(f.home) + ' – ' + teamName(f.away); }

  var store = {
    get: function (k, d) {
      try {
        var raw = app ? app.cacheGet(k) : window.localStorage.getItem('at:' + k);
        return raw ? JSON.parse(raw) : d;
      } catch (e) { return d; }
    },
    set: function (k, v) {
      try {
        var s = JSON.stringify(v);
        if (app) app.cacheSet(k, s); else window.localStorage.setItem('at:' + k, s);
      } catch (e) { /* depolama yoksa yalnızca bellekte */ }
    },
  };

  // ───────────── HTTP (Java köprüsü; tarayıcıda fetch) ─────────────
  var seq = 0, pending = {};
  window.__onHttp = function (id, status, remaining, body) {
    var cb = pending[id];
    delete pending[id];
    if (cb) cb({ status: status, remaining: remaining, body: body });
  };
  function httpGet(url) {
    return new Promise(function (resolve) {
      if (!app) {
        fetch(url).then(function (r) { return r.text().then(function (t) { resolve({ status: r.status, remaining: -1, body: t }); }); })
          .catch(function () { resolve({ status: 0, remaining: -1, body: '' }); });
        return;
      }
      var id = String(++seq);
      pending[id] = resolve;
      app.get(url, id);
    });
  }
  function hasKey() { try { return !!(app && app.hasApiKey()); } catch (e) { return false; } }

  // ───────────── durum ─────────────
  var S = {
    tab: store.get('tab', 'maclar'),
    bulletin: store.get('bulletin', null),
    loadError: null,
    loading: false,
    settings: Object.assign({ threshold: 0.6, auto: true }, store.get('settings', {})),
    evals: store.get('evals', {}),
    targets: store.get('targets', {}),
    live: {},
    lastCheck: store.get('lastCheck', null),
    checking: false,
    note: null,
  };
  function model() {
    var m = S.bulletin && S.bulletin.radar_model;
    if (!m) return null;
    Object.keys(m.windows).forEach(function (k) { m.windows[k].code = k; });
    return m;
  }
  function fixtures() { return (S.bulletin && S.bulletin.fixtures) || []; }

  function budget() {
    var b = store.get('budget', null);
    if (!b || b.day !== utcDay()) b = { day: utcDay(), used: 0, provider: null };
    return b;
  }
  function usable() {
    var b = budget();
    var left = DAILY_LIMIT - b.used;
    if (typeof b.provider === 'number' && b.provider >= 0) left = Math.min(left, b.provider);
    return Math.max(0, left - RESERVE);
  }
  function spend() { var b = budget(); b.used += 1; store.set('budget', b); }
  function noteProvider(rem) {
    if (typeof rem === 'number' && rem >= 0) { var b = budget(); b.provider = rem; store.set('budget', b); }
  }

  // ───────────── bülten ─────────────
  function loadBulletin() {
    S.loading = true;
    render();
    return httpGet(BULLETIN_URL + '?t=' + Math.floor(Date.now() / 300000)).then(function (res) {
      S.loading = false;
      var data = null;
      try { data = res.status === 200 ? JSON.parse(res.body) : null; } catch (e) { data = null; }
      if (data && Array.isArray(data.fixtures)) {
        S.bulletin = data;
        S.loadError = null;
        store.set('bulletin', data);
      } else {
        S.loadError = res.status === 0 ? 'İnternet bağlantısı yok.' : 'Bülten indirilemedi (HTTP ' + res.status + ').';
      }
      render();
    });
  }

  // ───────────── canlı radar ─────────────
  function planTargets(now) {
    var m = model();
    if (!m) return [];
    var thr = S.settings.threshold, out = [];
    fixtures().forEach(function (f) {
      var ko = Date.parse(f.kickoff_at);
      if (!f.radar || ko < now - 3 * 3600e3 || ko > now + 36 * 3600e3) return;
      ['H1', 'H2'].forEach(function (code) {
        var w = m.windows[code];
        var key = f.id + ':' + code;
        var reach = f.radar.model_ok ? R.reachProbability(f.radar, w, thr, m) : 0;
        var st = S.targets[key] || {};
        var status = S.evals[key] ? 'evaluated' : st.status || (reach >= m.min_reach ? 'pending' : 'gated');
        if (!f.radar.model_ok) status = 'no_model';
        out.push({ key: key, f: f, w: w, due: ko + w.nominal_offset * 60e3, next: st.next || null, attempts: st.attempts || 0,
          reach: reach, prematch: f.radar.prematch ? f.radar.prematch[code] : null, status: status });
      });
    });
    out.sort(function (a, b) { return a.due - b.due; });
    return out;
  }

  function tick() {
    if (!S.settings.auto || !hasKey() || S.checking || !S.bulletin) return;
    var now = Date.now();
    var targets = planTargets(now);
    targets.forEach(function (t) {
      if (t.status === 'pending' && now > t.due + 25 * 60e3) {
        S.targets[t.key] = { status: 'missed', attempts: t.attempts };
      }
    });
    var due = targets.filter(function (t) { return t.status === 'pending' && (t.next || t.due) <= now && now <= t.due + 25 * 60e3; });
    if (!due.length) { store.set('targets', S.targets); return; }
    var first = Math.min.apply(null, due.map(function (t) { return t.next || t.due; }));
    var soon = targets.some(function (t) { return t.status === 'pending' && t.due > now && t.due <= first + BATCH_MIN * 60e3; });
    if (soon && now < first + BATCH_MIN * 60e3) return;
    liveCheck(due, false);
  }

  function liveCheck(dueTargets, manual) {
    var m = model();
    if (!m) return Promise.resolve();
    if (!hasKey()) { S.note = 'Önce Ayarlar’dan API-Football anahtarını girin.'; render(); return Promise.resolve(); }
    if (usable() < 1) { S.note = 'Günlük istek hakkı doldu (' + DAILY_LIMIT + ', ' + RESERVE + ' yedek). Sayaç 03:00 TSİ’de sıfırlanır.'; render(); return Promise.resolve(); }
    var now = Date.now();
    var leagues = {};
    fixtures().forEach(function (f) {
      var ko = Date.parse(f.kickoff_at);
      if (f.apif_league_id && ko <= now + 3600e3 && ko >= now - 4 * 3600e3) leagues[f.apif_league_id] = 1;
    });
    var ids = Object.keys(leagues);
    if (!ids.length) {
      S.note = 'Şu anda oynanan veya bir saat içinde başlayacak bülten maçı yok; istek gönderilmedi.';
      render();
      return Promise.resolve();
    }
    S.checking = true;
    S.note = 'Canlı veri isteniyor…';
    render();
    spend();
    return httpGet(APIF + '/fixtures?live=' + ids.join('-')).then(function (res) {
      noteProvider(res.remaining);
      var data = null;
      try { data = JSON.parse(res.body); } catch (e) { data = null; }
      if (res.status !== 200 || !data) throw new Error('Canlı veri alınamadı (HTTP ' + res.status + ').');
      var errs = data.errors && (Array.isArray(data.errors) ? data.errors.length : Object.keys(data.errors).length);
      if (errs) throw new Error('API-Football: ' + JSON.stringify(data.errors).slice(0, 160));
      var tNow = Date.now();
      S.lastCheck = new Date(tNow).toISOString();
      store.set('lastCheck', S.lastCheck);
      var fresh = [];
      S.live = {};
      (data.response || []).forEach(function (item) {
        var f = R.linkFixture(item, fixtures());
        if (!f || !f.radar) return;
        var st = R.parseLive(item);
        S.live[f.id] = st;
        var code = R.currentWindow(st, m.windows);
        if (!code) return;
        var key = f.id + ':' + code;
        if (S.evals[key] && !manual) return;
        var r = R.liveProbability(f.radar, m.windows[code], st, m);
        var ev = { key: key, fixtureId: f.id, window: code, minute: st.minute, extra: st.extra,
          score: st.homeGoals + '-' + st.awayGoals, reds: st.homeRed + st.awayRed, pA: r.p, remaining: r.remaining,
          market: null, at: S.lastCheck, apifId: st.apifId, goals: st.homeGoals + st.awayGoals };
        S.evals[key] = ev;
        S.targets[key] = { status: 'evaluated' };
        fresh.push(ev);
      });
      (dueTargets || []).forEach(function (t) {
        if (S.evals[t.key]) return;
        var attempts = (t.attempts || 0) + 1;
        S.targets[t.key] = attempts >= 3 ? { status: 'missed', attempts: attempts }
          : { status: 'pending', attempts: attempts, next: tNow + 5 * 60e3 };
      });
      var needOdds = fresh.filter(function (e) { return e.pA >= S.settings.threshold && e.remaining >= m.min_remaining_minutes; });
      if (needOdds.length && usable() >= 1) {
        spend();
        var q = needOdds.length === 1 ? '?fixture=' + needOdds[0].apifId : '';
        return httpGet(APIF + '/odds/live' + q).then(function (or) {
          noteProvider(or.remaining);
          var od = null;
          try { od = JSON.parse(or.body); } catch (e) { od = null; }
          var byId = {};
          ((od && od.response) || []).forEach(function (o) { if (o && o.fixture) byId[o.fixture.id] = o; });
          needOdds.forEach(function (e) {
            e.market = R.marketProbability(byId[e.apifId], m.windows[e.window], e.goals, Date.now(), 60);
          });
          return fresh;
        });
      }
      return fresh;
    }).then(function (fresh) {
      S.checking = false;
      S.note = (fresh && fresh.length) ? fresh.length + ' maç değerlendirildi.' : 'İzlenen pencerede maç bulunamadı.';
      pruneEvals();
      store.set('evals', S.evals);
      store.set('targets', S.targets);
      render();
    }).catch(function (e) {
      S.checking = false;
      S.note = (e && e.message) || 'Canlı veri alınamadı.';
      render();
    });
  }

  function pruneEvals() {
    var keys = Object.keys(S.evals).sort(function (a, b) { return String(S.evals[b].at).localeCompare(String(S.evals[a].at)); });
    keys.slice(60).forEach(function (k) { delete S.evals[k]; });
  }

  // ───────────── görünümler ─────────────
  var main = document.getElementById('main');

  function render() {
    var y = window.scrollY;
    main.textContent = '';
    if (S.tab === 'radar') renderRadar(); else if (S.tab === 'ayarlar') renderSettings(); else renderMatches();
    document.querySelectorAll('nav.tabs button').forEach(function (b) {
      if (b.dataset.tab === S.tab) b.setAttribute('aria-current', 'page'); else b.removeAttribute('aria-current');
    });
    window.scrollTo(0, y);
  }

  function header(sub) {
    var b = S.bulletin;
    return h('header', { style: 'display:grid;gap:4px' },
      h('h1', null, 'Akıllı Tahmin'),
      h('p', { class: 'meta' }, sub || (b ? 'Bülten: ' + stamp(b.generated_at) + ' · ' + fixtures().length + ' maç' : 'Bülten yükleniyor…')));
  }

  function renderMatches() {
    var b = S.bulletin;
    add(main, header());
    if (S.loadError) add(main, h('p', { class: 'err' }, S.loadError + (b ? ' Son indirilen bülten gösteriliyor.' : '')));
    if (!b) {
      add(main, h('p', { class: 'muted' }, S.loading ? 'Bülten indiriliyor…' : 'Henüz bülten yok.'));
      return;
    }
    if (Date.now() - Date.parse(b.generated_at) > STALE_HOURS * 3600e3) {
      add(main, h('p', { class: 'err' }, 'Bülten ' + stamp(b.generated_at) + ' tarihli; günlük güncelleme gecikmiş olabilir.'));
    }
    add(main, selectionsPanel(b));
    var now = Date.now();
    var list = fixtures().filter(function (f) { return Date.parse(f.kickoff_at) > now - 2 * 3600e3; });
    if (!list.length) add(main, h('p', { class: 'muted' }, 'Bültende yaklaşan maç yok.'));
    var groups = {};
    list.forEach(function (f) { (groups[dayKey(f.kickoff_at)] = groups[dayKey(f.kickoff_at)] || []).push(f); });
    Object.keys(groups).sort().forEach(function (k) {
      var fs = groups[k];
      add(main, h('section', { style: 'display:grid;gap:10px' },
        h('h2', { class: 'day-h' }, dayLabel(fs[0].kickoff_at), h('span', null, fs.length + ' maç')),
        h('div', { class: 'list' }, fs.map(matchCard))));
    });
    add(main, h('p', { class: 'small muted' }, (b.disclaimer || '') + ' Kaynak: ' + (b.source || '') + '.'));
  }

  function selectionsPanel(b) {
    var sels = b.selections || [];
    var byId = {};
    fixtures().forEach(function (f) { byId[f.id] = f; });
    var perf = (b.performance || {}).highest_probability;
    var perfLine = perf && perf.selections ? h('p', { class: 'small' }, 'En Güvenilir modun geçmişi: ' + perf.selections.toLocaleString('tr-TR') +
      ' seçim, isabet ' + pct(perf.hit_rate, 1) + ' (tahmin edilen ' + pct(perf.avg_probability, 1) + ').') : null;
    if (sels.length) {
      return h('section', { class: 'panel' }, h('h2', null, 'Sistemin seçimleri'),
        h('ul', { class: 'plain' }, sels.map(function (s) {
          var f = byId[s.fixture_id];
          return h('li', null, h('span', null, (f ? matchName(f) + ' · ' : '') + s.market + ': ' + s.outcome),
            h('strong', null, pct(s.p)));
        })), perfLine,
        h('p', { class: 'small muted' }, 'Yüksek olasılık kazanç garantisi değildir.'));
    }
    var reasons = (b.top_rejection_reasons || []).map(function (r) { return r.label; }).filter(Boolean).slice(0, 3);
    return h('section', { class: 'note' }, h('h2', null, 'Bu maçlarda güvenilir seçim yok'),
      h('p', null, 'Sistem zorla tahmin vermiyor. Aşağıdaki yüzdeler bilgi amaçlıdır, öneri değildir.'),
      reasons.length ? h('p', { class: 'small' }, 'En sık elenme nedenleri: ' + reasons.join(', ') + '.') : null, perfLine);
  }

  function findOutcome(f, mid, oid) {
    var mk = (f.markets || []).filter(function (m) { return m.id === mid; })[0];
    return mk ? (mk.outcomes || []).filter(function (o) { return o.id === oid; })[0] : null;
  }

  function matchCard(f) {
    var trio = ['1', 'X', '2'].map(function (id) { var o = findOutcome(f, '1X2', id); return { id: id, p: o ? o.p : null }; });
    var top = Math.max.apply(null, trio.map(function (t) { return t.p || 0; }));
    var started = Date.parse(f.kickoff_at) <= Date.now();
    var m = model();
    var chip = null;
    if (m && f.radar) {
      var halves = ['H1', 'H2'].filter(function (c) { return f.radar.model_ok && R.reachProbability(f.radar, m.windows[c], S.settings.threshold, m) >= m.min_reach; });
      chip = h('span', { class: 'chip' + (halves.length ? ' on' : '') }, pct(S.settings.threshold) + ' radarı: ' +
        (halves.length ? 'izlenir (' + halves.map(function (c) { return c === 'H1' ? '1. yarı' : '2. yarı'; }).join(', ') + ')' : 'izlenmez'));
    }
    var o25 = findOutcome(f, 'OU_2.5', 'OVER'), btts = findOutcome(f, 'BTTS', 'YES'), ht = findOutcome(f, 'HT_OU_0.5', 'OVER');
    return h('article', { class: 'match' },
      h('div', { class: 'm-head' }, h('span', { class: 'ko' }, hhmm(f.kickoff_at)), h('span', { class: 'lg' }, f.league),
        started ? h('span', { class: 'chip' }, 'Başladı') : null),
      h('div', { class: 'teams' }, matchName(f)),
      h('div', { class: 'trio' }, trio.map(function (t) {
        return h('div', { class: 'out' + (t.p === top && top > 0 ? ' lead' : '') }, h('b', null, t.id), h('strong', null, pct(t.p)),
          h('span', { class: 'bar' }, h('i', { style: 'width:' + Math.round((t.p || 0) * 100) + '%' })));
      })),
      h('div', { class: 'facts' },
        h('div', null, h('span', null, '2,5 Üst'), h('strong', null, pct(o25 && o25.p))),
        h('div', null, h('span', null, 'KG Var'), h('strong', null, pct(btts && btts.p))),
        h('div', null, h('span', null, 'İlk yarıda gol'), h('strong', null, pct(ht && ht.p)))),
      f.radar && f.radar.prematch ? h('div', { class: 'late' }, h('span', { class: 'k' }, 'SON 15 DK GOL'),
        h('span', null, '1. yarı ', h('b', null, pct(f.radar.prematch.H1))),
        h('span', null, '2. yarı ', h('b', null, pct(f.radar.prematch.H2))), chip) : null,
      h('details', null, h('summary', null, 'Tüm olasılıklar'), marketsTable(f)));
  }

  function marketsTable(f) {
    return h('div', { class: 'mk' },
      h('div', { class: 'row small muted' }, h('span', null, 'Sonuç'), h('span', null, 'Sistem'), h('span', null, 'A / B'), h('span', null, 'Kal.')),
      (f.markets || []).map(function (mk) {
        return [h('h3', null, mk.name), (mk.outcomes || []).map(function (o) {
          return h('div', { class: 'row' }, h('span', null, o.name), h('strong', null, pct(o.p)),
            h('span', { class: 'muted' }, pct(o.pa) + ' / ' + pct(o.pb)),
            h('span', { class: o.ok ? 'ok' : 'no', title: o.ok ? 'Kalibrasyon kontrolünden geçti' : 'Kalibrasyon kontrolünden geçmedi' }, o.ok ? '✓' : '✗'));
        })];
      }),
      h('p', { class: 'small muted', style: 'margin-top:6px' }, 'Sistem: iki modelin (A: futbol verisi, B: futbol verisi ve piyasa oranı) düşük olanı. ✗: bu olasılık sistemin kalibrasyon kontrolünden geçmedi; gerçekleşme oranı farklı olabilir.'));
  }

  function renderRadar() {
    var m = model();
    add(main, header('Son 15 Dakika Radarı'));
    if (!m) { add(main, h('p', { class: 'muted' }, 'Bülten yüklenince radar planı gösterilir.')); return; }
    var b = budget();
    var key = hasKey();
    add(main, h('section', { class: 'panel' },
      h('ul', { class: 'plain' },
        h('li', null, h('span', null, 'Eşik'), h('strong', null, pct(S.settings.threshold) + ' ve üstü')),
        h('li', null, h('span', null, 'Bugün kullanılan istek'), h('strong', null, b.used + ' / ' + DAILY_LIMIT)),
        h('li', null, h('span', null, 'Kullanılabilir istek'), h('strong', null, String(usable()))),
        h('li', null, h('span', null, 'API-Football anahtarı'), h('strong', null, key ? 'Kayıtlı' : 'Yok')),
        h('li', null, h('span', null, 'Otomatik kontrol'), h('strong', null, S.settings.auto ? 'Açık (uygulama açıkken)' : 'Kapalı'))),
      key ? null : h('p', { class: 'err' }, 'Canlı radar için Ayarlar’dan API-Football anahtarınızı girin.'),
      h('button', { type: 'button', class: 'primary', disabled: S.checking || !key, onclick: function () { liveCheck(null, true); } },
        S.checking ? 'Kontrol ediliyor…' : 'Şimdi kontrol et (1 istek)'),
      S.note ? h('p', { class: 'status' }, S.note) : null,
      S.lastCheck ? h('p', { class: 'small muted' }, 'Son canlı kontrol: ' + stamp(S.lastCheck)) : null));
    add(main, h('section', { class: 'note' }, h('h2', null, 'Bildirim yok'),
      h('p', { class: 'small' }, m.notification_rule || 'Bildirim için MODEL B gerekir.'),
      h('p', { class: 'small' }, '15 dakikada gol olasılığı tipik maçta %35–%55’tir; yüksek eşiklerde çok az maç izlenir.')));

    var evals = Object.keys(S.evals).map(function (k) { return S.evals[k]; })
      .sort(function (a, c) { return String(c.at).localeCompare(String(a.at)); }).slice(0, 12);
    var byId = {};
    fixtures().forEach(function (f) { byId[f.id] = f; });
    add(main, h('section', { class: 'panel' }, h('h2', null, 'Canlı değerlendirmeler'),
      evals.length ? evals.map(function (e) {
        var f = byId[e.fixtureId];
        var mk = e.market;
        return h('div', { class: 'eval' },
          h('div', { class: 'top' }, h('strong', null, f ? matchName(f) : 'Maç #' + e.fixtureId), h('span', { class: 'big' }, pct(e.pA, 1))),
          h('span', { class: 'small muted' }, (m.windows[e.window] || {}).label + ' · ' + e.minute + (e.extra ? '+' + e.extra : '') + '. dk · skor ' + e.score +
            (e.reds ? ' · kırmızı kart ' + e.reds : '') + ' · ≈' + Math.round(e.remaining) + ' dk kaldı'),
          h('span', { class: 'small' }, 'MODEL A ' + pct(e.pA, 1) + (mk ? (mk.ok ? ' · piyasa ' + pct(mk.p, 1) : ' · piyasa: ' + (mk.reason || 'yok')) : '') + ' · MODEL B: yok'),
          h('span', { class: 'small muted' }, stamp(e.at)));
      }) : h('p', { class: 'muted small' }, 'Henüz canlı değerlendirme yok.')));

    var now = Date.now();
    var plan = planTargets(now).filter(function (t) { return t.due > now - 30 * 60e3 && t.due < now + 24 * 3600e3; });
    var LABEL = { pending: 'İzlenecek', gated: 'İzlenmez', evaluated: 'Değerlendirildi', missed: 'Kaçırıldı', no_model: 'Model yok' };
    add(main, h('section', { class: 'panel' }, h('h2', null, 'Bugünkü izleme planı'),
      h('p', { class: 'small muted' }, 'İstek yalnızca gol olasılığı eşiğe çıkabilecek bölümler için, bölüm başladığında gönderilir.'),
      plan.length ? h('ul', { class: 'plain' }, plan.map(function (t) {
        return h('li', null, h('span', null, hhmm(new Date(t.due).toISOString()) + ' · ' + matchName(t.f) + ' · ' + (t.w.code === 'H1' ? '1. yarı' : '2. yarı') + ' son 15 dk'),
          h('strong', { class: t.status === 'pending' ? '' : 'muted' }, LABEL[t.status] || t.status));
      })) : h('p', { class: 'muted small' }, 'Önümüzdeki 24 saatte bülten maçı yok.')));
  }

  function renderSettings() {
    add(main, header('Ayarlar'));
    var key = hasKey();
    var keyInput = h('input', { id: 'apikey', type: 'password', autocomplete: 'off', placeholder: key ? 'Kayıtlı (değiştirmek için yazın)' : '32 karakterlik anahtar' });
    var keyStatus = h('p', { class: 'status' }, key ? 'Anahtar kayıtlı.' : 'Anahtar yok; canlı radar çalışmaz.');
    add(main, h('section', { class: 'panel' }, h('h2', null, 'API-Football anahtarı'),
      h('p', { class: 'small muted' }, 'Yalnızca bu telefonda saklanır ve yalnızca API-Football’a gönderilir. Ücretsiz plan günde 100 istek verir.'),
      h('div', { class: 'field' }, h('label', { for: 'apikey' }, 'Anahtar'), keyInput),
      h('div', { style: 'display:flex;gap:8px;flex-wrap:wrap' },
        h('button', { type: 'button', class: 'primary', onclick: function () {
          var v = keyInput.value.trim();
          if (!/^[A-Za-z0-9]{16,64}$/.test(v)) { keyStatus.className = 'status bad'; keyStatus.textContent = 'Anahtar 16–64 harf/rakam olmalı.'; return; }
          if (app) app.setApiKey(v);
          keyInput.value = '';
          keyStatus.className = 'status ok';
          keyStatus.textContent = 'Anahtar kaydedildi.';
        } }, 'Kaydet'),
        key ? h('button', { type: 'button', onclick: function () { if (app) app.setApiKey(''); render(); } }, 'Anahtarı sil') : null),
      keyStatus));

    var sel = h('select', { id: 'thr' }, THRESHOLDS.map(function (t) {
      return h('option', { value: String(t), selected: Math.abs(t - S.settings.threshold) < 1e-9 }, '%' + Math.round(t * 100) + ' ve üstü');
    }));
    sel.addEventListener('change', function () { S.settings.threshold = Number(sel.value); store.set('settings', S.settings); });
    var auto = h('input', { type: 'checkbox', id: 'auto', checked: S.settings.auto });
    auto.addEventListener('change', function () { S.settings.auto = auto.checked; store.set('settings', S.settings); });
    add(main, h('section', { class: 'panel' }, h('h2', null, 'Radar'),
      h('div', { class: 'field' }, h('label', { for: 'thr' }, 'Eşik'), sel),
      h('label', { class: 'check' }, auto, 'Uygulama açıkken bölüm başlarında otomatik kontrol et'),
      h('p', { class: 'small muted' }, 'Eşik düştükçe daha çok maç izlenir ve daha çok istek harcanır. Günlük sınır ve 5 yedek istek her durumda korunur.')));

    add(main, h('section', { class: 'panel' }, h('h2', null, 'Bülten'),
      h('p', { class: 'small muted' }, 'Tahminler her sabah 06:43’te (TSİ) bulutta hesaplanır. Son bülten: ' + stamp(S.bulletin && S.bulletin.generated_at) + '.'),
      h('button', { type: 'button', disabled: S.loading, onclick: loadBulletin }, S.loading ? 'İndiriliyor…' : 'Bülteni şimdi yenile')));
    add(main, h('p', { class: 'small muted' }, 'Akıllı Tahmin ' + (app ? app.version() : '') + ' · Tahminler olasılıktır, kazanç garantisi değildir. 18 yaşından küçükler için değildir.'));
  }

  // ───────────── başlat ─────────────
  document.querySelectorAll('nav.tabs button').forEach(function (b) {
    b.addEventListener('click', function () {
      S.tab = b.dataset.tab;
      store.set('tab', S.tab);
      window.scrollTo(0, 0);
      render();
    });
  });
  render();
  loadBulletin();
  setInterval(function () { tick(); if (S.tab === 'radar') render(); }, TICK_MS);
  document.addEventListener('visibilitychange', function () { if (!document.hidden) tick(); });
  window.__app = { S: S, tick: tick, liveCheck: liveCheck, planTargets: planTargets, render: render, loadBulletin: loadBulletin };
})();
