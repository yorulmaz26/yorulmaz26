/* map.js – harita katmanları, ölçekleme (letterbox), geçiş animasyonu, sancaklar, debug katmanı */
(function () {
  "use strict";
  var W = 1536, H = 1024;
  var RUMELI = { x: 36, y: 132 }; // harita dışındaki Balkan savaşlarının yapıldığı nokta (stages.js ile aynı)
  var stage, baseEl, nextEl, flagLayer, debugSvg, ringEl, cache = {};
  var scale = 1, offX = 0, offY = 0;

  function el(tag, cls, parent) {
    var e = document.createElement(tag);
    if (cls) e.className = cls;
    if (parent) parent.appendChild(e);
    return e;
  }

  /* Harita PNG'si bulunamazsa çizilen yedek harita: parşömen + şehir noktaları */
  function placeholder(src) {
    var c = document.createElement("canvas");
    c.width = W; c.height = H;
    var g = c.getContext("2d");
    var grd = g.createRadialGradient(W / 2, H / 2, 200, W / 2, H / 2, 950);
    grd.addColorStop(0, "#efdfb8"); grd.addColorStop(1, "#c9a96e");
    g.fillStyle = grd; g.fillRect(0, 0, W, H);
    // kaba deniz/kara silueti (yalnızca yön bulmak için)
    g.fillStyle = "rgba(90,130,150,.28)";
    g.beginPath(); g.moveTo(0, 0); g.lineTo(520, 0); g.bezierCurveTo(480, 120, 430, 160, 360, 200);
    g.bezierCurveTo(250, 250, 160, 300, 120, 330); g.bezierCurveTo(150, 450, 200, 600, 230, 800);
    g.lineTo(0, 1024); g.closePath(); g.fill();
    g.beginPath(); g.moveTo(520, 0); g.lineTo(1536, 0); g.lineTo(1536, 150); g.bezierCurveTo(1200, 230, 900, 200, 700, 210);
    g.bezierCurveTo(620, 200, 560, 120, 520, 0); g.fill();
    g.beginPath(); g.moveTo(240, 900); g.bezierCurveTo(600, 760, 1000, 720, 1536, 780); g.lineTo(1536, 1024); g.lineTo(200, 1024); g.fill();
    g.strokeStyle = "rgba(80,50,20,.12)"; g.lineWidth = 1;
    for (var x = 0; x <= W; x += 128) { g.beginPath(); g.moveTo(x, 0); g.lineTo(x, H); g.stroke(); }
    for (var y = 0; y <= H; y += 128) { g.beginPath(); g.moveTo(0, y); g.lineTo(W, y); g.stroke(); }
    var m = /(\d{4})/.exec(src);
    g.fillStyle = "rgba(60,36,14,.18)"; g.font = "bold 220px Georgia, serif"; g.textAlign = "center";
    g.fillText(m ? m[1] : "", W / 2 + 200, H / 2 + 120);
    g.fillStyle = "rgba(60,36,14,.75)"; g.font = "22px Georgia, serif";
    g.fillText("Harita dosyası bulunamadı: " + src, W / 2 + 120, H - 300);
    g.font = "18px Georgia, serif";
    g.fillText("(osmanli_YYYY.png dosyalarını assets/maps/ klasörüne kopyalayın)", W / 2 + 120, H - 272);
    // şehir noktaları
    var pts = [{ x: START.pos.x, y: START.pos.y, n: "Söğüt" }];
    STAGES.forEach(function (s) { pts.push({ x: s.target.x, y: s.target.y, n: s.place }); });
    var seen = {};
    pts.forEach(function (p) {
      var k = p.x + "," + p.y; if (seen[k]) return; seen[k] = 1;
      g.fillStyle = "#5a2a10"; g.beginPath(); g.arc(p.x, p.y, 5, 0, 7); g.fill();
      g.font = "bold 17px Georgia, serif"; g.textAlign = "left"; g.fillText(p.n, p.x + 9, p.y - 7);
    });
    return c.toDataURL("image/png");
  }

  function load(src) {
    if (cache[src]) return cache[src];
    cache[src] = new Promise(function (resolve) {
      var img = new Image();
      img.onload = function () { resolve(src); };
      img.onerror = function () { resolve(placeholder(src)); };
      img.src = src;
    });
    return cache[src];
  }

  function preloadAll() {
    load(START.map);
    STAGES.forEach(function (s) { load(s.map); });
  }

  function init(stageEl) {
    stage = stageEl;
    baseEl = el("div", "map-layer", stage);
    nextEl = el("div", "map-layer map-next", stage);
    flagLayer = el("div", "flag-layer", stage);
    var rumeli = el("div", "rumeli-sign", stage);
    rumeli.innerHTML = '<img src="assets/img/rumeli_isareti.png" alt=""><span>Rumeli</span>';
    rumeli.style.left = RUMELI.x + "px"; rumeli.style.top = RUMELI.y + "px";
    ringEl = el("div", "target-ring", stage);
    ringEl.innerHTML = "<span></span><span></span>";
    debugSvg = document.createElementNS("http://www.w3.org/2000/svg", "svg");
    debugSvg.setAttribute("viewBox", "0 0 " + W + " " + H);
    debugSvg.setAttribute("class", "debug-svg");
    stage.appendChild(debugSvg);
    window.addEventListener("resize", layout);
    layout();
    preloadAll();
  }

  /* Oyun alanını ekrana sığdır.
   * Bilgisayarda: haritanın tamamı görünür (letterbox).
   * Telefonda (cover açık): harita ekran genişliğini doldurur, dikeyde kırpılır ve kamera
   * odak noktasını (komutan / hedef) takip eder. fitAll: harita sorularında tamamı gösterilir. */
  var cover = false, fitAll = false, focusPt = { x: W / 2, y: H / 2 };
  function clampOff(view, size, f) {
    if (size <= view) return (view - size) / 2;
    return Math.min(0, Math.max(view - size, view / 2 - f * scale));
  }
  function layout(smooth) {
    var vp = stage.parentNode.parentNode; // #viewport > #shake > #stage
    var r = vp.getBoundingClientRect();
    var contain = Math.min(r.width / W, r.height / H);
    scale = cover && !fitAll ? Math.max(contain, Math.min(r.width / W, contain * 1.9)) : contain;
    offX = clampOff(r.width, W * scale, focusPt.x);
    offY = clampOff(r.height, H * scale, focusPt.y);
    stage.style.transition = smooth === true ? "transform .7s cubic-bezier(.3,.7,.3,1)" : "";
    stage.style.transform = "translate(" + offX + "px," + offY + "px) scale(" + scale + ")";
    document.documentElement.style.setProperty("--map-scale", scale);
  }
  function setCover(on) { if (cover !== !!on) { cover = !!on; layout(); } }
  /** Kamerayı haritadaki bir noktaya çevir (yalnızca telefonda etkisi var) */
  function focus(p, smooth) { focusPt = { x: p.x, y: p.y }; if (cover && !fitAll) layout(smooth); }
  function setFitAll(on, smooth) { fitAll = !!on; if (cover) layout(smooth); }

  function setMap(src) {
    return load(src).then(function (url) {
      baseEl.style.backgroundImage = "url('" + url + "')";
    });
  }

  /* Yeni harita, merkezden dışa açılan dairesel maske ile gelir */
  function reveal(src, center, ms, signal) {
    return load(src).then(function (url) {
      return new Promise(function (resolve, reject) {
        nextEl.style.backgroundImage = "url('" + url + "')";
        nextEl.style.display = "block";
        var maxR = 0;
        [[0, 0], [W, 0], [0, H], [W, H]].forEach(function (c) {
          maxR = Math.max(maxR, Math.hypot(c[0] - center.x, c[1] - center.y));
        });
        maxR += 60;
        var t0 = performance.now();
        function setMask(r) {
          var m = "radial-gradient(circle at " + center.x + "px " + center.y + "px, #000 " + Math.max(0, r - 50) + "px, rgba(0,0,0,.6) " + Math.max(0, r - 15) + "px, transparent " + r + "px)";
          nextEl.style.webkitMaskImage = m;
          nextEl.style.maskImage = m;
        }
        setMask(0);
        function frame(now) {
          if (signal && signal.aborted) { finish(); return reject(signal.reason); }
          var t = Math.min(1, (now - t0) / ms);
          var e = t < .5 ? 2 * t * t : 1 - Math.pow(-2 * t + 2, 2) / 2;
          setMask(e * maxR);
          if (t < 1) requestAnimationFrame(frame); else { finish(); resolve(); }
        }
        function finish() {
          baseEl.style.backgroundImage = nextEl.style.backgroundImage;
          nextEl.style.display = "none";
          nextEl.style.webkitMaskImage = nextEl.style.maskImage = "";
        }
        requestAnimationFrame(frame);
      });
    });
  }

  function showRing(p) {
    ringEl.style.left = p.x + "px"; ringEl.style.top = p.y + "px";
    ringEl.classList.add("on");
  }
  function hideRing() { ringEl.classList.remove("on"); }

  /* Sancaklar: key = durak yılı. Aynı noktadaki sancaklar tekrar dikilmez. */
  var flags = {};
  function plantFlag(p, key, big) {
    var posKey = p.x + "," + p.y;
    Object.keys(flags).forEach(function (k) {
      if (flags[k].posKey === posKey) { flags[k].el.remove(); delete flags[k]; }
    });
    var f = el("div", "flag" + (big ? " flag-big" : ""), flagLayer);
    f.innerHTML = '<img src="assets/img/sancak.png" alt="">';
    f.style.left = p.x + "px"; f.style.top = p.y + "px";
    flags[key] = { el: f, posKey: posKey };
    return f;
  }
  function removeFlags(keys) {
    (keys || []).forEach(function (k) {
      if (flags[k]) {
        var e = flags[k].el; delete flags[k];
        e.classList.add("flag-fall");
        setTimeout(function () { e.remove(); }, 900);
      }
    });
  }
  function clearFlags() { flagLayer.innerHTML = ""; flags = {}; }
  /* Dikilen sancakları yavaşça kaldır (büyük zafer sancağı hariç) */
  function fadeFlags() {
    Object.keys(flags).forEach(function (k) {
      var e = flags[k].el;
      if (e.classList.contains("flag-big")) return;
      delete flags[k];
      e.classList.add("flag-fade");
      setTimeout(function () { e.remove(); }, 700);
    });
  }

  /* Debug katmanı: bütün yollar ve hedefler */
  function drawDebug() {
    var ns = "http://www.w3.org/2000/svg", html = "";
    var prev = START.pos;
    var colors = ["#d7263d", "#1b998b", "#2e294e", "#f46036", "#3a86ff", "#8338ec"];
    STAGES.forEach(function (s, i) {
      var col = colors[i % colors.length];
      var pts = [prev].concat(s.path, [s.target]);
      for (var k = 1; k < pts.length; k++) {
        var sea = !!pts[k].sea;
        html += '<line x1="' + pts[k - 1].x + '" y1="' + pts[k - 1].y + '" x2="' + pts[k].x + '" y2="' + pts[k].y +
          '" stroke="' + col + '" stroke-width="3" ' + (sea ? 'stroke-dasharray="10 6"' : "") + ' opacity=".85"/>';
      }
      s.path.forEach(function (p) {
        html += '<circle cx="' + p.x + '" cy="' + p.y + '" r="5" fill="#fff" stroke="' + col + '" stroke-width="2"/>';
      });
      html += '<circle cx="' + s.target.x + '" cy="' + s.target.y + '" r="9" fill="' + col + '" stroke="#fff" stroke-width="2"/>';
      html += '<text x="' + (s.target.x + 12) + '" y="' + (s.target.y - 10 - (i % 3) * 16) + '" fill="' + col +
        '" font-size="17" font-weight="bold" font-family="Georgia,serif" paint-order="stroke" stroke="#fff" stroke-width="4">' + s.year + " " + s.place + "</text>";
      prev = s.target;
    });
    html += '<circle cx="' + START.pos.x + '" cy="' + START.pos.y + '" r="9" fill="#000" stroke="#fff" stroke-width="2"/>' +
      '<text x="' + (START.pos.x + 12) + '" y="' + (START.pos.y - 10) + '" font-size="17" font-weight="bold" font-family="Georgia,serif" paint-order="stroke" stroke="#fff" stroke-width="4">1299 Söğüt</text>';
    html += '<g class="debug-click"></g>';
    debugSvg.innerHTML = html;
    void ns;
  }
  function markDebugClick(p) {
    var g = debugSvg.querySelector(".debug-click");
    if (!g) return;
    g.innerHTML = '<circle cx="' + p.x + '" cy="' + p.y + '" r="6" fill="none" stroke="#000" stroke-width="2"/>' +
      '<line x1="' + (p.x - 14) + '" y1="' + p.y + '" x2="' + (p.x + 14) + '" y2="' + p.y + '" stroke="#000"/>' +
      '<line x1="' + p.x + '" y1="' + (p.y - 14) + '" x2="' + p.x + '" y2="' + (p.y + 14) + '" stroke="#000"/>';
  }

  /* Harita sorusu işaretleri: "ok" / "bad" (oyuncunun dokunduğu yer), "answer" (doğru bölge, r yarıçaplı) */
  var marks = [];
  function mark(p, kind, r, label) {
    var m = el("div", "map-mark mk-" + kind, stage);
    m.style.left = p.x + "px"; m.style.top = p.y + "px";
    if (r) { m.style.width = m.style.height = 2 * r + "px"; m.style.marginLeft = m.style.marginTop = -r + "px"; }
    if (label) { var s = el("span", "", m); s.textContent = label; }
    marks.push(m);
    return m;
  }
  function clearMarks() { marks.forEach(function (m) { m.remove(); }); marks = []; }

  /* Ekran koordinatını 1536×1024 harita uzayına çevir */
  function toMap(clientX, clientY) {
    var r = stage.parentNode.parentNode.getBoundingClientRect();
    return { x: Math.round((clientX - r.left - offX) / scale), y: Math.round((clientY - r.top - offY) / scale) };
  }
  /* Harita uzayından ekran koordinatına */
  function toScreen(p) {
    var r = stage.parentNode.parentNode.getBoundingClientRect();
    return { x: r.left + offX + p.x * scale, y: r.top + offY + p.y * scale };
  }

  window.MapView = {
    W: W, H: H, init: init, layout: layout, load: load, setMap: setMap, reveal: reveal,
    showRing: showRing, hideRing: hideRing, plantFlag: plantFlag, removeFlags: removeFlags, clearFlags: clearFlags, fadeFlags: fadeFlags,
    drawDebug: drawDebug, markDebugClick: markDebugClick, mark: mark, clearMarks: clearMarks, toMap: toMap, toScreen: toScreen,
    getScale: function () { return scale; }, setCover: setCover, focus: focus, setFitAll: setFitAll,
    isCover: function () { return cover; }
  };
})();
