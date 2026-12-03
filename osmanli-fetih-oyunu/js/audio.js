/* audio.js – Web Audio ile sentez sesler (dosya gerekmez) ve sessize alma.
 * assets/sfx/ klasörüne aynı adla .mp3/.ogg koymak gerekmez; isteğe bağlıdır. */
(function () {
  "use strict";
  var ctx = null, master = null, noiseBuf = null;
  var muted = false;
  try { muted = localStorage.getItem("kf_muted") === "1"; } catch (e) { /* yok say */ }

  function ensure() {
    if (ctx) { if (ctx.state === "suspended") ctx.resume(); return ctx; }
    var AC = window.AudioContext || window.webkitAudioContext;
    if (!AC) return null;
    ctx = new AC();
    master = ctx.createGain();
    master.gain.value = muted ? 0 : (window.CONFIG && CONFIG.volume != null ? CONFIG.volume : 0.25);
    master.connect(ctx.destination);
    noiseBuf = ctx.createBuffer(1, ctx.sampleRate * 1, ctx.sampleRate);
    var d = noiseBuf.getChannelData(0);
    for (var i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1;
    return ctx;
  }

  function env(g, t, a, peak, dec) {
    g.gain.setValueAtTime(0.0001, t);
    g.gain.exponentialRampToValueAtTime(peak, t + a);
    g.gain.exponentialRampToValueAtTime(0.0001, t + a + dec);
  }
  function tone(freq, t, dur, type, peak, slideTo) {
    var o = ctx.createOscillator(), g = ctx.createGain();
    o.type = type || "sine"; o.frequency.setValueAtTime(freq, t);
    if (slideTo) o.frequency.exponentialRampToValueAtTime(slideTo, t + dur);
    env(g, t, 0.005, peak || 0.5, dur);
    o.connect(g); g.connect(master); o.start(t); o.stop(t + dur + 0.05);
  }
  function noise(t, dur, freq, q, peak, type) {
    var s = ctx.createBufferSource(), f = ctx.createBiquadFilter(), g = ctx.createGain();
    s.buffer = noiseBuf; f.type = type || "bandpass"; f.frequency.value = freq; f.Q.value = q || 1;
    env(g, t, 0.002, peak || 0.5, dur);
    s.connect(f); f.connect(g); g.connect(master); s.start(t); s.stop(t + dur + 0.05);
  }

  var SOUNDS = {
    clash: function (t) {
      noise(t, 0.25, 3800, 2, 0.7, "highpass");
      [1210, 1780, 2630, 3410].forEach(function (f, i) { tone(f, t, 0.6 - i * 0.1, "triangle", 0.18); });
    },
    break: function (t) {
      noise(t, 0.4, 2500, 1, 0.8, "highpass");
      tone(900, t, 0.5, "sawtooth", 0.15, 120);
      tone(70, t, 0.6, "sine", 0.7, 35);
    },
    drum: function (t) {
      [0, 0.18, 0.36].forEach(function (d, i) {
        tone(i === 2 ? 70 : 95, t + d, 0.35, "sine", 0.8, 40);
        noise(t + d, 0.08, 900, 1, 0.25);
      });
    },
    seal: function (t) { tone(110, t, 0.3, "sine", 0.9, 50); noise(t, 0.12, 600, 1, 0.5, "lowpass"); },
    correct: function (t) { tone(659, t, 0.22, "triangle", 0.4); tone(880, t + 0.12, 0.35, "triangle", 0.4); tone(1319, t + 0.24, 0.5, "sine", 0.25); },
    wrong: function (t) { tone(220, t, 0.25, "square", 0.18, 180); tone(160, t + 0.18, 0.45, "square", 0.18, 110); },
    unroll: function (t) { noise(t, 0.45, 1400, 0.7, 0.18); },
    march: function (t) { tone(90, t, 0.25, "sine", 0.5, 45); tone(90, t + 0.35, 0.25, "sine", 0.4, 45); },
    fanfare: function (t) {
      [[523, 0], [659, 0.18], [784, 0.36], [1047, 0.6]].forEach(function (n) { tone(n[0], t + n[1], 0.5, "sawtooth", 0.12); tone(n[0] / 2, t + n[1], 0.5, "triangle", 0.2); });
      tone(1047, t + 0.9, 1.2, "triangle", 0.25); tone(784, t + 0.9, 1.2, "triangle", 0.18);
      [0, 0.3, 0.6, 0.9].forEach(function (d) { tone(80, t + d, 0.3, "sine", 0.7, 40); });
    },
    click: function (t) { tone(1200, t, 0.05, "triangle", 0.12); },
    /* ---- giriş animasyonu ve savaş efektleri ---- */
    wind: function (t) { // uzun rüzgâr uğultusu
      var s = ctx.createBufferSource(), f = ctx.createBiquadFilter(), g = ctx.createGain();
      s.buffer = noiseBuf; s.loop = true; f.type = "bandpass"; f.Q.value = 0.8;
      f.frequency.setValueAtTime(300, t); f.frequency.linearRampToValueAtTime(700, t + 2.5); f.frequency.linearRampToValueAtTime(350, t + 5.5);
      g.gain.setValueAtTime(0.0001, t); g.gain.linearRampToValueAtTime(0.28, t + 1.5); g.gain.linearRampToValueAtTime(0.0001, t + 6);
      s.connect(f); f.connect(g); g.connect(master); s.start(t); s.stop(t + 6.1);
    },
    boom: function (t) { // ağır darbe (başlık, top)
      tone(58, t, 1.1, "sine", 1, 28); tone(110, t, 0.35, "triangle", 0.4, 40);
      noise(t, 0.6, 180, 0.7, 0.9, "lowpass"); noise(t, 0.12, 2400, 1, 0.3, "highpass");
    },
    whoosh: function (t) {
      var s = ctx.createBufferSource(), f = ctx.createBiquadFilter(), g = ctx.createGain();
      s.buffer = noiseBuf; f.type = "bandpass"; f.Q.value = 2.5;
      f.frequency.setValueAtTime(350, t); f.frequency.exponentialRampToValueAtTime(3200, t + 0.35);
      env(g, t, 0.2, 0.55, 0.25); s.connect(f); f.connect(g); g.connect(master); s.start(t); s.stop(t + 0.6);
    },
    mehter: function (t) { // kös/davul ritmi: düm . tek düm tek ... + zil (yaklaşık 4,8 sn)
      var beat = 0.3;
      for (var bar = 0; bar < 4; bar++) {
        var b = t + bar * beat * 4;
        tone(62, b, 0.45, "sine", 0.95, 34); noise(b, 0.1, 500, 1, 0.35, "lowpass");
        tone(180, b + beat * 2, 0.12, "triangle", 0.25, 120); noise(b + beat * 2, 0.07, 1800, 1.5, 0.35);
        tone(62, b + beat * 3, 0.4, "sine", 0.8, 34);
        tone(180, b + beat * 3.5, 0.1, "triangle", 0.2, 120); noise(b + beat * 3.5, 0.06, 1800, 1.5, 0.3);
        noise(b, 0.9, 6000, 0.7, bar % 2 ? 0.07 : 0.12, "highpass"); // zil
      }
    },
    horn: function (t) { // boru / zurna sesi: iki nota, titreşimli
      [[293.7, 0, 0.55], [440, 0.5, 1.4]].forEach(function (n) {
        var o1 = ctx.createOscillator(), o2 = ctx.createOscillator(), lfo = ctx.createOscillator(), lg = ctx.createGain();
        var f = ctx.createBiquadFilter(), g = ctx.createGain(), st = t + n[1], d = n[2];
        o1.type = "sawtooth"; o2.type = "square"; o1.frequency.value = n[0]; o2.frequency.value = n[0] * 1.004;
        lfo.frequency.value = 5.5; lg.gain.value = n[0] * 0.012; lfo.connect(lg); lg.connect(o1.frequency); lg.connect(o2.frequency);
        f.type = "lowpass"; f.frequency.setValueAtTime(700, st); f.frequency.linearRampToValueAtTime(2200, st + 0.15); f.Q.value = 3;
        g.gain.setValueAtTime(0.0001, st); g.gain.linearRampToValueAtTime(0.11, st + 0.08); g.gain.setValueAtTime(0.11, st + d - 0.2); g.gain.linearRampToValueAtTime(0.0001, st + d);
        o1.connect(f); o2.connect(f); f.connect(g); g.connect(master);
        [o1, o2, lfo].forEach(function (o) { o.start(st); o.stop(st + d + 0.05); });
      });
    },
    arrows: function (t) { // ok yağmuru: hızlı vızıltılar
      for (var i = 0; i < 6; i++) {
        var st = t + i * 0.07 + Math.random() * 0.04;
        var s = ctx.createBufferSource(), f = ctx.createBiquadFilter(), g = ctx.createGain();
        s.buffer = noiseBuf; f.type = "bandpass"; f.Q.value = 6;
        f.frequency.setValueAtTime(2400 + Math.random() * 800, st); f.frequency.exponentialRampToValueAtTime(900, st + 0.3);
        env(g, st, 0.03, 0.22, 0.27); s.connect(f); f.connect(g); g.connect(master); s.start(st); s.stop(st + 0.4);
      }
    },
    cannon: function (t) {
      noise(t, 0.08, 3000, 0.8, 0.8, "highpass");
      tone(48, t, 1.3, "sine", 1, 24); noise(t, 1.2, 140, 0.6, 1, "lowpass");
    },
    stamp: function (t) { tone(80, t, 0.35, "sine", 1, 40); noise(t, 0.15, 400, 1, 0.7, "lowpass"); tone(1500, t + 0.02, 0.15, "triangle", 0.08); },
    firework: function (t) {
      noise(t, 0.6, 900, 0.5, 0.5, "lowpass"); tone(70, t, 0.4, "sine", 0.5, 40);
      for (var i = 0; i < 9; i++) noise(t + 0.15 + Math.random() * 0.5, 0.03, 5000, 1, 0.25, "highpass"); // çıtırtı
    },
    rocket: function (t) {
      var s = ctx.createBufferSource(), f = ctx.createBiquadFilter(), g = ctx.createGain();
      s.buffer = noiseBuf; f.type = "bandpass"; f.Q.value = 4;
      f.frequency.setValueAtTime(800, t); f.frequency.exponentialRampToValueAtTime(4000, t + 0.6);
      env(g, t, 0.05, 0.18, 0.55); s.connect(f); f.connect(g); g.connect(master); s.start(t); s.stop(t + 0.7);
    }
  };

  function play(name) {
    if (muted) return;
    try {
      if (!ensure()) return;
      var fn = SOUNDS[name];
      if (fn) fn(ctx.currentTime + 0.01);
    } catch (e) { /* ses hatası oyunu durdurmasın */ }
  }

  function setMuted(m) {
    muted = !!m;
    try { localStorage.setItem("kf_muted", muted ? "1" : "0"); } catch (e) { /* yok say */ }
    if (master) master.gain.value = muted ? 0 : (CONFIG.volume != null ? CONFIG.volume : 0.25);
    Music.refresh();
    document.dispatchEvent(new CustomEvent("soundchange"));
  }

  /* ---------- müzik: assets/sfx/muzik_*.mp3 (HTML Audio, file:// ile çalışır) ---------- */
  var Music = (function () {
    var TRACKS = { menu: { loop: true, vol: 0.55 }, sefer: { loop: true, vol: 0.7 }, zafer: { loop: false, vol: 0.9 } };
    var els = {}, want = null, fades = {};
    function base() { var v = window.CONFIG && CONFIG.musicVolume != null ? CONFIG.musicVolume : 0.5; return muted ? 0 : v; }
    function el(name) {
      if (!els[name]) {
        var a = new Audio("assets/sfx/muzik_" + name + ".mp3");
        a.loop = TRACKS[name].loop; a.preload = "auto"; a.volume = 0;
        a.addEventListener("ended", function () { if (want === name && name === "zafer") set("menu"); });
        els[name] = a;
      }
      return els[name];
    }
    function fade(name, to, ms, stopAfter) {
      var a = els[name]; if (!a) return;
      clearInterval(fades[name]);
      var from = a.volume, n = Math.max(1, Math.round(ms / 50)), i = 0;
      fades[name] = setInterval(function () {
        i++; a.volume = Math.max(0, Math.min(1, from + (to - from) * i / n));
        if (i >= n) { clearInterval(fades[name]); if (stopAfter) a.pause(); }
      }, 50);
    }
    function start(name) {
      var a = el(name);
      if (name === "zafer") { try { a.currentTime = 0; } catch (e) { /* yok say */ } }
      var p = a.play(); if (p && p.catch) p.catch(function () { /* ilk dokunuşu bekle */ });
      fade(name, base() * TRACKS[name].vol, 1200);
    }
    function set(name) {
      if (window.CONFIG && CONFIG.music === false) name = null;
      if (want === name && (!name || !els[name] || !els[name].paused)) return;
      var prev = want; want = name;
      Object.keys(els).forEach(function (k) { if (k !== name) fade(k, 0, 900, true); });
      if (name && !muted) start(name);
      return prev;
    }
    function refresh() {
      if (!want) return;
      if (muted) fade(want, 0, 300, true);
      else start(want);
    }
    // sekme / uygulama arka plana geçince müzik durur, dönünce devam eder
    document.addEventListener("visibilitychange", function () {
      if (document.hidden) { Object.keys(els).forEach(function (k) { els[k].pause(); }); if (ctx) ctx.suspend(); }
      else { if (ctx) ctx.resume(); if (want && !muted) start(want); }
    });
    // tarayıcılar ilk kullanıcı etkileşiminden önce sesi engeller
    function kick() { if (want && !muted && (!els[want] || els[want].paused)) start(want); }
    ["pointerdown", "keydown", "touchstart"].forEach(function (ev) { document.addEventListener(ev, kick, true); });
    return { set: set, refresh: refresh };
  })();

  window.SFX = {
    play: play, unlock: ensure, music: Music.set,
    toggle: function () { setMuted(!muted); if (!muted) play("click"); return muted; },
    isMuted: function () { return muted; }
  };
})();
