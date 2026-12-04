/* main.js – oyun döngüsü ve durum makinesi
 * MENU → INTRO → MARCH → BATTLE → QUESTION → (CORRECT → CONQUEST_TRANSITION → STAGE_INFO → MARCH …)
 *                                          | (WRONG → QUESTION | GAME_OVER) → VICTORY
 */
(function () {
  "use strict";

  var CANCEL = { cancelled: true };
  // Puanlar: 1., 2., 3. deneme. Zor (yazılı) modda tam puan, Kolay (şıklı) modda ya da ipucu kullanılınca yarısı.
  var POINTS = [100, 60, 30];
  var game = {
    state: "MENU", ctrl: null, stage: 0, score: 0, lives: 3, correct: 0, answered: 0,
    t0: 0, year: START.year, debug: false, snap: null,
    diff: "kolay",   // "kolay": şıklı | "zor": yazılı
    review: [],      // yanlış cevaplanan sorular (oyun sonunda "Öğrendiklerin" ekranı)
    st: null,        // rozet ve rapor için istatistikler (newStats)
    last: null       // son oyunun özeti (rapor ekranı)
  };
  function newStats() {
    return { first: {}, mapAsked: 0, mapOk: 0, orderAsked: 0, orderOk: 0, hints: 0, reached: START.year, passed: START.year };
  }
  try { if (localStorage.getItem("kf_diff") === "zor") game.diff = "zor"; } catch (e) { /* yok say */ }

  function $(id) { return document.getElementById(id); }
  function esc(s) { return String(s).replace(/[&<>"']/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]; }); }
  function isGlobal() { return CONFIG.mode === "global"; }
  function shuffle(a) {
    a = a.slice();
    for (var i = a.length - 1; i > 0; i--) { var j = Math.floor(Math.random() * (i + 1)), t = a[i]; a[i] = a[j]; a[j] = t; }
    return a;
  }
  /** Bir durağın soru havuzundan bu sefer için rastgele soru seç (?test / geliştirici için CONFIG.shuffle=false sırayı korur) */
  function pickQuestions(s) {
    var pool = s.questions || [];
    var list = CONFIG.shuffleQuestions === false ? pool : shuffle(pool);
    var out = [], seen = {};
    list.forEach(function (q) {
      var t = q.type || "text";
      if (out.length >= CONFIG.questionsPerStage) return;
      if (t !== "text" && seen[t]) return; // bir durakta en fazla bir harita ve bir sıralama sorusu
      seen[t] = true; out.push(q);
    });
    return out;
  }
  /** Sıralama sorusunun doğru sırası ve ekranda görünen cevabı */
  function orderAnswer(q) {
    return q.items.slice().sort(function (a, b) { return a.y - b.y; }).map(function (it) { return it.y + " " + it.t; }).join(" → ");
  }
  function dispAnswer(q) {
    if (q.type === "order") return orderAnswer(q);
    return q.a || q.answers[0];
  }
  function choicesFor(q) {
    if (q.type === "map") return null;
    if (q.type === "order") return shuffle(q.items.map(function (it) { return it.t; }));
    if (!q.choices || !q.choices.length) return null;
    return shuffle([q.a || q.answers[0]].concat(q.choices.slice(0, 3)));
  }

  var MUSIC_FOR = { MENU: "menu", GAME_OVER: "menu", VICTORY: "zafer", CINEMATIC: null };
  function musicFor(s) { return s in MUSIC_FOR ? MUSIC_FOR[s] : "sefer"; }
  function setState(s) {
    game.state = s;
    document.body.setAttribute("data-state", s);
    SFX.music(musicFor(s));
    if (game.debug) updateDebugBox();
  }

  /* ---------- iptal edilebilir bekleme yardımcıları ---------- */
  function newRun() {
    if (game.ctrl) game.ctrl.abort(CANCEL);
    game.ctrl = new AbortController();
    return game.ctrl.signal;
  }
  function stopRun() { if (game.ctrl) { game.ctrl.abort(CANCEL); game.ctrl = null; } }
  function wait(ms, signal) {
    return new Promise(function (res, rej) {
      if (signal.aborted) return rej(signal.reason);
      var t = setTimeout(res, ms);
      signal.addEventListener("abort", function () { clearTimeout(t); rej(signal.reason); }, { once: true });
    });
  }
  function waitClick(btn, signal, autoMs, onTick) {
    return new Promise(function (res, rej) {
      var start = performance.now(), raf = 0, t = 0;
      function done() { cleanup(); SFX.play("click"); res(); }
      function cleanup() { btn.removeEventListener("click", done); clearTimeout(t); cancelAnimationFrame(raf); }
      btn.addEventListener("click", done);
      if (autoMs) {
        t = setTimeout(done, autoMs);
        if (onTick) (function tick() { onTick(Math.min(1, (performance.now() - start) / autoMs)); raf = requestAnimationFrame(tick); })();
      }
      signal.addEventListener("abort", function () { cleanup(); rej(signal.reason); }, { once: true });
    });
  }

  /* ---------- yerleşim (letterbox + HUD konumu) ---------- */
  function layout() {
    var vw = window.innerWidth, vh = window.innerHeight;
    // telefon (yatay, alçak ekran): kompakt arayüz, harita ekranı doldurur, göstergeler haritanın üstünde
    var phone = vh <= 520 && vw > vh;
    document.body.classList.toggle("phone", phone);
    var tlH = $("timeline").offsetHeight;
    var s = Math.min(vw / 1536, (vh - tlH) / 1024);
    var side = (vw - 1536 * s) / 2;
    var topMode = phone || side < 150;
    document.body.classList.toggle("hud-top", topMode);
    document.body.classList.toggle("hud-side", !topMode);
    MapView.setCover(phone);
    var topH = topMode && !phone ? 52 : 0;
    $("viewport").style.top = topH + "px";
    $("viewport").style.bottom = tlH + "px";
    MapView.layout();
    var sNow = MapView.getScale();
    var sideNow = (vw - 1536 * sNow) / 2;
    document.documentElement.style.setProperty("--side", Math.max(0, sideNow) + "px");
  }

  /* ---------- HUD ---------- */
  function setYear(y) { game.year = y; $("hudYear").textContent = y; }
  function setRuler(r) { $("hudRuler").textContent = r; }
  var scoreShown = 0, scoreRaf = 0;
  function setScore(v, instant) {
    game.score = v;
    cancelAnimationFrame(scoreRaf);
    if (instant) { scoreShown = v; $("hudScore").textContent = v; return; }
    var from = scoreShown, t0 = performance.now();
    $("hudScoreBox").classList.remove("bump"); void $("hudScoreBox").offsetWidth; $("hudScoreBox").classList.add("bump");
    (function step(now) {
      var t = Math.min(1, (now - t0) / 700);
      scoreShown = Math.round(from + (v - from) * t);
      $("hudScore").textContent = scoreShown;
      if (t < 1) scoreRaf = requestAnimationFrame(step);
    })(t0);
  }
  function updateSoundButtons() {
    var m = SFX.isMuted();
    document.querySelectorAll(".js-sound").forEach(function (b) {
      b.classList.toggle("muted", m);
      b.setAttribute("aria-pressed", m ? "true" : "false");
      var lbl = b.querySelector(".lbl");
      if (lbl) lbl.textContent = m ? "Ses Kapalı" : "Ses Açık";
      b.title = m ? "Sesi aç" : "Sesi kapat";
    });
  }

  /* ---------- zaman çizelgesi ---------- */
  var tlYears = [START.year].concat(STAGES.map(function (s) { return s.year; }));
  function buildTimeline() {
    var h = "";
    tlYears.forEach(function (y, i) {
      var pct = (i / (tlYears.length - 1)) * 100;
      h += '<div class="tl-stop" data-i="' + i + '" style="left:' + pct + '%"><i></i><span>' + y + "</span></div>";
    });
    $("tlStops").innerHTML = h;
  }
  /** passedUpTo: bu indekse kadar (dahil) duraklar geçildi; current: parlayan durak */
  function setTimeline(passedUpTo, current, progress) {
    var stops = document.querySelectorAll(".tl-stop");
    stops.forEach(function (s, i) {
      s.classList.toggle("passed", i <= passedUpTo);
      s.classList.toggle("current", i === current);
      s.classList.toggle("lost", i > 0 && STAGES[i - 1].type === "defeat" && i <= passedUpTo);
    });
    var n = tlYears.length - 1;
    var base = Math.max(0, passedUpTo);
    var pct = ((base + (progress || 0) * (current > base ? current - base : 0)) / n) * 100;
    $("tlFill").style.width = pct + "%";
  }

  /* ---------- ekranlar ---------- */
  var SCREENS = ["menu", "howto", "about", "gameover", "victory", "review", "settings", "assess", "scores", "teacher", "report", "practice", "enc"];
  var MENU_SCREENS = ["menu", "howto", "about", "settings", "assess", "scores", "teacher", "practice", "enc"];
  function showScreen(id) {
    SCREENS.forEach(function (s) { $(s).classList.toggle("open", s === id); });
    document.body.classList.toggle("in-menu", MENU_SCREENS.indexOf(id) >= 0);
    if (id === "menu") { refreshContinue(); var n = Practice.count(); $("prBadge").textContent = n ? n : ""; }
    if (window.Speech && id) Speech.stop();
    if (window.Intro) Intro.menuEmbers(id === "menu");
    var first = id && $(id).querySelector("button");
    if (first) setTimeout(function () { first.focus(); }, 80);
  }
  function hideInfoCard() { $("infoCard").classList.remove("open"); }
  function showBanner(text) { $("banner").innerHTML = "<span>" + esc(text) + "</span>"; $("banner").classList.add("open"); }
  function hideBanner() { $("banner").classList.remove("open"); }

  function goMenu() {
    stopRun();
    Ferman.hideNow(); hideInfoCard(); hideBanner(); MapView.hideRing();
    setState("MENU");
    showScreen("menu");
    document.body.classList.remove("defeat-fade");
    MapView.setMap(START.map);
    MapView.clearFlags();
    MapView.setFitAll(false); MapView.focus(START.pos);
    Pawn.setPos(START.pos); Pawn.show(false);
    setYear(START.year); setRuler(START.ruler);
    setTimeline(-1, -1);
  }

  /* ---------- oyunu başlat ---------- */

  function startGame(fromStage, skipIntro) {
    var signal = newRun();
    showScreen(null);
    Ferman.hideNow(); hideInfoCard(); hideBanner();
    SFX.unlock();
    run(fromStage || 0, signal, !!skipIntro).catch(function (e) {
      if (e !== CANCEL && !(e && e.cancelled)) console.error(e);
    });
  }

  async function run(fromStage, signal, skipIntro) {
    document.body.classList.remove("defeat-fade");
    // savaş temalı giriş animasyonu: perde hemen iner, harita arkada hazırlanır
    var cine = null;
    if (fromStage === 0 && !skipIntro && window.Intro) { setState("CINEMATIC"); cine = Intro.play(signal); }
    Pawn.show(true);
    if (game.debug) MapView.drawDebug();
    if (fromStage === 0) {
      game.score = 0; game.correct = 0; game.answered = 0; game.t0 = Date.now(); game.review = []; game.st = newStats();
      game.lives = CONFIG.questionsPerStage; if (isGlobal()) game.lives = 3;
      setScore(0, true);
      MapView.clearFlags();
      await MapView.setMap(START.map);
      Pawn.setPos(START.pos); MapView.focus(START.pos);
      setYear(START.year); setRuler(START.ruler);
      setTimeline(0, 0);
    }
    if (cine) await cine;
    if (signal.aborted) return;
    if (fromStage === 0 && !skipIntro) {
      // INTRO
      setState("INTRO");
      MapView.showRing(START.pos);
      await Ferman.open("FERMAN – " + START.year + " " + START.place);
      Ferman.setText("<p>" + esc(START.intro) + "</p><p class='intro-sub'>Komutan " + esc(START.ruler) +
        " sancağı altında sefere çıkıyor. Her durakta fermanın sorusunu doğru cevaplarsan o toprak fethedilir. " +
        (isGlobal() ? "Bütün sefer boyunca <b>3 hakkın</b> var." : "Her durakta <b>" + CONFIG.questionsPerStage + " hakkın</b> var.") + "</p>");
      await Ferman.action("Sefere Başla", signal);
      await Ferman.close();
      MapView.hideRing();
    } else if (fromStage > 0) {
      // devam: son durağın başından
      var prev = STAGES[fromStage - 1];
      if (!game.t0) game.t0 = Date.now();
      if (!game.st) game.st = newStats();
      if (isGlobal()) game.lives = 3;
      await MapView.setMap(prev.map);
      MapView.clearFlags(); // haritalar fethedilen yerlerin sancaklarını zaten gösteriyor
      Pawn.setPos(prev.target); MapView.focus(prev.target);
      setYear(prev.year); setRuler(prev.ruler);
      setScore(game.score, true);
      setTimeline(fromStage, fromStage);
    }

    for (var i = fromStage; i < STAGES.length; i++) {
      var ok = await runStage(i, signal);
      if (!ok) { await defeatFx(i, signal); gameOver(i); return; }
    }
    await victory(signal);
  }

  async function runStage(i, signal) {
    var s = STAGES[i];
    game.stage = i;
    game.snap = { score: game.score, correct: game.correct, answered: game.answered, review: game.review.length };
    saveGame(i);
    if (game.st) game.st.reached = s.year;

    /* MARCH */
    setState("MARCH");
    MapView.fadeFlags(); // önceki fethin sancağı kalkar; yeni harita kendi sancaklarını gösterir
    setTimeline(i, i + 1, 0);
    showBanner(s.year + " – " + (s.march || s.place));
    SFX.play("march");
    MapView.showRing(s.target);
    MapView.focus(Pawn.getPos(), true);
    await wait(Math.max(CONFIG.bannerMs, MapView.isCover() ? 700 : 0), signal);
    var fromYear = game.year;
    await Pawn.walk(s.path.concat([s.target]), CONFIG.marchSpeed, signal, function (t) {
      MapView.focus(Pawn.getPos());
      setYear(Math.round(fromYear + (s.year - fromYear) * t));
      setTimeline(i, i + 1, t);
    });
    setYear(s.year);
    hideBanner();
    MapView.hideRing();

    /* BATTLE + QUESTION */
    if (s.questions && s.questions.length) {
      if (s.type !== "interlude") {
        setState("BATTLE");
        await Battle.play(s.type, s.target, CONFIG.battleMs, signal, { siege: !!s.siege });
      }
      var won = await askQuestions(s, i, signal);
      if (!won) return false;
    } else {
      await wait(300, signal);
    }

    /* CONQUEST_TRANSITION */
    setState("CONQUEST_TRANSITION");
    await MapView.reveal(s.map, s.target, CONFIG.transitionMs, signal);
    setRuler(s.ruler);
    setTimeline(i + 1, i + 1);
    game.st.passed = s.year;
    var last = i === STAGES.length - 1;
    if ((s.type === "battle" || s.type === "peace") && !last) {
      MapView.plantFlag(s.target, s.year);
      Battle.conquer(s.target, s.type === "peace" ? "BARIŞLA KATILDI" : "FETHEDİLDİ");
      await wait(1100, signal);
    }
    if (last) return true;

    /* STAGE_INFO */
    await stageInfo(s, STAGES[i + 1], signal);
    return true;
  }

  /** Haritada işaretleme: ferman kenara çekilir, oyuncu haritaya dokunur. Dönen: {ok, p} */
  function askMapClick(q, signal) {
    return new Promise(function (resolve, reject) {
      $("mapAskText").textContent = q.q;
      MapView.setFitAll(true, true); // telefonda haritanın tamamı görünsün
      document.body.classList.add("map-asking");
      Ferman.peek(true);
      var vp = $("viewport");
      function done(p) {
        cleanup();
        var dx = p.x - q.at.x, dy = p.y - q.at.y, r = q.r || 80;
        resolve({ ok: dx * dx + dy * dy <= r * r, p: p });
      }
      function onClick(e) { done(MapView.toMap(e.clientX, e.clientY)); }
      function onKey(e) { if (game.debug && e.key.toLocaleLowerCase("tr") === "n") { e.preventDefault(); done({ x: q.at.x, y: q.at.y }); } }
      function cleanup() {
        vp.removeEventListener("click", onClick); document.removeEventListener("keydown", onKey);
        document.body.classList.remove("map-asking");
      }
      vp.addEventListener("click", onClick);
      document.addEventListener("keydown", onKey);
      signal.addEventListener("abort", function () { cleanup(); Ferman.peek(false); MapView.setFitAll(false); reject(signal.reason); }, { once: true });
    });
  }

  async function askQuestions(s, i, signal) {
    var qs = pickQuestions(s);
    var total = qs.length;
    var wrongHere = 0;
    await Ferman.open("FERMAN – " + s.year + " " + s.place);
    for (var k = 0; ; k++) {
      if (k >= total) {
        if (isGlobal() && game.lives > 0) k = 0; // global modda sorular biterse başa dön
        else break;
      }
      var q = qs[k % total];
      var qt = q.type || "text";
      var attempt = wrongHere; // bu duraktaki kaçıncı deneme (0 tabanlı)
      var disp = dispAnswer(q);
      var choices = choicesFor(q);
      setState("QUESTION");
      Ferman.setQuestion(q.q, Math.min(attempt + 1, total), total, choices,
        qt === "map" ? "map" : qt === "order" ? "order" : game.diff === "kolay" ? "choice" : "text");
      if (isGlobal()) Ferman.setSeals(3, 3 - game.lives);
      else Ferman.setSeals(total, wrongHere);
      if (window.Speech) Speech.say(Ferman.speechText());

      var ans = await Ferman.ask(signal);
      var skipped = ans === "__SKIP__";
      var ok, yourText = ans;
      if (skipped) ok = true;
      else if (qt === "map") {
        // ans === "__MAP__": oyuncu "Haritada işaretle"ye bastı
        var res = await askMapClick(q, signal);
        ok = res.ok;
        MapView.mark(res.p, ok ? "ok" : "bad");
        MapView.mark(q.at, "answer", q.r || 80, q.a);
        SFX.play("seal");
        await wait(1500, signal);
        Ferman.peek(false);
        MapView.clearMarks();
        MapView.setFitAll(false, true);
        yourText = ok ? q.a : "haritada başka bir yer";
        game.st.mapAsked++; if (ok) game.st.mapOk++;
      } else if (qt === "order") {
        // ans: seçilen sıradaki madde metinleri
        var want = q.items.slice().sort(function (x, y) { return x.y - y.y; }).map(function (it) { return it.t; });
        ok = ans.join("|") === want.join("|");
        yourText = ans.join(" → ");
        Ferman.markOrder(want);
        game.st.orderAsked++; if (ok) game.st.orderOk++;
      } else {
        ok = Ferman.lastWasChoice() ? ans === disp : Answer.check(ans, q.answers);
      }
      var half = game.diff === "kolay" || Ferman.hintUsed();
      if (Ferman.hintUsed()) game.st.hints++;
      var why = q.why || s.info;
      if (!skipped) game.answered++;
      if (attempt === 0 && game.st.first[s.year] == null) game.st.first[s.year] = ok && !skipped;

      if (!skipped && qt === "text") { if (ok) Store.Mistakes.remove(s.year, q.q); else Store.Mistakes.add(s.year, q.q); }
      if (ok) {
        setState("CORRECT");
        var pts = skipped ? 0 : (POINTS[attempt] != null ? POINTS[attempt] : 10);
        if (half) pts = Math.round(pts / 2);
        if (!skipped) game.correct++;
        SFX.play("correct");
        Battle.vignette("good");
        Ferman.showResult(true,
          "<div class='fb-answer'>Cevap: <b>" + esc(disp) + "</b></div>" +
          "<div class='fb-info'>" + esc(why) + "</div>" +
          "<div class='fb-points'>" + (skipped ? "(Atlandı – geliştirici modu)" : "+" + pts + " puan") + "</div>", disp);
        if (window.Speech) Speech.say("Doğru! " + why);
        setScore(game.score + pts);
        var label = s.type === "defeat" ? "Devam" : s.type === "peace" ? "Topraklara Kat" : s.type === "interlude" ? "Devam" : (i === STAGES.length - 1 ? "Fethet!" : "Fethet");
        await Ferman.action(label, signal);
        await Ferman.close();
        return true;
      }

      /* WRONG */
      setState("WRONG");
      SFX.play("wrong");
      Battle.vignette("bad"); Battle.shake("shake");
      wrongHere++;
      if (isGlobal()) game.lives--;
      Ferman.loseSeal();
      game.review.push({ year: s.year, place: s.place, q: q.q, a: disp, your: yourText, why: why });
      var out = isGlobal() ? game.lives <= 0 : wrongHere >= total;
      Ferman.showResult(false, "<div class='your-answer'>Senin cevabın: " + esc(yourText) + "</div><div class='fb-answer'>Doğru cevap: <b>" + esc(disp) + "</b></div>" +
        "<div class='fb-info'>" + esc(why) + "</div>" +
        (out ? "<div class='fb-info'><b>Hakların tükendi.</b></div>" : ""), disp);
      if (window.Speech) Speech.say("Yanlış. Doğru cevap: " + disp + ". " + why);
      if (out) {
        await Ferman.action("Devam", signal, 0, "red");
        await Ferman.close();
        return false;
      }
      await Ferman.action("Sıradaki Soru", signal, CONFIG.wrongDelayMs || 0, "red");
    }
    await Ferman.close();
    return false;
  }

  function statusText(s) {
    switch (s.type) {
      case "peace": return s.place + " barış yoluyla Osmanlı topraklarına katıldı";
      case "defeat": return s.place + " – ağır yenilgi";
      case "interlude": return s.place;
      default: return s.place + " fethedildi";
    }
  }

  async function stageInfo(s, next, signal) {
    setState("STAGE_INFO");
    var c = $("infoCard");
    c.className = "card-overlay open type-" + s.type;
    $("icYear").textContent = s.year;
    $("icEvent").textContent = statusText(s);
    $("icRuler").textContent = s.ruler;
    $("icInfo").textContent = s.type === "interlude" ? s.info : "";
    $("icInfo").style.display = s.type === "interlude" ? "" : "none";
    $("icNext").textContent = next ? next.year + " – " + (next.march || next.place) : "";
    var bar = $("icBar");
    bar.style.transform = "scaleX(0)";
    var btn = $("icBtn");
    setTimeout(function () { btn.focus(); }, 60);
    var ms = s.type === "interlude" ? CONFIG.infoCardMs * 1.4 : CONFIG.infoCardMs;
    await waitClick(btn, signal, ms, function (t) { bar.style.transform = "scaleX(" + t + ")"; });
    c.classList.remove("open");
    await wait(250, signal);
  }

  /* ---------- oyun sonu ---------- */
  function fmtTime(ms) {
    var s = Math.round(ms / 1000), m = Math.floor(s / 60);
    return m + " dk " + (s % 60 < 10 ? "0" : "") + (s % 60) + " sn";
  }
  /* ---------- Öğrendiklerin ---------- */
  var reviewBack = "victory";
  function reviewLabel() { return "Öğrendiklerin" + (game.review.length ? " (" + game.review.length + ")" : ""); }
  function showReview(from) {
    reviewBack = from;
    var list = $("reviewList"), h = "";
    if (!game.review.length) {
      h = "<p class='review-empty'>Bu seferde hiç yanlış cevabın yok. Tebrikler!</p>";
    } else {
      game.review.forEach(function (r) {
        h += "<li><div class='rv-head'><span class='rv-year'>" + r.year + "</span> " + esc(r.place) + "</div>" +
          "<div class='rv-q'>" + esc(r.q) + "</div>" +
          "<div class='rv-a'>Doğru cevap: <b>" + esc(r.a) + "</b> <span class='rv-your'>(senin cevabın: " + esc(r.your) + ")</span></div>" +
          "<div class='rv-why'>" + esc(r.why) + "</div></li>";
      });
      h = "<ol>" + h + "</ol>";
    }
    list.innerHTML = h;
    list.scrollTop = 0;
    $("reviewPractice").style.display = Practice.count() ? "" : "none";
    showScreen("review");
  }

  /** Hakların bitince: savaş kaybedilir, harita kararır */
  async function defeatFx(i, signal) {
    var s = STAGES[i];
    setState("CINEMATIC");
    Battle.smoke(s.target, 7, true);
    Battle.flash("rgba(150,0,0,.5)"); Battle.shake("shake-hard");
    SFX.play("break"); SFX.play("boom");
    document.body.classList.add("defeat-fade");
    await wait(1500, signal);
  }
  function gameOver(i) {
    setState("GAME_OVER");
    var s = STAGES[i];
    $("goYear").textContent = s.year + " – " + s.place;
    $("goScore").textContent = game.score;
    $("goResume").style.display = "";
    $("goReview").textContent = reviewLabel();
    var fin = finishGame(false);
    renderBadges($("goBadges"), fin.fresh);
    showScreen("gameover");
    SFX.play("break");
  }
  async function victory(signal) {
    setState("VICTORY");
    var s = STAGES[STAGES.length - 1];
    MapView.focus(s.target, true);
    MapView.plantFlag({ x: s.target.x + 45, y: s.target.y + 45 }, "victory", true);
    SFX.play("fanfare");
    Battle.conquer(s.target, "İSTANBUL FETHEDİLDİ");
    Battle.fireworks(s.target, 9, 520);
    await wait(3900, signal);
    var ratio = game.answered ? Math.round(game.correct / game.answered * 100) : 100;
    $("vScore").textContent = game.score;
    $("vRatio").textContent = "%" + ratio + " (" + game.correct + "/" + game.answered + ")";
    $("vTime").textContent = fmtTime(Date.now() - game.t0);
    $("vReview").textContent = reviewLabel();
    var fin = finishGame(true);
    $("vRank").textContent = fin.rank ? "Şeref Defteri'nde " + fin.rank + ". sıradasın!" : "";
    renderBadges($("vBadges"), fin.fresh);
    Store.Save.clear();
    showScreen("victory");
  }


  /* ---------- kalıcı kayıt (tarayıcı kapanınca kaldığı yerden devam) ---------- */
  function saveGame(i) {
    if (i <= 0) return; // ilk durakta kaydedilecek ilerleme yok
    Store.Save.save({
      stage: i, score: game.score, correct: game.correct, answered: game.answered, review: game.review,
      elapsed: Date.now() - game.t0, diff: game.diff, st: game.st, who: Store.Profile.key(), mode: CONFIG.mode
    });
  }
  function refreshContinue() {
    var sv = Store.Save.load(), b = $("btnContinue");
    var ok = sv && sv.stage > 0 && sv.stage < STAGES.length && sv.who === Store.Profile.key();
    b.hidden = !ok;
    if (ok) $("contInfo").textContent = STAGES[sv.stage].year + " · " + STAGES[sv.stage].place;
  }
  function continueSaved() {
    var sv = Store.Save.load();
    if (!sv) return;
    game.score = sv.score; game.correct = sv.correct; game.answered = sv.answered; game.review = sv.review || [];
    game.st = sv.st || newStats(); game.t0 = Date.now() - (sv.elapsed || 0);
    if (sv.diff) setDiff(sv.diff);
    startGame(sv.stage, true);
  }

  /* ---------- oyun sonu: sonuç kaydı, şeref defteri, rozetler ---------- */
  function stageYears(a, b) { return STAGES.filter(function (s) { return s.year >= a && s.year <= b && s.questions && s.questions.length; }).map(function (s) { return s.year; }); }
  function allFirst(years) { return years.every(function (y) { return game.st.first[y] === true; }); }
  function finishGame(done) {
    var st = game.st || newStats(), secs = Math.round((Date.now() - game.t0) / 1000);
    var wrongTopics = game.review.map(function (r) { return r.year + " " + r.q; });
    Store.Results.add({ type: "oyun", diff: game.diff, score: game.score, correct: game.correct, total: game.answered,
      reached: st.reached, secs: secs, done: done, wrong: wrongTopics, mode: CONFIG.mode });
    var rank = Store.Scores.add({ name: Store.Profile.label(), score: game.score, diff: game.diff, secs: secs, done: done, reached: st.reached });
    var ids = [];
    if (allFirst(stageYears(1326, 1354))) ids.push("kurulus");
    if (allFirst(stageYears(1354, 1389))) ids.push("rumeli");
    if ((st.passed || 0) >= 1413) ids.push("fetret");
    if (done) {
      ids.push("fatih");
      if (!game.review.length) ids.push("hatasiz");
      if (game.diff === "zor") { ids.push("zor"); if (!st.hints) ids.push("ipucusuz"); }
    }
    if (st.mapAsked >= 3 && st.mapOk === st.mapAsked) ids.push("harita");
    if (st.orderAsked >= 2 && st.orderOk === st.orderAsked) ids.push("kronoloji");
    var fresh = Store.Badges.award(ids);
    game.last = { done: done, secs: secs, rank: rank, fresh: fresh, date: new Date(), stats: st,
      score: game.score, correct: game.correct, answered: game.answered, review: game.review.slice(), diff: game.diff };
    return game.last;
  }
  function renderBadges(el, ids) {
    if (!ids || !ids.length) { el.innerHTML = ""; el.style.display = "none"; return; }
    el.style.display = "";
    el.innerHTML = "<span class='bs-label'>Yeni rozet" + (ids.length > 1 ? "ler" : "") + ":</span>" + ids.map(function (id) {
      var d = Store.Badges.def(id);
      return d ? "<span class='badge on' title='" + esc(d.desc) + "'><i>" + d.icon + "</i>" + esc(d.name) + "</span>" : "";
    }).join("");
  }

  /* ---------- rapor (öğretmen için yazdırılabilir) ---------- */
  var reportBack = "victory";
  function showReport(from) {
    reportBack = from;
    var L = game.last;
    if (!L) return;
    var p = Store.Profile.get();
    var ratio = L.answered ? Math.round(L.correct / L.answered * 100) : 0;
    var pre = Store.Results.lastOf("on"), post = Store.Results.lastOf("son");
    var h = "<header class='rp-head'><img src='assets/img/tugra.png' alt=''><div><h2>Kuruluştan Fethe · Oyun Raporu</h2>" +
      "<p>" + esc(Store.fmtDate(L.date.toISOString())) + "</p></div></header>";
    h += "<table class='tbl rp-info'>" +
      "<tr><th>Öğrenci</th><td>" + esc(p.name || "Misafir") + "</td><th>Sınıf</th><td>" + esc(p.cls || "—") + "</td></tr>" +
      "<tr><th>Zorluk</th><td>" + (L.diff === "zor" ? "Zor (yazılı cevap)" : "Kolay (şıklı)") + "</td><th>Sonuç</th><td>" + (L.done ? "İstanbul fethedildi" : "Sefer yarım kaldı (" + L.stats.reached + ")") + "</td></tr>" +
      "<tr><th>Puan</th><td>" + L.score + "</td><th>Doğru oranı</th><td>%" + ratio + " (" + L.correct + "/" + L.answered + ")</td></tr>" +
      "<tr><th>Süre</th><td>" + fmtTime(L.secs * 1000) + "</td><th>Şık ipucu</th><td>" + (L.stats.hints || 0) + " kez</td></tr>" +
      "<tr><th>Harita soruları</th><td>" + L.stats.mapOk + " / " + L.stats.mapAsked + "</td><th>Sıralama soruları</th><td>" + L.stats.orderOk + " / " + L.stats.orderAsked + "</td></tr>" +
      (pre || post ? "<tr><th>Ön test</th><td>" + (pre ? pre.correct + " / " + pre.total : "—") + "</td><th>Son test</th><td>" + (post ? post.correct + " / " + post.total : "—") + "</td></tr>" : "") +
      "</table>";
    // dönemlere göre ilk denemede doğru
    var periods = [["Kuruluş (1326–1354)", 1326, 1354], ["Rumeli'de ilerleme (1362–1389)", 1362, 1389], ["Yıldırım ve Ankara (1397–1402)", 1397, 1402],
      ["Fetret ve toparlanma (1403–1416)", 1403, 1416], ["II. Murad ve fetih (1425–1453)", 1425, 1453]];
    h += "<h3>Dönemlere göre ilk denemede doğru</h3><table class='tbl rp-periods'>";
    periods.forEach(function (pr) {
      var ys = stageYears(pr[1], pr[2]), seen = ys.filter(function (y) { return L.stats.first[y] != null; });
      var okN = seen.filter(function (y) { return L.stats.first[y]; }).length;
      var pct = seen.length ? Math.round(okN / seen.length * 100) : null;
      h += "<tr><th>" + pr[0] + "</th><td>" + (seen.length ? okN + " / " + seen.length : "ulaşılmadı") + "</td><td class='rp-bar'>" +
        (pct != null ? "<i style='width:" + pct + "%'></i>" : "") + "</td></tr>";
    });
    h += "</table>";
    h += "<h3>Tekrar edilmesi gereken konular</h3>";
    if (!L.review.length) h += "<p>Hiç yanlış cevap yok.</p>";
    else {
      h += "<ol class='rp-wrong'>";
      L.review.forEach(function (r) {
        h += "<li><b>" + r.year + " " + esc(r.place) + ":</b> " + esc(r.q) + " <span>Doğru cevap: <b>" + esc(r.a) + "</b></span></li>";
      });
      h += "</ol>";
    }
    var earned = Store.Badges.earned();
    if (earned.length) h += "<h3>Rozetler</h3><p>" + earned.map(function (id) { var d = Store.Badges.def(id); return d ? d.icon + " " + esc(d.name) : ""; }).join(" · ") + "</p>";
    h += "<p class='rp-sign'>Öğretmen imzası: ____________________</p>";
    $("reportBody").innerHTML = h;
    $("reportBody").scrollTop = 0;
    showScreen("report");
  }

  /* ---------- şeref defteri ---------- */
  function showScores() {
    var list = Store.Scores.all(), h = "<tr><th>#</th><th>Öğrenci</th><th>Puan</th><th>Zorluk</th><th>Durak</th><th>Tarih</th></tr>";
    if (!list.length) h += "<tr><td colspan='6' class='empty'>Henüz kayıt yok. İlk sen ol!</td></tr>";
    list.forEach(function (r, i) {
      h += "<tr" + (i < 3 ? " class='top" + (i + 1) + "'" : "") + "><td>" + (i + 1) + "</td><td>" + esc(r.name) + "</td><td><b>" + r.score + "</b></td><td>" +
        (r.diff === "zor" ? "Zor" : "Kolay") + "</td><td>" + (r.done ? "1453 ★" : r.reached) + "</td><td>" + esc(Store.fmtDate(r.date).split(" ")[0]) + "</td></tr>";
    });
    $("scoreTable").innerHTML = h;
    var have = Store.Badges.earned();
    $("badgeWho").textContent = "· " + Store.Profile.label();
    $("badgeGrid").innerHTML = Store.Badges.DEFS.map(function (d) {
      var on = have.indexOf(d.id) >= 0;
      return "<div class='badge-card" + (on ? " on" : "") + "'><i>" + d.icon + "</i><b>" + esc(d.name) + "</b><small>" + esc(d.desc) + "</small></div>";
    }).join("");
    showScreen("scores");
  }

  /* ---------- öğretmen ekranı ---------- */
  function showTeacher() {
    var list = Store.Results.all().slice().reverse();
    var h = "<tr><th>Tarih</th><th>Öğrenci</th><th>Sınıf</th><th>Tür</th><th>Sonuç</th><th>Ayrıntı</th></tr>";
    if (!list.length) h += "<tr><td colspan='6' class='empty'>Henüz kayıt yok.</td></tr>";
    list.forEach(function (r) {
      var res = r.type === "oyun" ? r.score + " puan · %" + (r.total ? Math.round(r.correct / r.total * 100) : 0) : r.correct + " / " + r.total;
      var det = r.type === "oyun" ? (r.done ? "Bitirdi" : "Yarım: " + r.reached) + " · " + (r.diff === "zor" ? "Zor" : "Kolay") : "";
      h += "<tr><td>" + esc(Store.fmtDate(r.date)) + "</td><td>" + esc(r.name) + "</td><td>" + esc(r.cls || "") + "</td><td>" +
        (Store.TYPE_NAMES[r.type] || r.type) + "</td><td>" + res + "</td><td>" + det + "</td></tr>";
    });
    $("tTable").innerHTML = h;
    // özet: öğrenci başına son ön/son test
    var byStu = {};
    Store.Results.all().forEach(function (r) {
      if (r.type !== "on" && r.type !== "son") return;
      var k = (r.name || "").toLocaleLowerCase("tr") + "|" + (r.cls || "").toLocaleLowerCase("tr");
      byStu[k] = byStu[k] || {}; byStu[k][r.type] = r;
    });
    var pairs = Object.keys(byStu).map(function (k) { return byStu[k]; }).filter(function (x) { return x.on && x.son; });
    var sum = "<b>" + list.length + "</b> kayıt";
    if (pairs.length) {
      var avg = function (t) { return pairs.reduce(function (a, x) { return a + x[t].correct / x[t].total * 100; }, 0) / pairs.length; };
      var a1 = avg("on"), a2 = avg("son");
      sum += " · Ön ve son testi olan <b>" + pairs.length + "</b> öğrenci: ön test ortalaması <b>%" + Math.round(a1) + "</b>, son test ortalaması <b>%" + Math.round(a2) +
        "</b> (" + (a2 >= a1 ? "+" : "") + Math.round(a2 - a1) + " puan)";
    }
    $("tSummary").innerHTML = sum;
    showScreen("teacher");
  }

  /* ---------- ayarlar ---------- */
  function applySettings() {
    var S = Store.Settings.all();
    document.body.classList.remove("fs-2", "fs-3");
    if (S.font > 1) document.body.classList.add("fs-" + S.font);
    document.body.classList.toggle("cb", !!S.cb);
    document.body.classList.toggle("rotate-ok", !!S.rotateOk);
    CONFIG.music = !!S.music;
    if (S.mode === "global" || S.mode === "perStage") CONFIG.mode = S.mode;
    SFX.music(musicFor(game.state), true);
    var vals = { sound: SFX.isMuted() ? "0" : "1", music: S.music ? "1" : "0", tts: S.tts ? "1" : "0", font: String(S.font), cb: S.cb ? "1" : "0", mode: CONFIG.mode };
    document.querySelectorAll(".seg").forEach(function (g) {
      var v = vals[g.getAttribute("data-set")];
      g.querySelectorAll("button").forEach(function (b) { var on = b.getAttribute("data-v") === v; b.classList.toggle("on", on); b.setAttribute("aria-pressed", on ? "true" : "false"); });
    });
    var note = "";
    if (!Speech.supported()) note = "Bu tarayıcı sesli okumayı desteklemiyor.";
    else if (S.tts && !Speech.hasTurkish()) note = "Bu bilgisayarda Türkçe ses bulunamadı; okuma başka bir dilin sesiyle yapılabilir. Windows'ta Ayarlar → Saat ve dil → Konuşma bölümünden Türkçe ses eklenebilir.";
    $("ttsNote").textContent = note;
    $("ttsNote").style.display = note ? "" : "none";
  }
  function setSetting(key, v) {
    if (key === "sound") { if ((v === "0") !== SFX.isMuted()) SFX.toggle(); }
    else if (key === "font") Store.Settings.set("font", +v);
    else if (key === "mode") { Store.Settings.set("mode", v); }
    else Store.Settings.set(key, v === "1");
    applySettings();
    if (key === "tts" && v === "1") Speech.say("Sorular sesli okunacak.", true);
    setTimeout(layout, 30);
  }

  /* ---------- geliştirici modu ---------- */
  function setDebug(on) {
    game.debug = on;
    document.body.classList.toggle("debug", on);
    if (on) { MapView.drawDebug(); updateDebugBox(); }
  }
  function updateDebugBox(extra) {
    var s = STAGES[game.stage];
    $("debugBox").innerHTML =
      "<b>GELİŞTİRİCİ MODU</b> (D: kapat)<br>Durum: " + game.state + " · Durak: " + (game.stage + 1) + "/" + STAGES.length + (s ? " (" + s.year + ")" : "") +
      "<br>Haritaya tıkla → koordinat · N: soruyu atla" + (extra ? "<div class='dbg-coord'>" + extra + "</div>" : "");
  }

  /* ---------- test sayfası (?test=1) ---------- */
  function showTests() {
    var res = Answer.runTests();
    var pass = res.filter(function (r) { return r.ok; }).length;
    var h = "<h2>Cevap kontrolü testleri: " + pass + " / " + res.length + " başarılı</h2><table><tr><th></th><th>Girdi</th><th>Normal hali</th><th>Kabul edilenler</th><th>Beklenen</th><th>Sonuç</th></tr>";
    res.forEach(function (r) {
      h += "<tr class='" + (r.ok ? "ok" : "bad") + "'><td>" + (r.ok ? "✔" : "✘") + "</td><td>" + esc(r.input) + "</td><td><code>" + esc(r.norm) +
        "</code></td><td>" + esc(r.answers.join(", ")) + "</td><td>" + (r.expected ? "doğru" : "yanlış") + "</td><td>" + (r.got ? "doğru" : "yanlış") + "</td></tr>";
    });
    // veri tutarlılığı: her kabul edilen yazım kendi listesiyle eşleşmeli
    var dataErr = [];
    STAGES.forEach(function (s) {
      (s.questions || []).forEach(function (q) {
        if (q.type === "map") { if (!q.at || !q.a) dataErr.push(s.year + ": harita sorusunda at/a eksik → " + q.q); return; }
        if (q.type === "order") {
          var ys = (q.items || []).map(function (it) { return it.y; });
          if (ys.length < 3 || ys.some(function (y, k) { return ys.indexOf(y) !== k; })) dataErr.push(s.year + ": sıralama sorusunda en az 3 farklı yıl olmalı → " + q.q);
          return;
        }
        q.answers.forEach(function (a) { if (!Answer.check(a, q.answers)) dataErr.push(s.year + ": " + a); });
        (q.choices || []).forEach(function (c) { if (Answer.check(c, q.answers)) dataErr.push(s.year + ": şık doğru cevapla eşleşiyor → " + c); });
        if (!q.choices || q.choices.length < 3) dataErr.push(s.year + ": şık eksik → " + q.q);
      });
    });
    var as = Assess.resolve();
    as.missing.forEach(function (m) { dataErr.push("ön/son test sorusu bulunamadı → " + m); });
    h += "</table><p>Veri kontrolü: " + (dataErr.length ? "<b class='bad'>Sorunlu: " + esc(dataErr.join(", ")) + "</b>" : "bütün cevaplar geçerli ✔") + "</p>";
    h += "<button class='btn btn-seal' id='testClose'>Kapat</button>";
    var p = $("testPanel");
    p.innerHTML = h; p.classList.add("open");
    $("testClose").onclick = function () { p.classList.remove("open"); };
    console.log("Cevap testleri:", pass + "/" + res.length, res.filter(function (r) { return !r.ok; }));
  }

  /* ---------- olaylar ---------- */
  function bind() {
    $("btnStart").onclick = function () { SFX.unlock(); SFX.play("click"); saveProfile(); startGame(0); };
    $("btnHowto").onclick = function () { SFX.play("click"); showScreen("howto"); };
    $("btnHowtoBack").onclick = function () { SFX.play("click"); showScreen("menu"); };
    $("btnAbout").onclick = function () { SFX.play("click"); showScreen("about"); };
    $("btnAboutBack").onclick = function () { SFX.play("click"); showScreen("menu"); };
    document.querySelectorAll(".diff-btn").forEach(function (b) {
      b.onclick = function () { SFX.play("click"); setDiff(b.getAttribute("data-diff")); };
    });
    $("goReview").onclick = function () { SFX.play("click"); showReview("gameover"); };
    $("goReport").onclick = function () { SFX.play("click"); showReport("gameover"); };
    $("vReport").onclick = function () { SFX.play("click"); showReport("victory"); };
    $("reportBack").onclick = function () { SFX.play("click"); showScreen(reportBack); };
    $("reportPrint").onclick = function () { if (window.AndroidBridge) AndroidBridge.print(); else window.print(); };
    $("btnContinue").onclick = function () { SFX.unlock(); SFX.play("click"); continueSaved(); };
    $("btnSettings").onclick = function () { SFX.play("click"); applySettings(); showScreen("settings"); };
    $("settingsBack").onclick = function () { SFX.play("click"); showScreen("menu"); };
    document.querySelectorAll(".seg button").forEach(function (b) {
      b.onclick = function () { SFX.unlock(); setSetting(b.parentNode.getAttribute("data-set"), b.getAttribute("data-v")); SFX.play("click"); };
    });
    $("btnAssess").onclick = function () { SFX.play("click"); saveProfile(); Assess.open(); };
    $("btnPractice").onclick = function () { SFX.play("click"); saveProfile(); Practice.open(); };
    $("btnEnc").onclick = function () { SFX.play("click"); Encyclopedia.open(); };
    $("reviewPractice").onclick = function () { SFX.play("click"); Practice.openMistakes(); };
    $("btnScores").onclick = function () { SFX.play("click"); saveProfile(); showScores(); };
    $("scoresBack").onclick = function () { SFX.play("click"); showScreen("menu"); };
    $("btnTeacher").onclick = function () { SFX.play("click"); showTeacher(); };
    $("teacherBack").onclick = function () { SFX.play("click"); showScreen("menu"); };
    $("tCsv").onclick = function () {
      var d = new Date(), f = "kurulustan-fethe-sonuclar-" + d.getFullYear() + "-" + (d.getMonth() + 1) + "-" + d.getDate() + ".csv";
      Store.download(f, Store.toCSV());
    };
    $("tClear").onclick = function () {
      if (!confirm("Bu bilgisayardaki bütün test ve oyun sonuçları, şeref defteri ve rozetler silinsin mi? Bu işlem geri alınamaz.")) return;
      Store.Results.clear(); Store.Scores.clear(); Store.Badges.clear(); showTeacher();
    };
    $("rotateOk").onclick = function () { Store.Settings.set("rotateOk", true); applySettings(); };
    ["plName", "plCls"].forEach(function (id) {
      $(id).addEventListener("input", saveProfile);
      $(id).addEventListener("keydown", function (e) { if (e.key === "Enter") { e.preventDefault(); $("btnStart").click(); } });
    });
    $("vReview").onclick = function () { SFX.play("click"); showReview("victory"); };
    $("reviewBack").onclick = function () { SFX.play("click"); showScreen(reviewBack); };
    document.querySelectorAll(".js-sound").forEach(function (b) {
      b.onclick = function (e) { e.stopPropagation(); SFX.unlock(); SFX.toggle(); };
    });
    document.addEventListener("soundchange", updateSoundButtons);
    $("hudMenu").onclick = function () { SFX.play("click"); goMenu(); };
    $("goRetry").onclick = function () { startGame(0); };
    $("goResume").onclick = function () {
      if (game.snap) { game.score = game.snap.score; game.correct = game.snap.correct; game.answered = game.snap.answered; }
      startGame(game.stage, true);
    };
    $("goMenu").onclick = goMenu;
    $("vReplay").onclick = function () { startGame(0); };
    $("vMenu").onclick = goMenu;

    $("viewport").addEventListener("click", function (e) {
      if (!game.debug) return;
      var p = MapView.toMap(e.clientX, e.clientY);
      console.log("{x: " + p.x + ", y: " + p.y + "}");
      MapView.markDebugClick(p);
      updateDebugBox("{x: " + p.x + ", y: " + p.y + "}");
      try { if (navigator.clipboard) navigator.clipboard.writeText("{x: " + p.x + ", y: " + p.y + "}").catch(function () {}); } catch (err) { /* yok say */ }
    });

    document.addEventListener("keydown", function (e) {
      var t = e.target, typing = t && (t.tagName === "INPUT" || t.tagName === "TEXTAREA");
      if (e.key === "Escape") {
        e.preventDefault();
        if (game.state === "MENU") { if (!$("menu").classList.contains("open")) showScreen("menu"); return; }
        if ($("review").classList.contains("open")) { showScreen(reviewBack); return; }
        if ($("report").classList.contains("open")) { showScreen(reportBack); return; }
        goMenu();
        return;
      }
      if (e.ctrlKey || e.metaKey || e.altKey) return;
      var k = e.key.toLocaleLowerCase("tr");
      if (k === "d" && !typing) { setDebug(!game.debug); return; }
      if (k === "n" && game.debug && Ferman.isAsking() && (!typing || !t.value)) {
        e.preventDefault();
        Ferman.skip();
        return;
      }
      // Bilgi kartında Enter = Devam
      if (e.key === "Enter" && game.state === "STAGE_INFO" && !typing && t !== $("icBtn")) { e.preventDefault(); $("icBtn").click(); }
    });

    window.addEventListener("resize", layout);

    /* Android uygulamasında telefonun "Geri" tuşu (android/ klasörü). false dönerse uygulama çıkışı sorar. */
    window.__androidBack = function () {
      var esc = function () { document.dispatchEvent(new KeyboardEvent("keydown", { key: "Escape", bubbles: true })); };
      if (window.Intro && Intro.isPlaying()) { esc(); return true; }
      if (game.state === "MENU" && $("menu").classList.contains("open")) return false;
      var inGame = ["MENU", "GAME_OVER", "VICTORY"].indexOf(game.state) < 0;
      if (inGame && !confirm("Ana menüye dönülsün mü?\nGeçtiğin duraklar kaydedildi; \"Devam Et\" ile sürdürebilirsin.")) return true;
      esc();
      return true;
    };
  }

  function saveProfile() {
    Store.Profile.set($("plName").value, $("plCls").value);
    refreshContinue();
  }

  function setDiff(d) {
    game.diff = d === "zor" ? "zor" : "kolay";
    try { localStorage.setItem("kf_diff", game.diff); } catch (e) { /* yok say */ }
    document.querySelectorAll(".diff-btn").forEach(function (b) {
      var on = b.getAttribute("data-diff") === game.diff;
      b.classList.toggle("on", on); b.setAttribute("aria-pressed", on ? "true" : "false");
    });
  }

  function init() {
    MapView.init($("stage"));
    Pawn.init($("stage"));
    Battle.init($("stage"), $("shake"), $("flash"));
    Ferman.init();
    buildTimeline();
    bind();
    var prof = Store.Profile.get();
    $("plName").value = prof.name; $("plCls").value = prof.cls;
    Assess.init({ showScreen: showScreen, renderBadges: renderBadges });
    Practice.init({ showScreen: showScreen, home: goMenu });
    Encyclopedia.init({ showScreen: showScreen });
    applySettings();
    document.addEventListener("soundchange", applySettings);
    setDiff(game.diff);
    updateSoundButtons();
    layout();
    // yazı tipleri / kaydırma çubukları sonrası tekrar ölç
    setTimeout(layout, 50);

    var params = new URLSearchParams(location.search);
    if (params.get("debug") === "1") setDebug(true);
    if (params.get("diff")) setDiff(params.get("diff"));
    goMenu();
    if (params.get("test") === "1") showTests();

    // Geliştirici kısayolu: ?stage=1402 ya da ?stage=11 (1 tabanlı sıra)
    var st = params.get("stage");
    if (st) {
      var n = parseInt(st, 10), idx = -1;
      STAGES.forEach(function (s, i) { if (s.year === n) idx = i; });
      if (idx < 0 && n >= 1 && n <= STAGES.length) idx = n - 1;
      if (idx >= 0) {
        game.score = 0; game.correct = 0; game.answered = 0; game.t0 = Date.now(); game.st = newStats();
        startGame(idx, true);
      }
    }

    window.__game = game; // test ve hata ayıklama için
  }

  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", init);
  else init();
})();
