/* battle.js – çapraz kılıç, mühür ve yenilgi animasyonları + kıvılcım parçacıkları */
(function () {
  "use strict";
  var fx, canvas, ctx, particles = [], running = false, shakeEl, flashEl;

  function init(stage, shakeWrapper, flash) {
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

  function swordHTML(extra) {
    return '<div class="sword ' + (extra || "") + '"><img src="assets/img/kilic.png" alt=""></div>';
  }

  /**
   * type: "battle" | "peace" | "defeat"
   * Dönen promise, animasyon bitince çözülür.
   */
  function play(type, p, ms, signal) {
    ms = ms || 1500;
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
      at(0.30, function () { SFX.play("clash"); burst({ x: p.x, y: p.y - 55 }, 40, SPARK, 8); shake("shake"); });
      at(0.55, function () { SFX.play("break"); burst({ x: p.x, y: p.y - 55 }, 60, BLOOD, 9); flash("rgba(200,0,0,.55)"); shake("shake-hard"); });
    } else {
      fx.innerHTML =
        '<div class="swords">' +
        '<div class="side left">' + swordHTML() + "</div>" +
        '<div class="side right">' + swordHTML() + "</div>" +
        "</div>";
      SFX.play("drum");
      at(0.33, function () { SFX.play("clash"); burst({ x: p.x, y: p.y - 55 }, 45, SPARK, 8); shake("shake"); });
      at(0.70, function () { SFX.play("clash"); burst({ x: p.x, y: p.y - 55 }, 55, SPARK, 9); shake("shake"); });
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

  window.Battle = { init: init, play: play, burst: burst, shake: shake, flash: flash, GOLD: GOLD, SPARK: SPARK };
})();
