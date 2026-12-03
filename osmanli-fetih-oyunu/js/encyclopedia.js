/* encyclopedia.js – Ansiklopedi ekranı: kişiler, savaşlar, devletler ve şehirler için kısa bilgi kartları.
 * Veriler data/ansiklopedi.js (window.ENCYCLOPEDIA). Arama Türkçe harflere duyarsızdır. */
(function () {
  "use strict";
  var api = null, cat = "", CATS = { kisi: "Kişi", savas: "Savaş", devlet: "Devlet / Beylik", sehir: "Şehir" };
  function $(id) { return document.getElementById(id); }
  function esc(s) { return String(s).replace(/[&<>"']/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]; }); }
  function norm(s) { return window.Answer ? Answer.normalize(s) : String(s).toLowerCase(); }

  function render() {
    var data = window.ENCYCLOPEDIA || [];
    var q = norm($("encSearch").value.trim());
    var list = data.filter(function (e) {
      if (cat && e.cat !== cat) return false;
      if (!q) return true;
      return norm(e.name + " " + e.text + " " + (e.years || "")).indexOf(q) >= 0;
    }).sort(function (a, b) { return (a.stage || 0) - (b.stage || 0) || a.name.localeCompare(b.name, "tr"); });
    var h = "";
    if (!list.length) h = "<p class='review-empty'>Sonuç bulunamadı.</p>";
    list.forEach(function (e) {
      h += "<article class='enc-item cat-" + e.cat + "'>" +
        "<header><b>" + esc(e.name) + "</b>" + (e.years ? "<span class='enc-years'>" + esc(e.years) + "</span>" : "") +
        "<span class='enc-cat'>" + (CATS[e.cat] || "") + "</span></header>" +
        "<p>" + esc(e.text) + "</p>" +
        "<footer>" + (e.stage ? "<span>Oyundaki durak: <b>" + e.stage + "</b></span>" : "") +
        (e.src ? "<a href='" + esc(e.src) + "' target='_blank' rel='noopener'>Kaynak: TDV İslâm Ansiklopedisi</a>" : "") + "</footer></article>";
    });
    $("encList").innerHTML = h;
  }

  function open(query) {
    $("encSearch").value = query || "";
    render();
    $("encList").scrollTop = 0;
    api.showScreen("enc");
    if (!query) setTimeout(function () { $("encSearch").focus(); }, 100);
  }

  function init(o) {
    api = o;
    $("encSearch").addEventListener("input", render);
    $("encTabs").addEventListener("click", function (e) {
      var b = e.target.closest("button[data-c]");
      if (!b) return;
      cat = b.getAttribute("data-c");
      $("encTabs").querySelectorAll("button").forEach(function (x) { x.classList.toggle("on", x === b); });
      SFX.play("click"); render();
    });
    $("encBack").onclick = function () { SFX.play("click"); api.showScreen("menu"); };
  }

  window.Encyclopedia = { init: init, open: open, count: function () { return (window.ENCYCLOPEDIA || []).length; } };
})();
