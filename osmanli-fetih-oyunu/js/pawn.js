/* pawn.js – komutan piyonu ve harita üzerinde hareket */
(function () {
  "use strict";
  var root, figure, pos = { x: 0, y: 0 };

  function init(stage) {
    root = document.createElement("div");
    root.className = "pawn";
    root.innerHTML =
      '<div class="pawn-shadow"></div>' +
      '<div class="pawn-fig">' +
      '<img class="pawn-land" src="assets/img/piyon.png" alt="Komutan">' +
      '<img class="pawn-sea" src="assets/img/kadirga.png" alt="Kadırga">' +
      "</div>";
    stage.appendChild(root);
    figure = root.querySelector(".pawn-fig");
  }

  function setPos(p) {
    pos = { x: p.x, y: p.y };
    root.style.left = p.x + "px";
    root.style.top = p.y + "px";
  }

  /** yürürken toz bulutu, denizde dalga izi */
  function dust(sea) {
    if (!root.parentNode) return;
    var d = document.createElement("div");
    d.className = "dust" + (sea ? " sea" : "");
    d.style.left = (pos.x + (Math.random() - 0.5) * 10) + "px";
    d.style.top = (pos.y + (sea ? 0 : 4) + (Math.random() - 0.5) * 6) + "px";
    root.parentNode.appendChild(d);
    setTimeout(function () { d.remove(); }, 1200);
  }

  function setSea(on) { root.classList.toggle("at-sea", !!on); }
  function setFacing(dx) { if (Math.abs(dx) > 1) root.classList.toggle("face-left", dx < 0); }
  function show(on) { root.style.display = on ? "" : "none"; }

  /**
   * Piyonu verilen noktalardan sabit hızla yürütür.
   * points: [{x,y,sea?}] – bir noktada sea:true ise o noktaya giden bölüm denizdir (kadırga).
   * onProgress(t): 0..1 toplam ilerleme
   */
  function walk(points, speed, signal, onProgress) {
    var segs = [], total = 0, from = { x: pos.x, y: pos.y };
    points.forEach(function (p) {
      var len = Math.hypot(p.x - from.x, p.y - from.y);
      if (len > 0.5) { segs.push({ a: from, b: p, len: len, sea: !!p.sea, start: total }); total += len; }
      from = p;
    });
    return new Promise(function (resolve, reject) {
      if (!segs.length) { if (onProgress) onProgress(1); return resolve(); }
      var t0 = null, dur = total / speed * 1000, lastDust = 0;
      root.classList.add("walking");
      function frame(now) {
        if (signal && signal.aborted) { root.classList.remove("walking"); return reject(signal.reason); }
        if (t0 === null) t0 = now;
        var el = now - t0;
        var d = Math.min(total, el / 1000 * speed);
        var seg = segs[segs.length - 1];
        for (var i = 0; i < segs.length; i++) { if (d <= segs[i].start + segs[i].len) { seg = segs[i]; break; } }
        var u = seg.len ? (d - seg.start) / seg.len : 1;
        u = Math.max(0, Math.min(1, u));
        setPos({ x: seg.a.x + (seg.b.x - seg.a.x) * u, y: seg.a.y + (seg.b.y - seg.a.y) * u });
        setFacing(seg.b.x - seg.a.x);
        setSea(seg.sea);
        if (el - lastDust > (seg.sea ? 170 : 110)) { lastDust = el; dust(seg.sea); }
        var bob = seg.sea ? Math.sin(el / 260) * 3 : -Math.abs(Math.sin(el / 150)) * 7;
        var tilt = seg.sea ? Math.sin(el / 400) * 4 : Math.sin(el / 150) * 3;
        figure.style.transform = "translateY(" + bob.toFixed(2) + "px) rotate(" + tilt.toFixed(2) + "deg)";
        if (onProgress) onProgress(Math.min(1, el / dur));
        if (d < total) requestAnimationFrame(frame);
        else {
          figure.style.transform = "";
          root.classList.remove("walking");
          setSea(false);
          resolve();
        }
      }
      requestAnimationFrame(frame);
    });
  }

  window.Pawn = {
    init: init, setPos: setPos, walk: walk, show: show, setSea: setSea,
    getPos: function () { return { x: pos.x, y: pos.y }; }
  };
})();
