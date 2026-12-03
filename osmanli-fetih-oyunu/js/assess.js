/* assess.js – ön test / son test. Aynı soru listesi (window.ASSESS) iki testte de sorulur;
 * sıra ve şıklar karışır, test sırasında doğru cevap gösterilmez. Sonuç Store.Results'a yazılır. */
(function () {
  "use strict";
  var api = null, items = [], cur = 0, answers = [], type = "on", choices = [];
  function $(id) { return document.getElementById(id); }
  function shuffle(a) {
    a = a.slice();
    for (var i = a.length - 1; i > 0; i--) { var j = Math.floor(Math.random() * (i + 1)), t = a[i]; a[i] = a[j]; a[j] = t; }
    return a;
  }

  /** ASSESS satırlarını havuzdaki sorulara çevir */
  function resolve() {
    var out = [], missing = [];
    (window.ASSESS || []).forEach(function (row) {
      var found = null;
      STAGES.forEach(function (s) {
        if (s.year !== row[0]) return;
        (s.questions || []).forEach(function (q) { if (!found && q.q.indexOf(row[1]) === 0 && q.choices && q.choices.length >= 3) found = q; });
      });
      if (found) out.push({ year: row[0], q: found }); else missing.push(row[0] + ": " + row[1]);
    });
    return { list: out, missing: missing };
  }

  function view(id) { ["asIntro", "asRun", "asDone"].forEach(function (v) { $(v).hidden = v !== id; }); }

  function fillIntro() {
    var p = Store.Profile.get(), n = resolve().list.length;
    $("asCount").textContent = n;
    $("asWho").textContent = p.name ? Store.Profile.label() : "—";
    $("asNameHint").style.display = p.name ? "none" : "";
    $("asPre").disabled = $("asPost").disabled = !p.name;
    var pre = Store.Results.lastOf("on"), post = Store.Results.lastOf("son"), h = "";
    if (pre) h += "<div>Son ön test: <b>" + pre.correct + " / " + pre.total + "</b> <small>(" + Store.fmtDate(pre.date) + ")</small></div>";
    if (post) h += "<div>Son son test: <b>" + post.correct + " / " + post.total + "</b> <small>(" + Store.fmtDate(post.date) + ")</small></div>";
    $("asLast").innerHTML = h;
  }

  function open() {
    fillIntro(); view("asIntro"); api.showScreen("assess");
  }

  function start(t) {
    type = t; cur = 0; answers = [];
    items = shuffle(resolve().list);
    if (!items.length) return;
    $("asTitle").textContent = t === "on" ? "Ön Test" : "Son Test";
    view("asRun");
    show();
  }

  var LETTERS = ["A", "B", "C", "D"];
  function show() {
    var it = items[cur];
    $("asNo").textContent = (cur + 1) + " / " + items.length;
    $("asBar").style.width = (cur / items.length * 100) + "%";
    $("asQ").textContent = it.q.q;
    choices = shuffle([it.q.a || it.q.answers[0]].concat(it.q.choices.slice(0, 3)));
    var box = $("asChoices"), h = "";
    choices.forEach(function (c, i) { h += '<button type="button" class="choice" data-i="' + i + '"><b>' + LETTERS[i] + "</b><span></span></button>"; });
    box.innerHTML = h;
    box.querySelectorAll(".choice span").forEach(function (sp, i) { sp.textContent = choices[i]; });
    setTimeout(function () { var f = box.querySelector(".choice"); if (f) f.focus(); }, 60);
    if (window.Speech) Speech.say(it.q.q + ". " + choices.map(function (c, i) { return LETTERS[i] + ": " + c; }).join(". "));
  }

  function pick(i) {
    var it = items[cur];
    var right = it.q.a || it.q.answers[0];
    answers.push({ year: it.year, q: it.q.q, a: right, your: choices[i], ok: choices[i] === right });
    SFX.play("click");
    cur++;
    if (cur < items.length) show(); else finish();
  }

  function finish() {
    if (window.Speech) Speech.stop();
    var correct = answers.filter(function (a) { return a.ok; }).length;
    var pre = type === "son" ? Store.Results.lastOf("on") : null;
    Store.Results.add({
      type: type, correct: correct, total: answers.length, score: Math.round(correct / answers.length * 100),
      wrong: answers.filter(function (a) { return !a.ok; }).map(function (a) { return a.year + " " + a.q; })
    });
    $("asDoneTitle").textContent = type === "on" ? "Ön test tamamlandı" : "Son test tamamlandı";
    var st = "<div><span>Doğru</span><b>" + correct + " / " + answers.length + "</b></div>";
    var msg = "";
    var fresh = [];
    if (pre) {
      st += "<div><span>Ön test</span><b>" + pre.correct + " / " + pre.total + "</b></div>";
      var diff = correct - pre.correct;
      st += "<div><span>Fark</span><b class='" + (diff > 0 ? "up" : diff < 0 ? "down" : "") + "'>" + (diff > 0 ? "+" : "") + diff + "</b></div>";
      msg = diff > 0 ? "Harika! Oyundan sonra " + diff + " soru daha fazla bildin." : diff === 0 ? "Ön testle aynı sayıda doğru yaptın." : "Bu sefer biraz daha az doğru yaptın. Oyunu bir kez daha oynayıp tekrar deneyebilirsin.";
      if (diff > 0) fresh = Store.Badges.award(["gelisim"]);
    } else if (type === "on") {
      msg = "Şimdi oyunu oyna. Oyunu bitirdikten sonra son testi çöz ve ne kadar geliştiğini gör!";
    } else {
      msg = "Bu öğrenci adıyla bir ön test bulunamadı; karşılaştırma yapılamadı.";
    }
    $("asStats").innerHTML = st;
    $("asMsg").textContent = msg;
    api.renderBadges($("asBadges"), fresh);
    $("asBar").style.width = "100%";
    view("asDone");
    SFX.play(pre && correct > pre.correct ? "fanfare" : "seal");
  }

  function init(o) {
    api = o;
    $("asPre").onclick = function () { SFX.play("click"); start("on"); };
    $("asPost").onclick = function () { SFX.play("click"); start("son"); };
    $("asBack").onclick = $("asDoneBack").onclick = function () { SFX.play("click"); api.showScreen("menu"); };
    $("asQuit").onclick = function () { if (window.Speech) Speech.stop(); fillIntro(); view("asIntro"); };
    $("asChoices").addEventListener("click", function (e) {
      var b = e.target.closest("button[data-i]");
      if (b) pick(+b.getAttribute("data-i"));
    });
    document.addEventListener("keydown", function (e) {
      if ($("asRun").hidden || !$("assess").classList.contains("open") || e.ctrlKey || e.metaKey || e.altKey) return;
      var n = parseInt(e.key, 10);
      if (n >= 1 && n <= choices.length) { e.preventDefault(); pick(n - 1); }
    });
  }

  function running() { return $("assess").classList.contains("open") && !$("asRun").hidden; }

  window.Assess = { init: init, open: open, resolve: resolve, running: running };
})();
