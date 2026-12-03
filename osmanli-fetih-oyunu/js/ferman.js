/* ferman.js – parşömen görünümlü soru penceresi */
(function () {
  "use strict";
  var overlay, body, inner, titleEl, qnoEl, textEl, form, input, submitBtn, fbEl, stampEl, fbText, actions, sealsEl, choicesEl, hintBtn;
  var pendingAsk = null, curChoices = null, hintUsed = false, lastWasChoice = false;

  function $(sel) { return overlay.querySelector(sel); }

  function init() {
    overlay = document.getElementById("ferman");
    overlay.innerHTML =
      '<div class="ferman" role="dialog" aria-modal="true" aria-labelledby="fermanTitle">' +
      ' <div class="roll roll-top"><i></i></div>' +
      ' <div class="ferman-body"><div class="ferman-inner">' +
      '   <img class="tugra" src="assets/img/tugra.png" alt="">' +
      '   <h2 class="ferman-title" id="fermanTitle"></h2>' +
      '   <div class="ferman-rule"></div>' +
      '   <div class="ferman-qno"></div>' +
      '   <p class="ferman-text"></p>' +
      '   <form class="ferman-form" autocomplete="off">' +
      '     <input type="text" class="ferman-input" spellcheck="false" autocapitalize="off" autocomplete="off" placeholder="Cevabınızı buraya yazın…" aria-label="Cevap">' +
      '     <button type="submit" class="btn btn-seal">Cevapla</button>' +
      '     <button type="button" class="hint-btn">Şıkları göster <small>(yarım puan)</small></button>' +
      "   </form>" +
      '   <div class="ferman-choices" role="group" aria-label="Şıklar"></div>' +
      '   <div class="ferman-feedback"><div class="stamp"></div><div class="fb-text"></div></div>' +
      '   <div class="ferman-actions"></div>' +
      '   <div class="ferman-seals" aria-label="Kalan hak"></div>' +
      " </div></div>" +
      ' <div class="roll roll-bottom"><i></i></div>' +
      ' <img class="ferman-wax" src="assets/img/muhur.png" alt="">' +
      "</div>";
    body = $(".ferman-body"); inner = $(".ferman-inner");
    titleEl = $(".ferman-title"); qnoEl = $(".ferman-qno"); textEl = $(".ferman-text");
    form = $(".ferman-form"); input = $(".ferman-input"); submitBtn = form.querySelector("button");
    fbEl = $(".ferman-feedback"); stampEl = $(".stamp"); fbText = $(".fb-text");
    actions = $(".ferman-actions"); sealsEl = $(".ferman-seals");
    choicesEl = $(".ferman-choices"); hintBtn = $(".hint-btn");

    hintBtn.addEventListener("click", function () {
      if (!curChoices || !pendingAsk) return;
      hintUsed = true; SFX.play("unroll");
      showChoices();
    });
    choicesEl.addEventListener("click", function (e) {
      var b = e.target.closest("button[data-i]");
      if (b) pickChoice(+b.getAttribute("data-i"));
    });
    document.addEventListener("keydown", function (e) {
      if (!pendingAsk || !choicesEl.classList.contains("on") || e.ctrlKey || e.metaKey || e.altKey) return;
      var n = parseInt(e.key, 10);
      if (n >= 1 && n <= curChoices.length) { e.preventDefault(); pickChoice(n - 1); }
    });

    form.addEventListener("submit", function (e) {
      e.preventDefault();
      var v = input.value.trim();
      if (!v) { input.classList.remove("nudge"); void input.offsetWidth; input.classList.add("nudge"); input.focus(); return; }
      if (pendingAsk) { var p = pendingAsk; pendingAsk = null; setInputEnabled(false); p.resolve(v); }
    });
  }

  function setInputEnabled(on) {
    input.disabled = !on; submitBtn.disabled = !on;
  }

  var LETTERS = ["A", "B", "C", "D", "E"];
  function showChoices() {
    form.style.display = "none";
    var h = "";
    curChoices.forEach(function (c, i) {
      h += '<button type="button" class="choice" data-i="' + i + '"><b>' + LETTERS[i] + '</b><span></span></button>';
    });
    choicesEl.innerHTML = h;
    choicesEl.querySelectorAll(".choice span").forEach(function (sp, i) { sp.textContent = curChoices[i]; });
    choicesEl.classList.add("on");
    setTimeout(function () { var f = choicesEl.querySelector(".choice"); if (f) f.focus(); }, 60);
  }
  function pickChoice(i) {
    if (!pendingAsk) return;
    var p = pendingAsk; pendingAsk = null; lastWasChoice = true;
    choicesEl.querySelectorAll(".choice").forEach(function (b, k) { b.disabled = true; if (k === i) b.classList.add("picked"); });
    p.resolve(curChoices[i]);
  }
  /** Cevaptan sonra şıklarda doğruyu yeşil, seçilen yanlışı kırmızı göster */
  function markChoices(correctText) {
    choicesEl.querySelectorAll(".choice").forEach(function (b, k) {
      if (curChoices[k] === correctText) b.classList.add("right");
      else if (b.classList.contains("picked")) b.classList.add("wrong");
    });
  }

  function isOpen() { return overlay.classList.contains("open"); }

  /** Rulo açılır gibi aç */
  function open(title) {
    titleEl.textContent = title;
    reset();
    overlay.classList.add("open");
    overlay.querySelector(".ferman").classList.remove("rolled");
    body.style.transition = "none";
    body.style.height = "0px";
    void body.offsetHeight;
    SFX.play("unroll");
    return new Promise(function (resolve) {
      requestAnimationFrame(function () {
        body.style.transition = "";
        body.style.height = inner.scrollHeight + "px";
        setTimeout(function () { body.style.height = "auto"; resolve(); }, 680);
      });
    });
  }

  function close() {
    if (!isOpen()) return Promise.resolve();
    body.style.height = body.offsetHeight + "px";
    void body.offsetHeight;
    body.style.height = "0px";
    return new Promise(function (resolve) {
      setTimeout(function () { overlay.classList.remove("open"); reset(); resolve(); }, 560);
    });
  }

  function hideNow() { overlay.classList.remove("open"); body.style.height = "0px"; reset(); pendingAsk = null; }

  function reset() {
    qnoEl.textContent = ""; textEl.textContent = "";
    form.style.display = "none"; form.classList.remove("answered"); input.value = "";
    fbEl.className = "ferman-feedback"; stampEl.textContent = ""; fbText.innerHTML = "";
    actions.innerHTML = ""; sealsEl.innerHTML = ""; sealsEl.style.display = "none";
    choicesEl.innerHTML = ""; choicesEl.classList.remove("on"); curChoices = null;
    overlay.querySelector(".ferman").classList.remove("wrong-shake");
  }

  /** Giriş/bilgi metni (soru kutusu olmadan) */
  function setText(html) {
    form.style.display = "none"; textEl.innerHTML = html;
  }

  function setSeals(total, lost) {
    sealsEl.style.display = "";
    var h = '<span class="seals-label">Kalan hak:</span>';
    for (var i = 0; i < total; i++) h += '<img class="seal' + (i >= total - lost ? " out" : "") + '" src="assets/img/muhur.png" alt="">';
    sealsEl.innerHTML = h;
  }
  function loseSeal() {
    var alive = sealsEl.querySelectorAll(".seal:not(.out)");
    var s = alive[alive.length - 1];
    if (s) s.classList.add("out", "dying");
  }

  /**
   * Soru göster.
   * choices: karıştırılmış şık listesi (yoksa yalnızca yazılı cevap)
   * mode: "choice" → şıklar hemen görünür | "text" → yazılı cevap, şıklar "Şıkları göster" ile açılır
   */
  function setQuestion(text, no, total, choices, mode) {
    qnoEl.textContent = total > 1 ? ("Soru " + no + " / " + total) : "";
    textEl.textContent = text;
    form.classList.remove("answered");
    input.value = "";
    setInputEnabled(true);
    fbEl.className = "ferman-feedback"; stampEl.textContent = ""; fbText.innerHTML = "";
    actions.innerHTML = "";
    choicesEl.innerHTML = ""; choicesEl.classList.remove("on", "answered");
    curChoices = choices && choices.length > 1 ? choices : null;
    hintUsed = false; lastWasChoice = false;
    hintBtn.style.display = curChoices ? "" : "none";
    if (curChoices && mode === "choice") showChoices();
    else form.style.display = "";
  }

  /** Oyuncunun cevabını bekle. Dönen değer: yazılan metin ya da "__SKIP__" (N tuşu) */
  function ask(signal) {
    return new Promise(function (resolve, reject) {
      pendingAsk = { resolve: resolve };
      if (!choicesEl.classList.contains("on")) setTimeout(function () { input.focus(); }, 50);
      if (signal) signal.addEventListener("abort", function () { pendingAsk = null; reject(signal.reason); }, { once: true });
    });
  }
  function skip() {
    if (pendingAsk) { var p = pendingAsk; pendingAsk = null; setInputEnabled(false); p.resolve("__SKIP__"); return true; }
    return false;
  }
  function isAsking() { return !!pendingAsk; }

  function showResult(ok, html, correctText) {
    form.classList.add("answered");
    if (choicesEl.classList.contains("on")) { markChoices(correctText); choicesEl.classList.add("answered"); }
    fbEl.className = "ferman-feedback show " + (ok ? "ok" : "bad");
    stampEl.textContent = ok ? "Doğru!" : "Yanlış";
    fbText.innerHTML = html;
    if (!ok) {
      var f = overlay.querySelector(".ferman");
      f.classList.remove("wrong-shake"); void f.offsetWidth; f.classList.add("wrong-shake");
    }
  }

  /** Tek bir eylem düğmesi göster ve tıklanmasını bekle. autoMs verilirse kendiliğinden devam eder. */
  function action(label, signal, autoMs, variant) {
    actions.innerHTML = "";
    var b = document.createElement("button");
    b.type = "button"; b.className = "btn btn-seal btn-go" + (variant === "red" ? " btn-red" : ""); b.textContent = label;
    actions.appendChild(b);
    setTimeout(function () { b.focus(); b.scrollIntoView({ block: "nearest" }); }, 60);
    return new Promise(function (resolve, reject) {
      var t = autoMs ? setTimeout(go, autoMs) : null;
      function go() { clearTimeout(t); b.disabled = true; SFX.play("click"); resolve(); }
      b.addEventListener("click", go, { once: true });
      if (signal) signal.addEventListener("abort", function () { clearTimeout(t); reject(signal.reason); }, { once: true });
    });
  }

  window.Ferman = {
    init: init, open: open, close: close, hideNow: hideNow, isOpen: isOpen, setText: setText,
    setSeals: setSeals, loseSeal: loseSeal, setQuestion: setQuestion, ask: ask, skip: skip, isAsking: isAsking,
    showResult: showResult, action: action,
    hintUsed: function () { return hintUsed; }, lastWasChoice: function () { return lastWasChoice; }
  };
})();
