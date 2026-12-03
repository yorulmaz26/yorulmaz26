/* speech.js – soruları ve açıklamaları tarayıcının Türkçe sesiyle okur (Web Speech API).
 * İnternet gerekmez; bilgisayarda Türkçe ses yüklü olmalıdır (Windows: "Microsoft Tolga",
 * Android/Chrome: Google Türkçe). Ses yoksa ayar ekranında uyarı görünür. */
(function () {
  "use strict";
  var synth = window.speechSynthesis || null;
  // Android uygulamasında WebView sesli okuma yapamaz; telefonun kendi Türkçe sesi kullanılır (android/ klasörü)
  var nativeTTS = window.AndroidTTS || null;
  if (nativeTTS) {
    window.Speech = {
      supported: function () { return true; },
      hasTurkish: function () { try { return !!nativeTTS.hasTurkish(); } catch (e) { return false; } },
      enabled: function () { return !!(window.Store && Store.Settings.get("tts")); },
      say: function (text, force) {
        if (!force && !(window.Store && Store.Settings.get("tts"))) return;
        text = String(text || "").replace(/\s+/g, " ").trim();
        if (text) try { nativeTTS.speak(text); } catch (e) { /* yok say */ }
      },
      stop: function () { try { nativeTTS.stop(); } catch (e) { /* yok say */ } }
    };
    return;
  }
  var voice = null;

  function pickVoice() {
    if (!synth) return null;
    var vs = synth.getVoices() || [];
    voice = null;
    for (var i = 0; i < vs.length; i++) if (/^tr(-|_|$)/i.test(vs[i].lang)) { voice = vs[i]; if (vs[i].localService) break; }
    return voice;
  }
  if (synth) {
    pickVoice();
    if ("onvoiceschanged" in synth) synth.addEventListener("voiceschanged", pickVoice);
  }

  function enabled() { return !!(synth && window.Store && Store.Settings.get("tts")); }

  /** Metni oku (önceki okumayı keser). force: ayar kapalı olsa da oku (🔊 düğmesi) */
  function say(text, force) {
    if (!synth || (!force && !enabled())) return;
    text = String(text || "").replace(/\s+/g, " ").trim();
    if (!text) return;
    try {
      synth.cancel();
      var u = new SpeechSynthesisUtterance(text);
      u.lang = "tr-TR"; u.rate = 0.95;
      if (voice || pickVoice()) u.voice = voice;
      synth.speak(u);
    } catch (e) { /* okuma hatası oyunu durdurmasın */ }
  }
  function stop() { try { if (synth) synth.cancel(); } catch (e) { /* yok say */ } }

  window.Speech = {
    supported: function () { return !!synth; },
    hasTurkish: function () { return !!(voice || pickVoice()); },
    enabled: enabled, say: say, stop: stop
  };
})();
