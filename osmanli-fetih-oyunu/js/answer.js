/* answer.js – cevap normalleştirme ve karşılaştırma */
(function (root) {
  "use strict";

  var LETTERS = { "ç": "c", "ğ": "g", "ı": "i", "ö": "o", "ş": "s", "ü": "u", "â": "a", "î": "i", "û": "u", "é": "e" };
  var ROMAN = { i: "1", ii: "2", iii: "3", iv: "4", v: "5", vi: "6", vii: "7", viii: "8", ix: "9", x: "10", xi: "11", xii: "12" };
  var ORDINAL = { birinci: "1", ikinci: "2", ucuncu: "3", dorduncu: "4", besinci: "5" };

  // Karşılaştırmadan önce iki taraftan da çıkarılan kelimeler
  var STOPWORDS = ["bey", "beyi", "gazi", "pasa", "sultan", "han", "hazretleri",
    "savasi", "savas", "muharebesi", "muharebe", "ovasi", "kalesi", "nehri", "bogazi", "sehri"];

  function normalize(text) {
    var s = String(text == null ? "" : text);
    try { s = s.toLocaleLowerCase("tr"); } catch (e) { s = s.toLowerCase(); }
    s = s.replace(/i̇/g, "i"); // "İ".toLowerCase() bazı ortamlarda i + birleşik nokta verir
    s = s.replace(/[çğıöşüâîûé]/g, function (c) { return LETTERS[c]; });
    // Roma rakamı + nokta: "ii." → "2", "i." → "1"
    s = s.replace(/(^|[^a-z0-9])(xii|xi|x|ix|viii|vii|vi|iv|v|i{1,3})\.(?=\s|$|[^a-z0-9])/g, function (m, pre, r) { return pre + ROMAN[r] + " "; });
    // Tire ve eğik çizgi boşluğa, diğer noktalama silinir
    s = s.replace(/[-–—\/_]+/g, " ");
    s = s.replace(/[^a-z0-9\s]/g, "");
    s = s.replace(/\s+/g, " ").trim();
    // Tek başına duran Roma rakamları ve sıra sayıları: "ii murad", "ikinci murad"
    s = s.split(" ").map(function (w) {
      if (ROMAN[w]) return ROMAN[w];
      if (ORDINAL[w]) return ORDINAL[w];
      return w;
    }).join(" ");
    return s;
  }

  function stripStopwords(norm) {
    var words = norm.split(" ").filter(function (w) { return w && STOPWORDS.indexOf(w) === -1; });
    return words.length ? words.join(" ") : norm;
  }

  function levenshtein(a, b) {
    if (a === b) return 0;
    var m = a.length, n = b.length;
    if (!m) return n;
    if (!n) return m;
    var prev = new Array(n + 1), cur = new Array(n + 1), i, j;
    for (j = 0; j <= n; j++) prev[j] = j;
    for (i = 1; i <= m; i++) {
      cur[0] = i;
      for (j = 1; j <= n; j++) {
        var cost = a.charCodeAt(i - 1) === b.charCodeAt(j - 1) ? 0 : 1;
        cur[j] = Math.min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + cost);
      }
      var t = prev; prev = cur; cur = t;
    }
    return prev[n];
  }

  function digits(s) { return (s.match(/[0-9]+/g) || []).join(" "); }

  /** Cevap doğru mu? answers: kabul edilen yazımlar dizisi */
  function check(input, answers) {
    var inNorm = normalize(input);
    if (!inNorm) return false;
    var inKey = stripStopwords(inNorm);
    for (var k = 0; k < answers.length; k++) {
      var aNorm = normalize(answers[k]);
      var aKey = stripStopwords(aNorm);
      if (inNorm === aNorm || inKey === aKey) return true;
      // bir harf hatası kabul edilir; ama sayılar (II. / I. Murad, yıllar) tam tutmalı
      if (inKey.length > 5 && digits(inKey) === digits(aKey) && levenshtein(inKey, aKey) <= 1) return true;
    }
    return false;
  }

  /* ---- Birim testleri (?test=1) ---- */
  var TESTS = [
    // [girdi, kabul edilenler, beklenen]
    ["Orhan Gazi", ["orhan", "orhan bey", "orhan gazi"], true],
    ["orhan bey", ["orhan"], true],
    ["ORHAN", ["orhan bey"], true],
    ["II. Murad", ["1 murad", "murad"], false],
    ["II. Andronikos", ["3 andronikos"], false],
    ["XI. Konstantinos", ["11 konstantinos"], true],
    ["1435", ["1453"], false],
    ["  Orhan   Bey!! ", ["orhan"], true],
    ["Osman", ["orhan"], false],
    ["I. Murad", ["1 murad"], true],
    ["ı. murad", ["1 murad"], true],
    ["II. Murad", ["2 murad"], true],
    ["ikinci Murad", ["2 murad"], true],
    ["II Mehmed", ["2 mehmed"], true],
    ["2. Mehmed", ["2 mehmed"], true],
    ["Fatih Sultan Mehmed", ["fatih sultan mehmed"], true],
    ["Fatih Sultan Mehmet", ["fatih sultan mehmed"], true],
    ["Çimpe Kalesi", ["cimpe"], true],
    ["ÇİMPE", ["cimpe"], true],
    ["Kosova Savaşı", ["kosova"], true],
    ["I. Kosova Muharebesi", ["1 kosova"], true],
    ["Çubuk Ovası", ["ankara", "cubuk"], true],
    ["Meriç Nehri", ["meric"], true],
    ["Balıkesir", ["balikesir"], true],
    ["Balikesr", ["balikesir"], true],          // 1 harf eksik, uzun kelime
    ["Bal", ["balikesir"], false],
    ["Burs", ["bursa"], false],                 // 5 karakter veya kısa: hata kabul edilmez
    ["1327", ["1326"], false],
    ["1326", ["1326"], true],
    ["Yıldırım Beyazıt", ["yildirim beyazit"], true],
    ["Yıldırım Bayezıd", ["yildirim bayezid"], true],
    ["Lala Şahin Paşa", ["lala sahin"], true],
    ["Hüdavendigâr", ["hudavendigar"], true],
    ["Şeyh Bedreddin", ["seyh bedreddin"], true],
    ["Amasya-Tokat", ["amasya tokat"], true],
    ["Germiyanoğulları", ["germiyanogullari"], true],
    ["Selanik'", ["selanik"], true],
    ["", ["selanik"], false],
    ["İznik", ["iznik"], true],
    ["Kadı Burhaneddin", ["kadi burhaneddin"], true],
    ["Rumeli Hisarı", ["rumeli hisari"], true],
    ["Anadolu Hisarı", ["rumeli hisari"], false]
  ];

  function runTests() {
    return TESTS.map(function (t) {
      var got = check(t[0], t[1]);
      return { input: t[0], answers: t[1], expected: t[2], got: got, ok: got === t[2], norm: normalize(t[0]) };
    });
  }

  var api = { normalize: normalize, stripStopwords: stripStopwords, levenshtein: levenshtein, check: check, runTests: runTests };
  root.Answer = api;
  if (typeof module !== "undefined" && module.exports) module.exports = api;
})(typeof window !== "undefined" ? window : globalThis);
