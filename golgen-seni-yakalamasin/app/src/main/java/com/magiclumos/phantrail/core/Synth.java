package com.magiclumos.phantrail.core;

import java.util.Random;

/**
 * Programatik ses üretimi: tüm ses efektleri kodla sentezlenir
 * (lisans gerektiren harici ses dosyası yoktur; müzik: {@link MusicEngine}). 16 bit mono PCM + WAV başlığı.
 */
public final class Synth {
    private Synth() {}

    public static final int SFX_RATE = 22050;
    public static final int MUSIC_RATE = 22050;

    public static final int TAP = 0, DIAMOND = 1, HIT = 2, SHADOW = 3, DODGE = 4, GAME_OVER = 5, SUCCESS = 6, PURCHASE = 7;
    /** Oyun içi olayların kendine özgü sesleri (tınıları birbirinden bilerek uzak seçildi). */
    public static final int STAR = 8, SHIELD_UP = 9, SLOW_ON = 10, MAGNET_ON = 11, SHIELD_BREAK = 12, THEME = 13,
            EXTRA_HIT = 14, FEAST_START = 15, SHADOW_EATEN = 16, FEAST_END = 17, COMBO = 18, STAGE_TWO = 19;
    public static final int SFX_COUNT = 20;

    private static float freq(int midi) {
        return (float) (440.0 * Math.pow(2.0, (midi - 69) / 12.0));
    }

    private static float tri(double phase) {
        double p = phase - Math.floor(phase);
        return (float) (p < 0.5 ? 4 * p - 1 : 3 - 4 * p);
    }

    private static float sq(double phase, double duty) {
        double p = phase - Math.floor(phase);
        return p < duty ? 1f : -1f;
    }

    /** Basit ADSR zarfı. */
    private static float env(float t, float a, float d, float s, float len, float r) {
        if (t < a) return t / a;
        if (t < a + d) return 1f - (1f - s) * ((t - a) / d);
        if (t < len) return s;
        float k = 1f - (t - len) / r;
        return k > 0f ? s * k : 0f;
    }

    public static short[] sfx(int id) {
        int rate = SFX_RATE;
        Random rnd = new Random(id * 31L + 7);
        float dur;
        switch (id) {
            case TAP: dur = 0.07f; break;
            case DIAMOND: dur = 0.32f; break;
            case HIT: dur = 0.35f; break;
            case SHADOW: dur = 0.7f; break;
            case DODGE: dur = 0.3f; break;
            case GAME_OVER: dur = 1.1f; break;
            case SUCCESS: dur = 0.75f; break;
            case STAR: dur = 0.14f; break;
            case SHIELD_UP: dur = 0.6f; break;
            case SLOW_ON: dur = 0.8f; break;
            case MAGNET_ON: dur = 0.5f; break;
            case SHIELD_BREAK: dur = 0.55f; break;
            case THEME: dur = 1.4f; break;
            case EXTRA_HIT: dur = 0.9f; break;
            case FEAST_START: dur = 0.9f; break;
            case SHADOW_EATEN: dur = 0.26f; break;
            case FEAST_END: dur = 0.7f; break;
            case COMBO: dur = 0.18f; break;
            case STAGE_TWO: dur = 1.0f; break;
            default: dur = 0.4f; break;
        }
        int n = (int) (dur * rate);
        short[] out = new short[n];
        double ph = 0, ph2 = 0;
        float lp = 0f;
        for (int i = 0; i < n; i++) {
            float t = i / (float) rate;
            float k = t / dur;
            float v;
            switch (id) {
                case TAP: {
                    ph += 1400.0 / rate;
                    v = tri(ph) * (1f - k) * 0.6f;
                    break;
                }
                case DIAMOND: {
                    float f = t < 0.08f ? freq(88) : freq(95);
                    ph += f / rate;
                    ph2 += f * 2.0 / rate;
                    v = ((float) Math.sin(ph * 2 * Math.PI) * 0.7f + (float) Math.sin(ph2 * 2 * Math.PI) * 0.2f)
                            * env(t, 0.005f, 0.05f, 0.6f, 0.12f, 0.2f);
                    break;
                }
                case HIT: {
                    float noise = rnd.nextFloat() * 2f - 1f;
                    lp += (noise - lp) * 0.25f;
                    ph += (180.0 - 120.0 * k) / rate;
                    v = (lp * 0.8f + sq(ph, 0.5) * 0.35f) * (1f - k) * (1f - k);
                    break;
                }
                case SHADOW: {
                    ph += (220.0 - 150.0 * k) / rate;
                    ph2 += (223.0 - 150.0 * k) / rate;
                    v = (tri(ph) + tri(ph2)) * 0.32f * env(t, 0.15f, 0.2f, 0.7f, 0.45f, 0.25f);
                    break;
                }
                case DODGE: {
                    float noise = rnd.nextFloat() * 2f - 1f;
                    float c = 0.05f + 0.5f * (float) Math.sin(Math.PI * k);
                    lp += (noise - lp) * c;
                    v = lp * 0.55f * (float) Math.sin(Math.PI * k);
                    break;
                }
                case GAME_OVER: {
                    int step = Math.min(3, (int) (t / 0.22f));
                    int[] notes = {67, 63, 60, 55};
                    ph += freq(notes[step]) / rate;
                    float local = t - step * 0.22f;
                    float e = step < 3 ? env(local, 0.01f, 0.1f, 0.5f, 0.18f, 0.04f) : env(local, 0.01f, 0.2f, 0.5f, 0.5f, 0.38f);
                    v = (sq(ph, 0.3) * 0.25f + tri(ph) * 0.4f) * e;
                    break;
                }
                case SUCCESS: {
                    int step = Math.min(3, (int) (t / 0.12f));
                    int[] notes = {72, 76, 79, 84};
                    ph += freq(notes[step]) / rate;
                    float local = t - step * 0.12f;
                    float e = step < 3 ? env(local, 0.005f, 0.05f, 0.6f, 0.1f, 0.02f) : env(local, 0.005f, 0.1f, 0.6f, 0.25f, 0.3f);
                    v = (tri(ph) * 0.5f + sq(ph, 0.25) * 0.15f) * e;
                    break;
                }
                case STAR: { // kısa, tahta gibi "tık"
                    ph += freq(100) / rate;
                    ph2 += freq(100) * 2.76 / rate;
                    v = ((float) Math.sin(ph * 2 * Math.PI) * 0.6f + (float) Math.sin(ph2 * 2 * Math.PI) * 0.35f) * (float) Math.exp(-k * 7f);
                    break;
                }
                case SHIELD_UP: { // yükselen sıcak akor
                    ph += freq(60) * (1f + 0.5f * k) / rate;
                    ph2 += freq(67) * (1f + 0.5f * k) / rate;
                    v = (tri(ph) + tri(ph2)) * 0.4f * (float) Math.sin(Math.PI * Math.min(1f, k * 1.02f));
                    break;
                }
                case SLOW_ON: { // zamanın bükülmesi: titreyerek alçalan sinüs
                    ph += (520.0 * Math.pow(0.22, k)) * (1.0 + 0.06 * Math.sin(t * 38f)) / rate;
                    v = (float) Math.sin(ph * 2 * Math.PI) * 0.7f * (1f - k * k);
                    break;
                }
                case MAGNET_ON: { // elektrikli vızıltı
                    ph += (95.0 + 140.0 * k) / rate;
                    ph2 += 24.0 / rate;
                    v = sq(ph, 0.12) * (0.35f + 0.25f * sq(ph2, 0.5)) * (1f - k);
                    break;
                }
                case SHIELD_BREAK: { // cam kırılması: tiz gürültü + uyumsuz kısmi tonlar
                    float noise = rnd.nextFloat() * 2f - 1f;
                    lp += (noise - lp) * 0.35f;
                    ph += 3170.0 / rate;
                    ph2 += 4630.0 / rate;
                    v = ((noise - lp) * 0.55f + (float) Math.sin(ph * 2 * Math.PI) * 0.22f + (float) Math.sin(ph2 * 2 * Math.PI) * 0.18f)
                            * (float) Math.exp(-k * 5f);
                    break;
                }
                case THEME: { // geçit: süpüren rüzgâr + açılan beşli
                    float noise = rnd.nextFloat() * 2f - 1f;
                    lp += (noise - lp) * (0.02f + 0.3f * k * k);
                    ph += freq(48) * (k < 0.55f ? 1f : 2f) / rate;
                    ph2 += freq(55) * (k < 0.55f ? 1f : 2f) / rate;
                    float chord = (tri(ph) + tri(ph2)) * 0.3f * (k < 0.55f ? k / 0.55f : (1f - k) / 0.45f);
                    v = lp * 0.9f * (float) Math.sin(Math.PI * k) + chord;
                    break;
                }
                case EXTRA_HIT: { // ödül: hızlı majör tırmanış
                    int[] notes = {67, 72, 76, 79, 84, 88};
                    int step = Math.min(5, (int) (t / 0.075f));
                    ph += freq(notes[step]) / rate;
                    float local = t - step * 0.075f;
                    v = sq(ph, 0.5) * 0.3f * (step < 5 ? 1f - local * 5f : (float) Math.exp(-local * 6f));
                    break;
                }
                case FEAST_START: { // siren: iki kez yükselen testere
                    float u = (k * 2f) % 1f;
                    ph += (260.0 + 620.0 * u) / rate;
                    double sp = ph - Math.floor(ph);
                    v = (float) (2 * sp - 1) * 0.42f * Math.min(1f, (1f - k) * 6f);
                    break;
                }
                case SHADOW_EATEN: { // "hap": ağız gibi açılıp kapanan kare dalga
                    float u = k < 0.5f ? k * 2f : (k - 0.5f) * 2f;
                    ph += (k < 0.5f ? 180.0 + 760.0 * u : 940.0 - 560.0 * u) / rate;
                    v = sq(ph, 0.35) * 0.45f * (float) Math.sin(Math.PI * u);
                    break;
                }
                case FEAST_END: { // büyünün sönmesi: basamak basamak alçalan FM
                    int step = (int) (t / 0.14f);
                    ph += freq(64 - step * 5) / rate;
                    ph2 += freq(64 - step * 5) * 1.41 / rate;
                    v = (float) Math.sin(ph * 2 * Math.PI + 2.5 * Math.sin(ph2 * 2 * Math.PI)) * 0.5f * (1f - k);
                    break;
                }
                case COMBO: { // iki hızlı parlak nota
                    ph += freq(k < 0.4f ? 91 : 98) / rate;
                    v = tri(ph) * 0.5f * (1f - k);
                    break;
                }
                case STAGE_TWO: { // gong
                    ph += 98.0 / rate;
                    ph2 += 98.0 * 2.41 / rate;
                    v = ((float) Math.sin(ph * 2 * Math.PI) * 0.6f + (float) Math.sin(ph2 * 2 * Math.PI + Math.sin(ph * 4)) * 0.35f) * (float) Math.exp(-k * 3.2f);
                    break;
                }
                default: { // PURCHASE
                    ph += (freq(79) + 400f * k) / rate;
                    v = (float) Math.sin(ph * 2 * Math.PI) * 0.6f * env(t, 0.005f, 0.08f, 0.5f, 0.2f, 0.2f);
                    break;
                }
            }
            out[i] = toShort(v * 0.9f);
        }
        return out;
    }

    private static short toShort(float v) {
        if (v > 1f) v = 1f;
        if (v < -1f) v = -1f;
        return (short) (v * 32767f);
    }

    /** PCM verisini WAV (RIFF) baytlarına çevirir. */
    public static byte[] wav(short[] pcm, int rate) {
        int dataLen = pcm.length * 2;
        byte[] b = new byte[44 + dataLen];
        writeStr(b, 0, "RIFF");
        writeInt(b, 4, 36 + dataLen);
        writeStr(b, 8, "WAVE");
        writeStr(b, 12, "fmt ");
        writeInt(b, 16, 16);
        writeShort(b, 20, 1);          // PCM
        writeShort(b, 22, 1);          // mono
        writeInt(b, 24, rate);
        writeInt(b, 28, rate * 2);     // byte rate
        writeShort(b, 32, 2);          // block align
        writeShort(b, 34, 16);         // bit derinliği
        writeStr(b, 36, "data");
        writeInt(b, 40, dataLen);
        for (int i = 0; i < pcm.length; i++) {
            b[44 + i * 2] = (byte) (pcm[i] & 0xff);
            b[45 + i * 2] = (byte) ((pcm[i] >> 8) & 0xff);
        }
        return b;
    }

    private static void writeStr(byte[] b, int o, String s) {
        for (int i = 0; i < 4; i++) b[o + i] = (byte) s.charAt(i);
    }

    private static void writeInt(byte[] b, int o, int v) {
        b[o] = (byte) v; b[o + 1] = (byte) (v >> 8); b[o + 2] = (byte) (v >> 16); b[o + 3] = (byte) (v >> 24);
    }

    private static void writeShort(byte[] b, int o, int v) {
        b[o] = (byte) v; b[o + 1] = (byte) (v >> 8);
    }
}
