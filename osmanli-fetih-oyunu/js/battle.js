/* battle.js – çapraz kılıç, mühür ve yenilgi animasyonları + kıvılcım parçacıkları */
(function () {
  "use strict";
  var fx, canvas, ctx, particles = [], running = false, shakeEl, flashEl, stageEl, vig;

  function init(stage, shakeWrapper, flash) {
    stageEl = stage;
    vig = document.createElement("div"); vig.id = "vignette"; document.body.appendChild(vig);
    fx = document.createElement("div");
    fx.className = "battle-fx";
    stage.appendChild(fx);
    canvas = document.createElement("canvas");
    canvas.className = "spark-canvas";
    canvas.width = 1536; canvas.height = 1024;
    stage.appendChild(canvas);
    ctx = canvas.getContext("2d");
    shakeEl = shakeWrapper;
    flashEl = flash;
  }

  /* ---------- parçacıklar ---------- */
  function burst(p, n, palette, power) {
    for (var i = 0; i < n; i++) {
      var a = Math.random() * Math.PI * 2, v = (0.4 + Math.random()) * (power || 7);
      particles.push({
        x: p.x, y: p.y, vx: Math.cos(a) * v, vy: Math.sin(a) * v - 2,
        life: 1, decay: 0.015 + Math.random() * 0.025, size: 1.5 + Math.random() * 3,
        color: palette[(Math.random() * palette.length) | 0]
      });
    }
    if (!running) { running = true; requestAnimationFrame(tick); }
  }
  function tick() {
    ctx.clearRect(0, 0, canvas.width, canvas.height);
    ctx.globalCompositeOperation = "lighter";
    particles = particles.filter(function (q) {
      q.x += q.vx; q.y += q.vy; q.vy += 0.22; q.vx *= 0.985; q.life -= q.decay;
      if (q.life <= 0) return false;
      ctx.globalAlpha = Math.max(0, q.life);
      ctx.strokeStyle = q.color; ctx.lineWidth = q.size; ctx.lineCap = "round";
      ctx.beginPath(); ctx.moveTo(q.x, q.y); ctx.lineTo(q.x - q.vx * 2.2, q.y - q.vy * 2.2); ctx.stroke();
      return true;
    });
    ctx.globalAlpha = 1; ctx.globalCompositeOperation = "source-over";
    if (particles.length) requestAnimationFrame(tick);
    else { running = false; ctx.clearRect(0, 0, canvas.width, canvas.height); }
  }

  var SPARK = ["#fff6c8", "#ffd34d", "#ffae2b", "#ffffff"];
  var GOLD = ["#ffe9a3", "#e7c35a", "#fff"];
  var BLOOD = ["#ff4d4d", "#ffb199", "#ffd34d"];

  function shake(cls) {
    shakeEl.classList.remove("shake", "shake-hard");
    void shakeEl.offsetWidth;
    shakeEl.classList.add(cls || "shake");
  }
  function flash(color) {
    flashEl.style.background = color;
    flashEl.classList.remove("flash"); void flashEl.offsetWidth; flashEl.classList.add("flash");
  }

  /* ---------- ek efektler: ok yağmuru, duman, top, savaş yazısı, fetih mührü, havai fişek ---------- */
  function add(cls, x, y, life, style) {
    var d = document.createElement("div");
    d.className = cls; d.style.left = x + "px"; d.style.top = y + "px";
    if (style) for (var k in style) d.style.setProperty(k, style[k]);
    stageEl.appendChild(d);
    setTimeout(function () { d.remove(); }, life || 2500);
    return d;
  }
  /** a'dan b'ye eğri yol boyunca uçan öğe (ok / gülle) – Web Animations ile */
  function fly(cls, a, b, h, ms, delay, onHit) {
    var d = add(cls, 0, 0, ms + delay + 200), frames = [], N = 14;
    var c = { x: (a.x + b.x) / 2, y: Math.min(a.y, b.y) - h };
    function pt(t) { var u = 1 - t; return { x: u * u * a.x + 2 * u * t * c.x + t * t * b.x, y: u * u * a.y + 2 * u * t * c.y + t * t * b.y }; }
    for (var i = 0; i <= N; i++) {
      var t = i / N, q = pt(t), q2 = pt(Math.min(1, t + 0.02)), q1 = pt(Math.max(0, t - 0.02));
      var ang = Math.atan2(q2.y - q1.y, q2.x - q1.x) * 180 / Math.PI;
      frames.push({ transform: "translate(" + q.x.toFixed(1) + "px," + q.y.toFixed(1) + "px) rotate(" + ang.toFixed(1) + "deg)", opacity: i === 0 ? 0 : 1 });
    }
    d.style.animation = "none"; d.style.opacity = "0";
    if (d.animate) {
      var an = d.animate(frames, { duration: ms, delay: delay, easing: "linear", fill: "forwards" });
      an.onfinish = function () { d.style.opacity = "0"; if (onHit) onHit(b); };
    } else if (onHit) setTimeout(function () { onHit(b); }, ms + delay);
  }
  function volley(p, fromLeft, n) {
    var sx = fromLeft ? -1 : 1;
    for (var i = 0; i < (n || 9); i++) {
      var a = { x: p.x + sx * (380 + Math.random() * 120), y: p.y + 60 + Math.random() * 80 };
      var b = { x: p.x + (Math.random() - 0.5) * 110, y: p.y - 20 + (Math.random() - 0.5) * 60 };
      fly("fx-arrow", a, b, 140 + Math.random() * 60, 620 + Math.random() * 120, i * 45);
    }
    SFX.play("arrows");
  }
  function smoke(p, n, dark) {
    for (var i = 0; i < (n || 5); i++) {
      var s = add("fx-smoke", p.x + (Math.random() - 0.5) * 90, p.y + (Math.random() - 0.5) * 50, 2400,
        { "--sx": ((Math.random() - 0.5) * 60).toFixed(0) + "px", "animation-delay": (i * 90) + "ms" });
      if (dark) s.style.filter = "brightness(.55)";
    }
  }
  function cannon(p, delay, side) {
    var from = { x: p.x + side * 330, y: p.y + 70 };
    setTimeout(function () {
      add("fx-fire", from.x, from.y, 600); smoke(from, 3);
      SFX.play("cannon");
      fly("fx-ball", from, { x: p.x + (Math.random() - 0.5) * 60, y: p.y - 10 }, 120, 520, 0, function (hit) {
        add("fx-fire", hit.x, hit.y, 600); burst(hit, 50, ["#ffd34d", "#ff8a2a", "#fff"], 8); smoke(hit, 4, true);
        shake("shake-hard"); SFX.play("boom");
      });
    }, delay);
  }
  function warText(p, text) {
    add("fx-war", p.x, Math.max(60, p.y - 175), 1300).textContent = text;
  }
  /** Fetih anı: şok dalgası + "FETHEDİLDİ" mührü */
  function conquer(p, text) {
    var d = add("fx-conquer", p.x, p.y, 2400);
    d.innerHTML = "<div class='ring'></div><div class='stampt'></div>";
    d.querySelector(".stampt").textContent = text;
    SFX.play("stamp");
    burst(p, 30, GOLD, 5);
  }
  function vignette(kind) {
    if (!vig) return;
    vig.className = ""; void vig.offsetWidth; vig.className = kind;
  }
  var FW = [["#ffe9a3", "#e7c35a", "#fff"], ["#ff6b5a", "#ffd0c8", "#fff"], ["#6be08a", "#d9ffd9", "#fff"], ["#8fc7ff", "#e0f0ff", "#fff"]];
  /** Havai fişek: p çevresinde n adet roket */
  function fireworks(p, n, spreadX) {
    for (var i = 0; i < n; i++) (function (i) {
      setTimeout(function () {
        var top = { x: p.x + (Math.random() - 0.5) * (spreadX || 500), y: Math.max(90, p.y - 160 - Math.random() * 220) };
        var from = { x: top.x + (Math.random() - 0.5) * 80, y: p.y + 120 };
        SFX.play("rocket");
        fly("fx-ball", from, top, 0, 650, 0, function (q) {
          burst(q, 70, FW[i % FW.length], 7); burst(q, 25, FW[(i + 1) % FW.length], 3.5); SFX.play("firework");
        });
      }, i * 380);
    })(i);
  }

  function swordHTML(extra) {
    return '<div class="sword ' + (extra || "") + '"><img src="assets/img/kilic.png" alt=""></div>';
  }

  /**
   * type: "battle" | "peace" | "defeat"
   * Dönen promise, animasyon bitince çözülür.
   */
  function play(type, p, ms, signal, opts) {
    ms = ms || 1500; opts = opts || {};
    var real = p;
    // Harita kenarına yakın hedeflerde (Edirne, Rumeli) kılıçlar kesilmesin diye efekti içeri kaydır
    p = { x: Math.max(95, Math.min(1536 - 95, p.x)), y: Math.max(190, Math.min(1024 - 40, p.y)) };
    fx.style.left = p.x + "px";
    fx.style.top = p.y + "px";
    fx.style.setProperty("--dur", ms + "ms");
    fx.className = "battle-fx on fx-" + type;
    var timers = [];
    function at(frac, fn) { timers.push(setTimeout(fn, ms * frac)); }

    if (type === "peace") {
      fx.innerHTML =
        '<div class="peace-ring"></div><div class="peace-ring r2"></div>' +
        '<img class="peace-seal" src="assets/img/muhur.png" alt="">' +
        '<div class="peace-scroll"></div>';
      at(0.38, function () { SFX.play("seal"); burst(p, 26, GOLD, 5); shake("shake"); });
    } else if (type === "defeat") {
      fx.innerHTML =
        '<div class="swords">' +
        '<div class="side left">' + swordHTML("hilt-half") + swordHTML("tip-half") + "</div>" +
        '<div class="side right">' + swordHTML("hilt-half") + swordHTML("tip-half") + "</div>" +
        "</div>";
      warText(p, "SAVAŞ!");
      volley(real, false, 12);
      at(0.30, function () { SFX.play("clash"); burst({ x: p.x, y: p.y - 55 }, 40, SPARK, 8); shake("shake"); smoke(real, 4, true); });
      at(0.55, function () { smoke(real, 6, true); SFX.play("break"); burst({ x: p.x, y: p.y - 55 }, 60, BLOOD, 9); flash("rgba(200,0,0,.55)"); shake("shake-hard"); });
    } else {
      fx.innerHTML =
        '<div class="swords">' +
        '<div class="side left">' + swordHTML() + "</div>" +
        '<div class="side right">' + swordHTML() + "</div>" +
        "</div>";
      SFX.play("drum");
      warText(p, opts.siege ? "KUŞATMA!" : "SAVAŞ!");
      if (opts.siege) { cannon(real, ms * 0.02, -1); cannon(real, ms * 0.2, 1); }
      else { volley(real, true, 9); at(0.18, function () { volley(real, false, 7); }); }
      at(0.40, function () { SFX.play("clash"); burst({ x: p.x, y: p.y - 55 }, 45, SPARK, 8); shake("shake"); smoke(real, 3); });
      at(0.75, function () { SFX.play("clash"); burst({ x: p.x, y: p.y - 55 }, 55, SPARK, 9); shake("shake"); smoke(real, 4); });
    }

    return new Promise(function (resolve, reject) {
      var done = setTimeout(function () { cleanup(); resolve(); }, ms + 120);
      function cleanup() {
        timers.forEach(clearTimeout); clearTimeout(done);
        fx.className = "battle-fx"; fx.innerHTML = "";
      }
      if (signal) signal.addEventListener("abort", function () { cleanup(); reject(signal.reason); }, { once: true });
    });
  }

  window.Battle = { init: init, play: play, burst: burst, shake: shake, flash: flash, conquer: conquer, vignette: vignette,
    fireworks: fireworks, smoke: smoke, GOLD: GOLD, SPARK: SPARK };
})();
