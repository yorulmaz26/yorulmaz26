/* practice.js – Tekrar modu: öğrencinin oyunda yanlış yaptığı sorular (Store.Mistakes) ya da
 * karışık sorular, harita ve savaş olmadan hızlıca tekrar edilir. Doğru bilinen soru listeden çıkar.
 * Her sorudan sonra doğru cevap ve kısa açıklama gösterilir. Puan verilmez. */
(function () {
  "use strict";
  var api = null, items = [], cur = 0, okCount = 0, cleared = 0, choices = [], fromMistakes = false, answered = false;
  var LETTERS = ["A", "B", "C", "D"];
  function $(id) { return document.getElementById(id); }
  function esc(s) { return String(s).replace(/[&<>"']/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]; }); }
  function shuffle(a) {
    a = a.slice();
    for (var i = a.length - 1; i > 0; i--) { var j = Math.floor(Math.random() * (i + 1)), t = a[i]; a[i] = a[j]; a[j] = t; }
    return a;
  }
  function find(year, text) {
    for (var i = 0; i < STAGES.length; i++) {
      var s = STAGES[i];
      if (s.year !== year) continue;
      var qs = s.questions || [];
      for (var k = 0; k < qs.length; k++) if (qs[k].q === text && qs[k].choices) return { s: s, q: qs[k] };
    }
    return null;
  }
  function mistakes() { return Store.Mistakes.list().map(function (m) { return find(m.year, m.q); }).filter(Boolean); }

  function view(id) { ["prIntro", "prRun", "prDone"].forEach(function (v) { $(v).hidden = v !== id; }); }

  function fillIntro() {
    var n = mistakes().length;
    $("prCount").textContent = n;
    $("prMine").disabled = !n;
    $("prMineNote").textContent = n ? "" : "Şu an tekrar edilecek yanlışın yok. Oyunda yanlış yaptığın sorular buraya eklenir.";
    // dönem seçimi
    var sel = $("prEra");
    if (!sel.options.length) {
      [["Bütün dönemler", 1299, 1453], ["Kuruluş (1326–1354)", 1326, 1354], ["Rumeli'de ilerleme (1362–1389)", 1362, 1389],
        ["Yıldırım ve Ankara (1397–1402)", 1397, 1402], ["Fetret ve toparlanma (1403–1416)", 1403, 1416], ["II. Murad ve fetih (1425–1453)", 1425, 1453]]
        .forEach(function (e) { var o = document.createElement("option"); o.value = e[1] + "-" + e[2]; o.textContent = e[0]; sel.appendChild(o); });
    }
  }
  function open() { fillIntro(); view("prIntro"); api.showScreen("practice"); }
  function openMistakes() { fillIntro(); startMine(); api.showScreen("practice"); }

  function startMine() {
    var list = mistakes();
    if (!list.length) { open(); return; }
    fromMistakes = true; begin(shuffle(list));
  }
  function startMixed() {
    var r = $("prEra").value.split("-").map(Number), pool = [];
    STAGES.forEach(function (s) {
      if (s.year < r[0] || s.year > r[1]) return;
      (s.questions || []).forEach(function (q) { if (!q.type && q.choices && q.choices.length >= 3) pool.push({ s: s, q: q }); });
    });
    fromMistakes = false; begin(shuffle(pool).slice(0, 10));
  }
  function begin(list) {
    items = list; cur = 0; okCount = 0; cleared = 0;
    $("prTitle").textContent = fromMistakes ? "Yanlışlarımı tekrar" : "Karışık tekrar";
    view("prRun"); show();
  }

  function show() {
    var it = items[cur];
    answered = false;
    $("prNo").textContent = (cur + 1) + " / " + items.length;
    $("prBar").style.width = (cur / items.length * 100) + "%";
    $("prYear").textContent = it.s.year + " · " + it.s.place;
    $("prQ").textContent = it.q.q;
    choices = shuffle([it.q.a || it.q.answers[0]].concat(it.q.choices.slice(0, 3)));
    var box = $("prChoices"), h = "";
    choices.forEach(function (c, i) { h += '<button type="button" class="choice" data-i="' + i + '"><b>' + LETTERS[i] + "</b><span></span></button>"; });
    box.innerHTML = h; box.classList.remove("answered");
    box.querySelectorAll(".choice span").forEach(function (sp, i) { sp.textContent = choices[i]; });
    $("prFb").className = "ferman-feedback"; $("prFbText").innerHTML = ""; $("prStamp").textContent = "";
    $("prNext").hidden = true;
    setTimeout(function () { var f = box.querySelector(".choice"); if (f) f.focus(); }, 60);
    if (window.Speech) Speech.say(it.q.q + ". " + choices.map(function (c, i) { return LETTERS[i] + ": " + c; }).join(". "));
  }

  function pick(i) {
    if (answered) return;
    answered = true;
    var it = items[cur], right = it.q.a || it.q.answers[0], ok = choices[i] === right;
    var box = $("prChoices");
    box.querySelectorAll(".choice").forEach(function (b, k) {
      b.disabled = true;
      if (choices[k] === right) b.classList.add("right"); else if (k === i) b.classList.add("wrong");
    });
    box.classList.add("answered");
    var why = it.q.why || it.s.info;
    if (ok) {
      okCount++;
      if (fromMistakes) { Store.Mistakes.remove(it.s.year, it.q.q); cleared++; }
      SFX.play("correct");
    } else {
      if (!fromMistakes) Store.Mistakes.add(it.s.year, it.q.q);
      SFX.play("wrong");
    }
    $("prFb").className = "ferman-feedback show " + (ok ? "ok" : "bad");
    $("prStamp").textContent = ok ? "Doğru!" : "Yanlış";
    $("prFbText").innerHTML = "<div class='fb-answer'>Doğru cevap: <b>" + esc(right) + "</b></div><div class='fb-info'>" + esc(why) + "</div>";
    if (window.Speech) Speech.say((ok ? "Doğru! " : "Yanlış. Doğru cevap: " + right + ". ") + why);
    $("prNext").hidden = false;
    $("prNext").textContent = cur + 1 < items.length ? "Sonraki Soru" : "Bitir";
    setTimeout(function () { $("prNext").focus(); $("prNext").scrollIntoView({ block: "nearest" }); }, 60);
  }

  function next() {
    SFX.play("click");
    cur++;
    if (cur < items.length) { show(); return; }
    if (window.Speech) Speech.stop();
    $("prBar").style.width = "100%";
    $("prStats").innerHTML = "<div><span>Doğru</span><b>" + okCount + " / " + items.length + "</b></div>" +
      (fromMistakes ? "<div><span>Listeden çıkan</span><b>" + cleared + "</b></div>" : "") +
      "<div><span>Kalan yanlış</span><b>" + mistakes().length + "</b></div>";
    var left = mistakes().length;
    $("prMsg").textContent = okCount === items.length ? "Hepsini bildin, tebrikler!" :
      left ? "Bilemediğin sorular listende kaldı. Biraz sonra tekrar dene." : "Güzel çalıştın!";
    view("prDone");
    SFX.play("seal");
  }

  function init(o) {
    api = o;
    $("prMine").onclick = function () { SFX.play("click"); startMine(); };
    $("prMixed").onclick = function () { SFX.play("click"); startMixed(); };
    $("prBack").onclick = $("prDoneBack").onclick = function () { SFX.play("click"); if (window.Speech) Speech.stop(); api.home(); };
    $("prAgain").onclick = function () { SFX.play("click"); fillIntro(); view("prIntro"); };
    $("prQuit").onclick = function () { if (window.Speech) Speech.stop(); fillIntro(); view("prIntro"); };
    $("prNext").onclick = next;
    $("prChoices").addEventListener("click", function (e) {
      var b = e.target.closest("button[data-i]");
      if (b) pick(+b.getAttribute("data-i"));
    });
    document.addEventListener("keydown", function (e) {
      if (!$("practice").classList.contains("open") || $("prRun").hidden || e.ctrlKey || e.metaKey || e.altKey) return;
      var n = parseInt(e.key, 10);
      if (!answered && n >= 1 && n <= choices.length) { e.preventDefault(); pick(n - 1); }
    });
  }

  window.Practice = { init: init, open: open, openMistakes: openMistakes, count: function () { return mistakes().length; } };
})();
