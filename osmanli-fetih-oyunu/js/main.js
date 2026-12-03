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
    review: []       // yanlış cevaplanan sorular (oyun sonunda "Öğrendiklerin" ekranı)
  };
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
    return list.slice(0, CONFIG.questionsPerStage);
  }
  function choicesFor(q) {
    if (!q.choices || !q.choices.length) return null;
    return shuffle([q.a || q.answers[0]].concat(q.choices.slice(0, 3)));
  }

  var MUSIC_FOR = { MENU: "menu", GAME_OVER: "menu", VICTORY: "zafer" };
  function setState(s) {
    game.state = s;
    document.body.setAttribute("data-state", s);
    SFX.music(MUSIC_FOR[s] || "sefer");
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
    var tlH = $("timeline").offsetHeight;
    var s = Math.min(vw / 1536, (vh - tlH) / 1024);
    var side = (vw - 1536 * s) / 2;
    var topMode = side < 150;
    document.body.classList.toggle("hud-top", topMode);
    document.body.classList.toggle("hud-side", !topMode);
    var topH = topMode ? 52 : 0;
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
  var SCREENS = ["menu", "howto", "about", "gameover", "victory", "review"];
  function showScreen(id) {
    SCREENS.forEach(function (s) { $(s).classList.toggle("open", s === id); });
    document.body.classList.toggle("in-menu", id === "menu" || id === "howto" || id === "about");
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
    MapView.setMap(START.map);
    MapView.clearFlags();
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
    Pawn.show(true);
    if (game.debug) MapView.drawDebug();
    if (fromStage === 0) {
      game.score = 0; game.correct = 0; game.answered = 0; game.t0 = Date.now(); game.review = [];
      game.lives = CONFIG.questionsPerStage; if (isGlobal()) game.lives = 3;
      setScore(0, true);
      MapView.clearFlags();
      await MapView.setMap(START.map);
      Pawn.setPos(START.pos);
      setYear(START.year); setRuler(START.ruler);
      setTimeline(0, 0);
    }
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
      if (isGlobal()) game.lives = 3;
      await MapView.setMap(prev.map);
      MapView.clearFlags(); // haritalar fethedilen yerlerin sancaklarını zaten gösteriyor
      Pawn.setPos(prev.target);
      setYear(prev.year); setRuler(prev.ruler);
      setScore(game.score, true);
      setTimeline(fromStage, fromStage);
    }

    for (var i = fromStage; i < STAGES.length; i++) {
      var ok = await runStage(i, signal);
      if (!ok) { gameOver(i); return; }
    }
    await victory(signal);
  }

  async function runStage(i, signal) {
    var s = STAGES[i];
    game.stage = i;
    game.snap = { score: game.score, correct: game.correct, answered: game.answered, review: game.review.length };

    /* MARCH */
    setState("MARCH");
    MapView.fadeFlags(); // önceki fethin sancağı kalkar; yeni harita kendi sancaklarını gösterir
    setTimeline(i, i + 1, 0);
    showBanner(s.year + " – " + (s.march || s.place));
    SFX.play("march");
    MapView.showRing(s.target);
    await wait(CONFIG.bannerMs, signal);
    var fromYear = game.year;
    await Pawn.walk(s.path.concat([s.target]), CONFIG.marchSpeed, signal, function (t) {
      setYear(Math.round(fromYear + (s.year - fromYear) * t));
      setTimeline(i, i + 1, t);
    });
    setYear(s.year);
    hideBanner();
    MapView.hideRing();

    /* BATTLE + QUESTION */
    if (s.type !== "interlude" && s.questions && s.questions.length) {
      setState("BATTLE");
      await Battle.play(s.type, s.target, CONFIG.battleMs, signal);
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
    var last = i === STAGES.length - 1;
    if ((s.type === "battle" || s.type === "peace") && !last) {
      MapView.plantFlag(s.target, s.year);
      Battle.burst(s.target, 24, Battle.GOLD, 4);
      SFX.play("seal");
    }
    if (last) return true;

    /* STAGE_INFO */
    await stageInfo(s, STAGES[i + 1], signal);
    return true;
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
      var attempt = wrongHere; // bu duraktaki kaçıncı deneme (0 tabanlı)
      setState("QUESTION");
      Ferman.setQuestion(q.q, Math.min(attempt + 1, total), total, choicesFor(q), game.diff === "kolay" ? "choice" : "text");
      if (isGlobal()) Ferman.setSeals(3, 3 - game.lives);
      else Ferman.setSeals(total, wrongHere);

      var ans = await Ferman.ask(signal);
      var skipped = ans === "__SKIP__";
      var disp = q.a || q.answers[0];
      var ok = skipped || (Ferman.lastWasChoice() ? ans === disp : Answer.check(ans, q.answers));
      var half = game.diff === "kolay" || Ferman.hintUsed();
      var why = q.why || s.info;
      if (!skipped) game.answered++;

      if (ok) {
        setState("CORRECT");
        var pts = skipped ? 0 : (POINTS[attempt] != null ? POINTS[attempt] : 10);
        if (half) pts = Math.round(pts / 2);
        if (!skipped) game.correct++;
        SFX.play("correct");
        Ferman.showResult(true,
          "<div class='fb-answer'>Cevap: <b>" + esc(disp) + "</b></div>" +
          "<div class='fb-info'>" + esc(why) + "</div>" +
          "<div class='fb-points'>" + (skipped ? "(Atlandı – geliştirici modu)" : "+" + pts + " puan") + "</div>", disp);
        setScore(game.score + pts);
        var label = s.type === "defeat" ? "Devam" : s.type === "peace" ? "Topraklara Kat" : (i === STAGES.length - 1 ? "Fethet!" : "Fethet");
        await Ferman.action(label, signal);
        await Ferman.close();
        return true;
      }

      /* WRONG */
      setState("WRONG");
      SFX.play("wrong");
      wrongHere++;
      if (isGlobal()) game.lives--;
      Ferman.loseSeal();
      game.review.push({ year: s.year, place: s.place, q: q.q, a: disp, your: ans, why: why });
      var out = isGlobal() ? game.lives <= 0 : wrongHere >= total;
      Ferman.showResult(false, "<div class='your-answer'>Senin cevabın: " + esc(ans) + "</div><div class='fb-answer'>Doğru cevap: <b>" + esc(disp) + "</b></div>" +
        "<div class='fb-info'>" + esc(why) + "</div>" +
        (out ? "<div class='fb-info'><b>Hakların tükendi.</b></div>" : ""), disp);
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
    showScreen("review");
  }

  function gameOver(i) {
    setState("GAME_OVER");
    var s = STAGES[i];
    $("goYear").textContent = s.year + " – " + s.place;
    $("goScore").textContent = game.score;
    $("goResume").style.display = "";
    $("goReview").textContent = reviewLabel();
    showScreen("gameover");
    SFX.play("break");
  }
  async function victory(signal) {
    setState("VICTORY");
    var s = STAGES[STAGES.length - 1];
    MapView.plantFlag({ x: s.target.x + 45, y: s.target.y + 45 }, "victory", true);
    SFX.play("fanfare");
    for (var k = 0; k < 4; k++) {
      Battle.burst({ x: s.target.x + (Math.random() - .5) * 200, y: s.target.y + (Math.random() - .5) * 80 }, 50, Battle.GOLD, 7);
      await wait(350, signal);
    }
    await wait(500, signal);
    var ratio = game.answered ? Math.round(game.correct / game.answered * 100) : 100;
    $("vScore").textContent = game.score;
    $("vRatio").textContent = "%" + ratio + " (" + game.correct + "/" + game.answered + ")";
    $("vTime").textContent = fmtTime(Date.now() - game.t0);
    $("vReview").textContent = reviewLabel();
    showScreen("victory");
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
        q.answers.forEach(function (a) { if (!Answer.check(a, q.answers)) dataErr.push(s.year + ": " + a); });
        (q.choices || []).forEach(function (c) { if (Answer.check(c, q.answers)) dataErr.push(s.year + ": şık doğru cevapla eşleşiyor → " + c); });
        if (!q.choices || q.choices.length < 3) dataErr.push(s.year + ": şık eksik → " + q.q);
      });
    });
    h += "</table><p>Veri kontrolü: " + (dataErr.length ? "<b class='bad'>Sorunlu: " + esc(dataErr.join(", ")) + "</b>" : "bütün cevaplar geçerli ✔") + "</p>";
    h += "<button class='btn btn-seal' id='testClose'>Kapat</button>";
    var p = $("testPanel");
    p.innerHTML = h; p.classList.add("open");
    $("testClose").onclick = function () { p.classList.remove("open"); };
    console.log("Cevap testleri:", pass + "/" + res.length, res.filter(function (r) { return !r.ok; }));
  }

  /* ---------- olaylar ---------- */
  function bind() {
    $("btnStart").onclick = function () { SFX.unlock(); SFX.play("click"); startGame(0); };
    $("btnHowto").onclick = function () { SFX.play("click"); showScreen("howto"); };
    $("btnHowtoBack").onclick = function () { SFX.play("click"); showScreen("menu"); };
    $("btnAbout").onclick = function () { SFX.play("click"); showScreen("about"); };
    $("btnAboutBack").onclick = function () { SFX.play("click"); showScreen("menu"); };
    document.querySelectorAll(".diff-btn").forEach(function (b) {
      b.onclick = function () { SFX.play("click"); setDiff(b.getAttribute("data-diff")); };
    });
    $("goReview").onclick = function () { SFX.play("click"); showReview("gameover"); };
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
        game.score = 0; game.correct = 0; game.answered = 0; game.t0 = Date.now();
        startGame(idx, true);
      }
    }

    window.__game = game; // test ve hata ayıklama için
  }

  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", init);
  else init();
})();
