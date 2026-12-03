/* store.js – tarayıcıda kalıcı veriler (localStorage): öğrenci, ayarlar, kayıtlı oyun,
 * sonuçlar (ön test / son test / oyun), şeref defteri ve rozetler.
 * İnternet ya da sunucu yoktur: veriler yalnızca bu bilgisayardaki bu tarayıcıda durur.
 * Öğretmen "Sonuçlar" ekranından hepsini CSV dosyası olarak indirebilir. */
(function () {
  "use strict";

  var mem = {}; // localStorage kapalıysa (gizli pencere vb.) oturum boyunca bellekte tut
  function get(key, def) {
    try {
      var v = localStorage.getItem(key);
      if (v != null) return JSON.parse(v);
    } catch (e) { if (key in mem) return mem[key]; }
    return key in mem ? mem[key] : def;
  }
  function set(key, val) {
    mem[key] = val;
    try { localStorage.setItem(key, JSON.stringify(val)); } catch (e) { /* bellekte kalır */ }
  }
  function del(key) {
    delete mem[key];
    try { localStorage.removeItem(key); } catch (e) { /* yok say */ }
  }

  /* ---------- öğrenci ---------- */
  var Profile = {
    get: function () { return get("kf_profile", { name: "", cls: "" }); },
    set: function (name, cls) { set("kf_profile", { name: String(name || "").trim().slice(0, 40), cls: String(cls || "").trim().slice(0, 20) }); },
    label: function () { var p = Profile.get(); return p.name ? p.name + (p.cls ? " (" + p.cls + ")" : "") : "Misafir"; },
    key: function () { var p = Profile.get(); return (p.name || "Misafir").toLocaleLowerCase("tr") + "|" + (p.cls || "").toLocaleLowerCase("tr"); }
  };

  /* ---------- ayarlar ---------- */
  var DEFAULTS = { font: 1, cb: false, tts: false, music: true, rotateOk: false, mode: null };
  var Settings = {
    all: function () { var s = get("kf_settings", {}), o = {}; for (var k in DEFAULTS) o[k] = k in s ? s[k] : DEFAULTS[k]; return o; },
    get: function (k) { return Settings.all()[k]; },
    set: function (k, v) {
      var s = Settings.all(); s[k] = v; set("kf_settings", s);
      document.dispatchEvent(new CustomEvent("settingschange", { detail: { key: k, value: v } }));
    }
  };

  /* ---------- kayıtlı oyun (tarayıcı kapanınca kaldığı yerden devam) ---------- */
  var Save = {
    load: function () { var s = get("kf_save", null); return s && s.v === 1 ? s : null; },
    save: function (o) { o.v = 1; o.when = Date.now(); set("kf_save", o); },
    clear: function () { del("kf_save"); }
  };

  /* ---------- sonuçlar ---------- */
  var Results = {
    all: function () { return get("kf_results", []); },
    add: function (rec) {
      var p = Profile.get();
      rec.name = rec.name || p.name || "Misafir";
      rec.cls = rec.cls != null ? rec.cls : p.cls;
      rec.date = rec.date || new Date().toISOString();
      var list = Results.all(); list.push(rec);
      if (list.length > 2000) list = list.slice(-2000);
      set("kf_results", list);
      return rec;
    },
    clear: function () { del("kf_results"); },
    /** Aynı öğrencinin en son ön testi */
    lastOf: function (type, key) {
      var list = Results.all(), k = key || Profile.key();
      for (var i = list.length - 1; i >= 0; i--) {
        var r = list[i];
        if (r.type === type && ((r.name || "").toLocaleLowerCase("tr") + "|" + (r.cls || "").toLocaleLowerCase("tr")) === k) return r;
      }
      return null;
    }
  };

  var TYPE_NAMES = { on: "Ön test", son: "Son test", oyun: "Oyun" };
  function csvCell(v) {
    v = v == null ? "" : String(v);
    return /[";\n\r]/.test(v) ? '"' + v.replace(/"/g, '""') + '"' : v;
  }
  function fmtDate(iso) {
    var d = new Date(iso);
    function p(n) { return (n < 10 ? "0" : "") + n; }
    return p(d.getDate()) + "." + p(d.getMonth() + 1) + "." + d.getFullYear() + " " + p(d.getHours()) + ":" + p(d.getMinutes());
  }
  /** Excel'in Türkçe sürümü noktalı virgülü ayraç kabul eder; UTF-8 BOM Türkçe harfleri korur. */
  function toCSV() {
    var rows = [["Tarih", "Öğrenci", "Sınıf", "Tür", "Zorluk", "Puan", "Doğru", "Soru", "Başarı %", "Ulaşılan durak", "Süre (sn)", "Bitirdi", "Yanlış yapılan konular"]];
    Results.all().forEach(function (r) {
      rows.push([fmtDate(r.date), r.name, r.cls, TYPE_NAMES[r.type] || r.type, r.diff || "", r.score != null ? r.score : "",
        r.correct, r.total, r.total ? Math.round(r.correct / r.total * 100) : "", r.reached || "", r.secs || "",
        r.type === "oyun" ? (r.done ? "evet" : "hayır") : "", (r.wrong || []).join(" | ")]);
    });
    return "﻿" + rows.map(function (r) { return r.map(csvCell).join(";"); }).join("\r\n");
  }
  function download(filename, text, mime) {
    if (window.AndroidBridge) { // Android uygulaması: dosya "İndirilenler" klasörüne kaydedilir
      var where = AndroidBridge.saveFile(filename, text, mime || "text/csv");
      alert(where ? "Dosya kaydedildi:\n" + where : "Dosya kaydedilemedi.");
      return;
    }
    var blob = new Blob([text], { type: mime || "text/csv;charset=utf-8" });
    var a = document.createElement("a");
    a.href = URL.createObjectURL(blob); a.download = filename;
    document.body.appendChild(a); a.click();
    setTimeout(function () { URL.revokeObjectURL(a.href); a.remove(); }, 1000);
  }

  /* ---------- şeref defteri ---------- */
  var Scores = {
    all: function () { return get("kf_scores", []); },
    /** Puanı ekler, sıralamadaki yerini döndürür (1 tabanlı, ilk 10'a giremezse 0) */
    add: function (rec) {
      var list = Scores.all();
      rec.name = rec.name || Profile.label(); rec.date = new Date().toISOString();
      list.push(rec);
      list.sort(function (a, b) { return b.score - a.score || (a.secs || 0) - (b.secs || 0); });
      var rank = list.indexOf(rec) + 1;
      set("kf_scores", list.slice(0, 10));
      return rank <= 10 ? rank : 0;
    },
    clear: function () { del("kf_scores"); }
  };

  /* ---------- rozetler ---------- */
  var BADGES = [
    { id: "kurulus", icon: "☾", name: "Kuruluş Beyi", desc: "1326–1354 duraklarını ilk denemede bildin" },
    { id: "rumeli", icon: "⚔", name: "Rumeli Akıncısı", desc: "1354–1389 duraklarını ilk denemede bildin" },
    { id: "fetret", icon: "⚑", name: "Fetret'i Atlattın", desc: "1413 Çamurlu durağını geçtin" },
    { id: "fatih", icon: "★", name: "Fatih", desc: "İstanbul'u fethettin" },
    { id: "hatasiz", icon: "✦", name: "Hatasız Sefer", desc: "Oyunu hiç yanlış yapmadan bitirdin" },
    { id: "zor", icon: "✒", name: "Kalem Ehli", desc: "Oyunu Zor modda bitirdin" },
    { id: "ipucusuz", icon: "✎", name: "Kendi Bilgisiyle", desc: "Zor modda hiç şık ipucu almadan bitirdin" },
    { id: "harita", icon: "⌖", name: "Harita Ustası", desc: "Bir oyunda en az 3 harita sorusunun hepsini bildin" },
    { id: "kronoloji", icon: "⌛", name: "Kronoloji Ustası", desc: "Bir oyunda en az 2 sıralama sorusunun hepsini bildin" },
    { id: "gelisim", icon: "▲", name: "Gelişim", desc: "Son testte ön testten daha yüksek puan aldın" }
  ];
  var Badges = {
    DEFS: BADGES,
    earned: function (key) { return (get("kf_badges", {})[key || Profile.key()]) || []; },
    /** Yeni kazanılanları kaydeder ve döndürür */
    award: function (ids, key) {
      var all = get("kf_badges", {}), k = key || Profile.key(), have = all[k] || [], fresh = [];
      ids.forEach(function (id) { if (have.indexOf(id) < 0) { have.push(id); fresh.push(id); } });
      all[k] = have; set("kf_badges", all);
      return fresh;
    },
    def: function (id) { for (var i = 0; i < BADGES.length; i++) if (BADGES[i].id === id) return BADGES[i]; return null; },
    clear: function () { del("kf_badges"); }
  };

  /* ---------- yanlış yapılan sorular (Tekrar modu için, öğrenci başına) ---------- */
  var Mistakes = {
    list: function (key) { return (get("kf_mistakes", {})[key || Profile.key()]) || []; },
    add: function (year, q) {
      var all = get("kf_mistakes", {}), k = Profile.key(), l = all[k] || [];
      if (!l.some(function (m) { return m.year === year && m.q === q; })) l.push({ year: year, q: q, n: 0 });
      all[k] = l.slice(-200); set("kf_mistakes", all);
    },
    remove: function (year, q) {
      var all = get("kf_mistakes", {}), k = Profile.key(), l = all[k] || [];
      all[k] = l.filter(function (m) { return !(m.year === year && m.q === q); }); set("kf_mistakes", all);
    },
    clear: function () { del("kf_mistakes"); }
  };

  window.Store = {
    get: get, set: set, del: del, Profile: Profile, Settings: Settings, Save: Save, Results: Results,
    Scores: Scores, Badges: Badges, Mistakes: Mistakes, toCSV: toCSV, download: download, fmtDate: fmtDate, TYPE_NAMES: TYPE_NAMES
  };
})();
