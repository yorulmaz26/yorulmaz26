package com.magiclumos.phantrail.core;

import java.util.Random;

/**
 * Uyarlanabilir müzik (Android'den bağımsız): her şarkı aynı uzunlukta 4 katmandan oluşur
 * (temel, arpej, davul, solo). Gölge sayısı arttıkça katmanlar eklenir ve tempo hızlanır;
 * şarkı değişince iki şarkı arasında yumuşak geçiş yapılır. {@link #render} bellek ayırmaz.
 */
public final class MusicEngine {
    public static final int RATE = 22050;
    /** Şarkılar: MENU sakin; NEON, CRYSTAL, CITY, STORM, ABYSS haritalara göre; HUNT gölge avı. */
    public static final int MENU = 0, NEON = 1, CRYSTAL = 2, CITY = 3, STORM = 4, ABYSS = 5, HUNT = 6;
    public static final int SONG_COUNT = 7;
    public static final int LAYERS = 4;
    public static final int MAX_INTENSITY = 5;

    /** Temel harita (0..19) → şarkı; ardışık haritalar hep farklı şarkı çalar. */
    private static final int[] BY_MAP = {NEON, CRYSTAL, CITY, STORM, CRYSTAL, ABYSS, CITY, NEON, STORM, CITY,
            NEON, ABYSS, CRYSTAL, STORM, NEON, CRYSTAL, STORM, NEON, ABYSS, STORM};

    public static int songFor(MapTheme m) {
        return BY_MAP[m.baseIndex()];
    }

    /** Yoğunluk (0..5) → katman kazancı. */
    private static final float[][] GAIN = {
            {1.0f, 1.0f, 1.0f, 1.0f, 1.0f, 1.0f},   // temel: hep
            {0.35f, 0.7f, 0.9f, 1.0f, 1.0f, 1.0f},  // arpej
            {0f, 0.25f, 0.65f, 0.85f, 1.0f, 1.1f},  // davul
            {0f, 0f, 0f, 0.55f, 0.8f, 1.0f}};       // solo

    public static float gain(int layer, int intensity) {
        return GAIN[layer][Math.max(0, Math.min(MAX_INTENSITY, intensity))];
    }

    /** Tempo çarpanı: her yoğunluk adımında %3 hızlanır. */
    public static float tempo(int intensity) {
        return 1f + 0.03f * Math.max(0, Math.min(MAX_INTENSITY, intensity));
    }

    // ---------------- Çalma ----------------
    private short[][] cur, prev;
    private double curPos, prevPos;
    private float fade = 1f;                 // 0: önceki şarkı, 1: şimdiki
    private final float[] g = new float[LAYERS];
    private float speed = 1f;
    private volatile int intensity;

    public void setIntensity(int i) { intensity = i; }

    /** Yeni şarkıya geçer (katmanlar {@link #stems} ile önceden hazırlanmış olmalı). render ile aynı iş parçacığından çağrılır. */
    public void setSong(short[][] stems) {
        if (stems == cur) return;
        prev = cur;
        prevPos = curPos;
        cur = stems;
        curPos = 0;
        fade = prev == null ? 1f : 0f;
    }

    public void render(short[] out, int n) {
        int in = intensity;
        float wantSpeed = tempo(in);
        float fadeStep = 1f / (0.9f * RATE);
        for (int i = 0; i < n; i++) {
            if ((i & 63) == 0) {
                speed += (wantSpeed - speed) * 0.004f;
                for (int l = 0; l < LAYERS; l++) g[l] += (gain(l, in) - g[l]) * 0.006f;
            }
            float v = 0f;
            if (cur != null) {
                v = deck(cur, curPos) * fade;
                curPos = advance(curPos, cur[0].length);
            }
            if (fade < 1f) {
                if (prev != null) {
                    v += deck(prev, prevPos) * (1f - fade);
                    prevPos = advance(prevPos, prev[0].length);
                }
                fade += fadeStep;
                if (fade >= 1f) { fade = 1f; prev = null; }
            }
            // Yumuşak sınırlama (tüm katmanlar açıkken bozulma olmasın)
            float a = Math.abs(v);
            if (a > 0.7f) v = Math.signum(v) * (0.7f + 0.3f * (1f - 1f / (1f + (a - 0.7f) / 0.3f)));
            out[i] = (short) (v * 32000f);
        }
    }

    private double advance(double pos, int len) {
        pos += speed;
        return pos >= len ? pos - len : pos;
    }

    private float deck(short[][] s, double pos) {
        int i = (int) pos, len = s[0].length;
        int j = i + 1 < len ? i + 1 : 0;
        float f = (float) (pos - i), v = 0f;
        for (int l = 0; l < LAYERS; l++) {
            if (g[l] > 0.001f) v += (s[l][i] + (s[l][j] - s[l][i]) * f) * g[l];
        }
        return v / 32767f;
    }

    // ---------------- Besteleme ----------------
    private static final int SINE = 0, TRI = 1, PULSE = 2, SAW = 3, BELL = 4;
    private static final float[] SIN = new float[4096];
    static { for (int i = 0; i < SIN.length; i++) SIN[i] = (float) Math.sin(i * 2 * Math.PI / SIN.length); }

    private static float sin(double p) { return SIN[(int) ((p - Math.floor(p)) * 4096) & 4095]; }

    private static float wave(int w, double p) {
        double q = p - Math.floor(p);
        switch (w) {
            case SINE: return sin(p);
            case TRI: return (float) (q < 0.5 ? 4 * q - 1 : 3 - 4 * q);
            case PULSE: return q < 0.25 ? 0.75f : -0.25f;
            case SAW: return (float) (2 * q - 1);
            default: return sin(p + 0.35 * sin(p * 3.5)); // BELL: çan benzeri FM
        }
    }

    /** Nota ekler; döngü sonunu aşan kısım başa sarar (dikişsiz döngü). decay: sn, lp: 1 = filtre yok. */
    private static void note(float[] b, float start, float len, float midi, int w, float amp, float attack, float decay, float lp) {
        int n = (int) (len * RATE), i0 = (int) (start * RATE);
        double f = 440.0 * Math.pow(2.0, (midi - 69) / 12.0) / RATE, p = 0;
        float y = 0f, e = 1f, k = (float) Math.exp(-1.0 / (decay * RATE));
        int at = Math.max(1, (int) (attack * RATE)), rel = Math.min(n / 3 + 1, 400);
        for (int i = 0; i < n; i++) {
            p += f;
            float a = i < at ? i / (float) at : (e *= k);
            if (i > n - rel) a *= (n - i) / (float) rel;
            y += (wave(w, p) - y) * lp;
            b[(i0 + i) % b.length] += y * a * amp;
        }
    }

    private static void kick(float[] b, float start, float amp) {
        int n = (int) (0.22f * RATE), i0 = (int) (start * RATE);
        double p = 0;
        for (int i = 0; i < n; i++) {
            float k = i / (float) n;
            p += (45.0 + 130.0 * Math.exp(-k * 9)) / RATE;
            b[(i0 + i) % b.length] += sin(p) * (1f - k) * (1f - k) * amp;
        }
    }

    /** tone 0 = zil (yalnız tiz), 1 = trampet. */
    private static void noise(float[] b, float start, float len, float amp, float tone, Random r) {
        int n = (int) (len * RATE), i0 = (int) (start * RATE);
        float lp = 0f;
        for (int i = 0; i < n; i++) {
            float k = i / (float) n, x = r.nextFloat() * 2f - 1f;
            lp += (x - lp) * 0.4f;
            float v = (x - lp) * (1f - 0.5f * tone) + tone * (lp * 0.7f + sin(i * 190.0 / RATE) * 0.5f);
            b[(i0 + i) % b.length] += v * (1f - k) * (1f - k) * amp;
        }
    }

    private static final int[] BPM = {92, 118, 100, 108, 140, 84, 164};
    private static final int[] BARS = {8, 8, 8, 8, 8, 8, 4};
    /** Ölçü başına akor (kök + dizinin üç sesi, MIDI). */
    private static final int[][][] CHORDS = {
            {{57, 60, 64}, {53, 57, 60}, {48, 52, 55}, {55, 59, 62}},   // MENU: Am F C G
            {{52, 55, 59}, {48, 52, 55}, {50, 54, 57}, {47, 50, 54}},   // NEON: Em C D Bm
            {{50, 57, 64}, {46, 53, 62}, {53, 60, 67}, {48, 55, 64}},   // CRYSTAL: açık beşliler
            {{48, 51, 58}, {53, 56, 63}, {56, 60, 67}, {55, 59, 65}},   // CITY: Cm7 Fm7 Ab7 G7
            {{52, 55, 59}, {53, 57, 60}, {52, 55, 59}, {50, 53, 57}},   // STORM: Em F Em Dm (frigyen)
            {{47, 54, 59}, {47, 53, 59}, {45, 52, 57}, {46, 53, 58}},   // ABYSS: kromatik uğultu
            {{60, 64, 67}, {65, 69, 72}, {67, 71, 74}, {60, 64, 67}}};  // HUNT: C F G C

    /** Şarkının 4 katmanını üretir (eşit uzunlukta, 16 bit mono). Arka planda çağrılmalı. */
    public static short[][] stems(int song) {
        float beat = 60f / BPM[song], bar = beat * 4, six = beat / 4;
        int bars = BARS[song], n = (int) (bars * bar * RATE);
        float[][] b = new float[LAYERS][n];
        Random r = new Random(100 + song);
        for (int m = 0; m < bars; m++) {
            int[] ch = CHORDS[song][(bars == 8 ? m / 2 : m) % 4];
            float t = m * bar;
            int root = ch[0];
            switch (song) {
                case MENU:
                    for (int c : ch) note(b[0], t, bar, c + 12, TRI, 0.16f, 0.3f, 3f, 0.25f);
                    for (int q = 0; q < 8; q++) note(b[0], t + q * beat / 2, beat / 2, root - 12, PULSE, 0.4f, 0.005f, 0.2f, 0.08f);
                    for (int q = 0; q < 16; q++) note(b[1], t + q * six, six * 1.6f, ch[q % 3] + 24 + (q / 3 % 2) * 12, SINE, 0.3f, 0.004f, 0.12f, 1f);
                    for (int q = 0; q < 4; q++) { if (q % 2 == 0) kick(b[2], t + q * beat, 0.7f); noise(b[2], t + q * beat + beat / 2, 0.04f, 0.3f, 0f, r); }
                    note(b[3], t, beat * 2, ch[2] + 12, SINE, 0.3f, 0.05f, 0.8f, 1f);
                    break;
                case NEON: { // dört vuruşlu dans: oktav bas, testere solo
                    for (int q = 0; q < 8; q++) note(b[0], t + q * beat / 2, beat / 2, root - 12 - (q % 2 == 0 ? 12 : 0), SAW, 0.6f, 0.003f, 0.16f, 0.18f);
                    for (int c : ch) note(b[0], t, bar, c + 12, SAW, 0.07f, 0.2f, 3f, 0.12f);
                    int[] arp = {0, 1, 2, 1, 0, 2, 1, 2};
                    for (int q = 0; q < 16; q++) note(b[1], t + q * six, six, ch[arp[q % 8]] + 24, PULSE, 0.4f, 0.002f, 0.07f, 0.6f);
                    for (int q = 0; q < 4; q++) { kick(b[2], t + q * beat, 1f); noise(b[2], t + q * beat + beat / 2, 0.06f, 0.4f, 0f, r); }
                    noise(b[2], t + beat, 0.16f, 0.6f, 1f, r); noise(b[2], t + 3 * beat, 0.16f, 0.6f, 1f, r);
                    int[] lead = {2, -1, 2, 1, -1, 0, 1, -1};
                    for (int q = 0; q < 8; q++) if (lead[q] >= 0) note(b[3], t + q * beat / 2, beat * 0.7f, ch[lead[q]] + 24, SAW, 0.3f, 0.01f, 0.25f, 0.35f);
                    break;
                }
                case CRYSTAL: // çanlar, üçlemeler, yarım tempo davul
                    for (int c : ch) note(b[0], t, bar, c + 12, SINE, 0.22f, 0.4f, 4f, 1f);
                    note(b[0], t, bar, root - 12, TRI, 0.45f, 0.05f, 1.6f, 0.3f);
                    for (int q = 0; q < 12; q++) note(b[1], t + q * beat / 3, beat, ch[(q * 2) % 3] + 24 + (q % 4 == 3 ? 12 : 0), BELL, 0.28f, 0.002f, 0.3f, 1f);
                    kick(b[2], t, 0.9f); kick(b[2], t + beat * 2.66f, 0.6f); noise(b[2], t + 2 * beat, 0.25f, 0.45f, 1f, r);
                    for (int q = 0; q < 12; q++) noise(b[2], t + q * beat / 3, 0.025f, q % 3 == 0 ? 0.3f : 0.15f, 0f, r);
                    for (int e = 0; e < 3; e++) { // yankılı solo
                        note(b[3], t + beat * (0.5f + e * 0.66f), beat, ch[2 - m % 2] + 36, BELL, 0.4f / (1 + e), 0.004f, 0.35f, 1f);
                        note(b[3], t + beat * (2.5f + e * 0.5f), beat, ch[m % 3] + 36, BELL, 0.35f / (1 + e), 0.004f, 0.35f, 1f);
                    }
                    break;
                case CITY: { // funk: senkoplu bas, kısa akor vuruşları
                    int[] bs = {0, -1, -1, 12, -1, 0, -1, 10, -1, -1, 0, -1, 7, -1, 10, 12};
                    for (int q = 0; q < 16; q++) if (bs[q] >= 0) note(b[0], t + q * six + (q % 2) * six * 0.2f, six * 1.3f, root - 12 + bs[q], TRI, 0.8f, 0.003f, 0.14f, 0.5f);
                    int[] st = {2, 6, 9, 14};
                    for (int q : st) for (int c : ch) note(b[1], t + q * six, six * 1.2f, c + 12, PULSE, 0.3f, 0.002f, 0.08f, 0.4f);
                    kick(b[2], t, 1f); kick(b[2], t + 6 * six, 0.7f); kick(b[2], t + 10 * six, 0.9f);
                    noise(b[2], t + beat, 0.18f, 0.8f, 1f, r); noise(b[2], t + 3 * beat, 0.18f, 0.8f, 1f, r);
                    for (int q = 0; q < 16; q++) noise(b[2], t + q * six + (q % 2) * six * 0.2f, 0.03f, q % 4 == 2 ? 0.4f : 0.2f, 0f, r);
                    int[] ld = {12, 15, 17, 18, 19, 22, 19, 15};
                    for (int q = 0; q < 8; q++) if ((q + m) % 3 != 2) note(b[3], t + q * beat / 2 + six * 0.2f, beat * 0.4f, 60 + ld[(q + m * 3) % 8], PULSE, 0.4f, 0.006f, 0.16f, 0.5f);
                    break;
                }
                case STORM: { // dörtnala testere bas, çift kick, siren solo
                    for (int q = 0; q < 16; q++) if (q % 4 != 1) note(b[0], t + q * six, six, root - 12, SAW, 0.75f, 0.002f, 0.09f, 0.3f);
                    note(b[0], t, bar, root, SAW, 0.12f, 0.1f, 3f, 0.1f);
                    for (int q = 0; q < 8; q++) note(b[1], t + q * beat / 2, beat / 2, root + 24 + (q % 2) * (m % 2 == 0 ? 1 : 7), SAW, 0.4f, 0.004f, 0.12f, 0.45f);
                    for (int q = 0; q < 16; q++) { if (q % 4 != 1) kick(b[2], t + q * six, q % 4 == 0 ? 1f : 0.55f); if (q % 2 == 0) noise(b[2], t + q * six, 0.05f, 0.3f, 0f, r); }
                    noise(b[2], t + beat, 0.2f, 0.9f, 1f, r); noise(b[2], t + 3 * beat, 0.2f, 0.9f, 1f, r);
                    for (int q = 0; q < 4; q++) note(b[3], t + q * beat, beat * 0.95f, root + 36 + (q % 2 == 0 ? 0 : 1) + (q == 3 ? 6 : 0), PULSE, 0.45f, 0.02f, 0.5f, 0.6f);
                    break;
                }
                case ABYSS: // uğultu, kalp atışı, sonar
                    for (int c : ch) note(b[0], t, bar * 1.05f, c - 12, SAW, 0.2f, 0.5f, 5f, 0.05f);
                    note(b[0], t, bar, root - 12, SINE, 0.6f, 0.3f, 4f, 1f);
                    for (int e = 0; e < 4; e++) note(b[1], t + beat * (1f + e * 0.75f), beat, 83 + (m % 2) * 1, SINE, 0.5f / (1 + e), 0.004f, 0.22f, 1f);
                    for (int q = 0; q < 2; q++) { kick(b[2], t + q * 2 * beat, 1f); kick(b[2], t + q * 2 * beat + six * 1.4f, 0.65f); }
                    for (int q = 0; q < 8; q++) if (q % 4 == 3) noise(b[2], t + q * beat / 2, 0.35f, 0.35f, 1f, r);
                    for (int q = 0; q < 8; q++) note(b[3], t + q * beat / 2, beat / 2, ch[1] + 12 + new int[]{0, 1, 0, 6, 0, 1, 5, 6}[q], TRI, 0.5f, 0.02f, 0.2f, 0.5f);
                    break;
                default: { // HUNT: neşeli, hızlı atari
                    for (int q = 0; q < 8; q++) note(b[0], t + q * beat / 2, beat / 2, root - 24 + (q % 2) * 12, PULSE, 0.8f, 0.002f, 0.12f, 0.4f);
                    int[] w = {0, 1, 2, 1};
                    for (int q = 0; q < 16; q++) note(b[1], t + q * six, six, ch[w[q % 4]] + 12 + (q % 8 >= 4 ? 12 : 0), PULSE, 0.5f, 0.002f, 0.06f, 0.9f);
                    for (int q = 0; q < 4; q++) { kick(b[2], t + q * beat, 1f); noise(b[2], t + q * beat + beat / 2, 0.1f, 0.6f, 1f, r); }
                    for (int q = 0; q < 8; q++) note(b[3], t + q * beat / 2, beat * 0.4f, ch[(q * 2 + m) % 3] + 24, TRI, 0.6f, 0.004f, 0.12f, 1f);
                    break;
                }
            }
        }
        float[] level = {0.36f, 0.24f, 0.36f, 0.22f};
        short[][] out = new short[LAYERS][n];
        for (int l = 0; l < LAYERS; l++) {
            float peak = 0.0001f;
            for (float v : b[l]) peak = Math.max(peak, Math.abs(v));
            float k = level[l] / peak * 32767f;
            for (int i = 0; i < n; i++) out[l][i] = (short) (b[l][i] * k);
        }
        return out;
    }
}
