/* intro.js – "Oyna"ya basınca açılan savaş temalı giriş animasyonu (yaklaşık 11 sn, "Geç" ile atlanır)
 * ve ana menüde süzülen kor/kıvılcım efekti. Dış dosya gerekmez: ordu siluetleri SVG ile çizilir,
 * sesler audio.js içinde sentezlenir. */
(function () {
  "use strict";

  /* ---------- kor / kıvılcım parçacıkları (canvas) ---------- */
  function Embers(canvas, opts) {
    opts = opts || {};
    var ctx = canvas.getContext("2d"), parts = [], raf = 0, on = false, bursts = [], dpr = 1;
    function size() {
      dpr = Math.min(2, window.devicePixelRatio || 1);
      canvas.width = Math.round(canvas.clientWidth * dpr) || 1;
      canvas.height = Math.round(canvas.clientHeight * dpr) || 1;
    }
    function spawn(initial) {
      var w = canvas.width, h = canvas.height;
      return {
        x: Math.random() * w, y: initial ? Math.random() * h : h + 10 * dpr,
        vx: (Math.random() - 0.5) * 0.4 * dpr, vy: -(0.4 + Math.random() * 1.3) * dpr * (opts.speed || 1),
        r: (0.8 + Math.random() * 2.2) * dpr, life: 0, max: 200 + Math.random() * 260, ph: Math.random() * 6.28
      };
    }
    function frame() {
      if (!on) return;
      var w = canvas.width, h = canvas.height, n = opts.count || 70;
      if (canvas.clientWidth * dpr !== w && canvas.clientWidth) size();
      ctx.clearRect(0, 0, w, h);
      ctx.globalCompositeOperation = "lighter";
      while (parts.length < n) parts.push(spawn(parts.length < n * 0.8 && !frame.started));
      frame.started = true;
      parts.forEach(function (p, i) {
        p.life++; p.ph += 0.05;
        p.x += p.vx + Math.sin(p.ph) * 0.35 * dpr; p.y += p.vy;
        var a = Math.min(1, p.life / 30) * Math.max(0, 1 - p.life / p.max) * (0.55 + 0.45 * Math.sin(p.ph * 3));
        if (p.y < -10 || p.life > p.max) { parts[i] = spawn(false); return; }
        var g = ctx.createRadialGradient(p.x, p.y, 0, p.x, p.y, p.r * 3);
        g.addColorStop(0, "rgba(255,230,160," + a + ")"); g.addColorStop(0.35, "rgba(255,140,40," + a * 0.8 + ")"); g.addColorStop(1, "rgba(255,60,0,0)");
        ctx.fillStyle = g; ctx.beginPath(); ctx.arc(p.x, p.y, p.r * 3, 0, 6.283); ctx.fill();
      });
      // patlama kıvılcımları
      bursts = bursts.filter(function (q) {
        q.x += q.vx; q.y += q.vy; q.vy += 0.25 * dpr; q.vx *= 0.97; q.life -= q.decay;
        if (q.life <= 0) return false;
        ctx.globalAlpha = q.life; ctx.strokeStyle = q.c; ctx.lineWidth = q.s; ctx.lineCap = "round";
        ctx.beginPath(); ctx.moveTo(q.x, q.y); ctx.lineTo(q.x - q.vx * 2.5, q.y - q.vy * 2.5); ctx.stroke();
        return true;
      });
      ctx.globalAlpha = 1; ctx.globalCompositeOperation = "source-over";
      raf = requestAnimationFrame(frame);
    }
    return {
      start: function () { if (on) return; on = true; frame.started = false; parts = []; size(); raf = requestAnimationFrame(frame); },
      stop: function () { on = false; cancelAnimationFrame(raf); ctx.clearRect(0, 0, canvas.width, canvas.height); parts = []; bursts = []; },
      /** fx, fy: 0..1 ekran oranı */
      burst: function (fx, fy, n) {
        var cols = ["#fff6c8", "#ffd34d", "#ffae2b", "#ffffff"];
        for (var i = 0; i < (n || 60); i++) {
          var a = Math.random() * 6.283, v = (2 + Math.random() * 9) * dpr;
          bursts.push({ x: fx * canvas.width, y: fy * canvas.height, vx: Math.cos(a) * v, vy: Math.sin(a) * v - 2 * dpr,
            life: 1, decay: 0.012 + Math.random() * 0.02, s: (1.5 + Math.random() * 2.5) * dpr, c: cols[(Math.random() * 4) | 0] });
        }
      }
    };
  }

  /* ---------- ordu siluetleri (SVG) ---------- */
  var DEFS =
    '<defs>' +
    // yaya asker: sivri börk, kalkan, mızrak
    '<g id="ixFoot"><circle cx="0" cy="-52" r="5.5"/><path d="M-6,-55 Q0,-72 6,-55Z"/>' +
    '<path d="M-7,-47 L7,-47 L9,-21 L-9,-21Z"/><path d="M-8,-22 L-10,0 L-5,0 L-2,-22Z M2,-22 L5,0 L10,0 L8,-22Z"/>' +
    '<ellipse cx="-9" cy="-34" rx="7" ry="10"/><path d="M9,-6 L12,-104 L14,-104 L11,-6Z"/><path d="M10.5,-104 L13,-116 L15.5,-104Z"/></g>' +
    // okçu: yay
    '<g id="ixArch"><circle cx="0" cy="-52" r="5.5"/><path d="M-6,-55 Q0,-70 6,-55Z"/>' +
    '<path d="M-7,-47 L7,-47 L9,-21 L-9,-21Z"/><path d="M-8,-22 L-10,0 L-5,0 L-2,-22Z M2,-22 L5,0 L10,0 L8,-22Z"/>' +
    '<path d="M8,-70 Q22,-40 8,-12" fill="none" stroke-width="2.5"/><path d="M8,-70 L8,-12" stroke-width="0.8" fill="none"/></g>' +
    // atlı: at + süvari + mızrak
    '<g id="ixHorse"><path d="M-34,-34 Q-38,-50 -16,-52 L18,-52 Q28,-54 34,-64 L42,-74 L48,-70 L46,-62 L38,-48 Q36,-34 26,-31 L-28,-31Z"/>' +
    '<path d="M-36,-46 Q-50,-40 -48,-22 L-44,-22 Q-44,-36 -34,-40Z"/>' +
    '<path d="M-26,-33 L-30,0 L-26,0 L-20,-33Z M-14,-33 L-12,0 L-8,0 L-8,-33Z M16,-33 L14,0 L18,0 L22,-33Z M26,-33 L30,0 L34,0 L30,-33Z"/>' +
    '<path d="M-6,-50 L-4,-76 L6,-76 L8,-50Z"/><circle cx="1" cy="-82" r="6"/><path d="M-5,-85 Q1,-100 7,-85Z"/>' +
    '<path d="M-22,-44 L58,-118 L60,-116 L-20,-42Z"/><path d="M57,-121 L66,-127 L61,-115Z"/></g>' +
    '</defs>';

  function armyRow(n, seed, scale, flags) {
    var h = "", x = 0, rnd = seed;
    function r() { rnd = (rnd * 9301 + 49297) % 233280; return rnd / 233280; }
    for (var i = 0; i < n; i++) {
      var k = r(), id = k < 0.3 ? "ixHorse" : k < 0.55 ? "ixArch" : "ixFoot";
      x += (id === "ixHorse" ? 78 : 30) + r() * 26;
      var y = Math.sin(x / 180) * 6;
      h += '<g class="ix-unit" style="animation-delay:-' + (r() * 0.6).toFixed(2) + 's"><use href="#' + id + '" x="' + x.toFixed(0) + '" y="' + y.toFixed(1) + '"/></g>';
      if (flags && i % 7 === 3) {
        h += '<g class="ix-flag" transform="translate(' + (x + 16).toFixed(0) + ',' + y.toFixed(1) + ')"><rect x="-1.5" y="-150" width="3" height="150"/>' +
          '<image href="assets/img/sancak.png" x="-6" y="-160" width="62" height="86"/></g>';
      }
    }
    return { svg: h, width: x + 60, scale: scale };
  }

  function dims(row, vh) { return "height:" + vh + "vh;width:" + (vh * row.width / 180).toFixed(1) + "vh"; }

  /* ---------- sahne ---------- */
  var el = null, embers = null;
  function build() {
    if (el) return el;
    el = document.createElement("div");
    el.id = "intro";
    el.setAttribute("aria-hidden", "true");
    var back = armyRow(46, 7, 0.7, true), front = armyRow(30, 3, 1.15, true);
    el.innerHTML =
      '<div class="ix-door ix-l"></div><div class="ix-door ix-r"></div>' +
      '<div class="ix-scene">' +
      '<div class="ix-sky"></div><div class="ix-sun"></div>' +
      '<svg class="ix-hills" viewBox="0 0 1600 300" preserveAspectRatio="none"><path d="M0,190 Q200,120 420,160 T860,140 T1300,170 T1600,130 L1600,300 L0,300Z" fill="#1a0b05"/>' +
      '<path d="M0,240 Q260,190 560,225 T1100,205 T1600,230 L1600,300 L0,300Z" fill="#0d0603"/></svg>' +
      '<svg class="ix-army ix-back" style="' + dims(back, 18) + '" viewBox="0 -170 ' + back.width + ' 180" preserveAspectRatio="xMinYMax meet">' + DEFS + back.svg + '</svg>' +
      '<svg class="ix-army ix-front" style="' + dims(front, 30) + '" viewBox="0 -170 ' + front.width + ' 180" preserveAspectRatio="xMinYMax meet">' + front.svg + '</svg>' +
      '<div class="ix-fog"></div><div class="ix-fog f2"></div>' +
      '</div>' +
      '<canvas class="ix-embers"></canvas>' +
      '<div class="ix-text t1"><small>M.S. 1299</small>Söğüt</div>' +
      '<div class="ix-text t2">Küçük bir uç beyliği…<br><span>büyük bir sefere hazırlanıyor.</span></div>' +
      '<div class="ix-emblem"><img class="ix-tugra" src="assets/img/tugra.png" alt="">' +
      '<img class="ix-sword sl" src="assets/img/kilic.png" alt=""><img class="ix-sword sr" src="assets/img/kilic.png" alt=""></div>' +
      '<div class="ix-title"><b>KURULUŞTAN FETHE</b><span>1299 – 1453</span></div>' +
      '<div class="ix-call">SEFER BAŞLIYOR!</div>' +
      '<div class="ix-flashw"></div>' +
      '<button type="button" class="ix-skip">Geç ›</button>';
    document.body.appendChild(el);
    embers = Embers(el.querySelector(".ix-embers"), { count: 90 });
    return el;
  }

  var playing = null;
  function reducedMotion() {
    try { return window.matchMedia && matchMedia("(prefers-reduced-motion: reduce)").matches; } catch (e) { return false; }
  }

  /**
   * Giriş animasyonunu oynatır. Dönen promise animasyon bitince ya da atlanınca çözülür.
   * Çağrıldığı anda (eşzamanlı olarak) siyah perde ekranı kaplar.
   */
  function play(signal) {
    if (reducedMotion()) return Promise.resolve();
    build();
    var timers = [], finished = false, resolveFn;
    var vp = document.getElementById("viewport");
    function at(ms, fn) { timers.push(setTimeout(fn, ms)); }
    function step(cls) { el.classList.add(cls); }
    function sfx(n) { if (window.SFX) SFX.play(n); }

    el.className = "on";
    void el.offsetWidth;
    document.body.classList.add("intro-on");
    embers.start();

    at(50, function () { step("s-sky"); sfx("wind"); });
    at(500, function () { step("s-t1"); });
    at(1700, function () { sfx("boom"); });
    at(2200, function () { step("s-t2"); step("s-army"); sfx("mehter"); });
    at(4300, function () { sfx("horn"); });
    at(5300, function () { step("s-t2out"); });
    at(5700, function () { step("s-swords"); sfx("whoosh"); });
    at(6150, function () {
      step("s-clash"); sfx("clash"); sfx("boom");
      embers.burst(0.5, 0.42, 90);
      el.classList.remove("ix-shake"); void el.offsetWidth; el.classList.add("ix-shake");
    });
    at(6900, function () { step("s-title"); sfx("boom"); el.classList.remove("ix-shake"); void el.offsetWidth; el.classList.add("ix-shake"); });
    at(8300, function () { step("s-call"); sfx("horn"); sfx("drum"); });
    at(9700, function () { end(false); });

    function end(skipped) {
      if (finished) return;
      finished = true;
      timers.forEach(clearTimeout); timers = [];
      window.removeEventListener("keydown", onKey, true);
      step("s-open");
      if (!skipped) sfx("whoosh");
      if (vp) { vp.classList.remove("ix-zoom"); void vp.offsetWidth; vp.classList.add("ix-zoom"); }
      var ms = skipped ? 500 : 1300;
      setTimeout(function () {
        el.className = ""; embers.stop();
        document.body.classList.remove("intro-on");
        if (vp) setTimeout(function () { vp.classList.remove("ix-zoom"); }, 1600);
        playing = null;
        resolveFn();
      }, ms);
    }
    function onKey(e) {
      if (e.key === "Escape" || e.key === "Enter" || e.key === " ") { e.preventDefault(); e.stopImmediatePropagation(); end(true); }
    }
    window.addEventListener("keydown", onKey, true);
    el.querySelector(".ix-skip").onclick = function () { if (window.SFX) SFX.play("click"); end(true); };

    playing = new Promise(function (res) { resolveFn = res; });
    if (signal) signal.addEventListener("abort", function () { end(true); }, { once: true });
    return playing;
  }

  /* ---------- ana menü korları ---------- */
  var menuFx = null;
  function menuEmbers(on) {
    var m = document.getElementById("menu");
    if (!m) return;
    if (!menuFx) {
      var c = document.createElement("canvas");
      c.className = "menu-embers";
      m.insertBefore(c, m.firstChild);
      menuFx = Embers(c, { count: 45, speed: 0.8 });
    }
    if (on && !reducedMotion()) menuFx.start(); else menuFx.stop();
  }

  window.Intro = { play: play, menuEmbers: menuEmbers, isPlaying: function () { return !!playing; } };
})();
