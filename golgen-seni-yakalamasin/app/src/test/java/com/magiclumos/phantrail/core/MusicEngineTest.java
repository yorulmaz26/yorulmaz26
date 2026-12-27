package com.magiclumos.phantrail.core;

import static org.junit.Assert.*;
import org.junit.Test;

public class MusicEngineTest {
    private static double rms(short[] b) {
        double e = 0;
        for (short s : b) e += s * (double) s;
        return Math.sqrt(e / b.length);
    }

    private static short[] play(MusicEngine m, float seconds) {
        short[] out = new short[(int) (seconds * MusicEngine.RATE)];
        m.render(out, out.length);
        return out;
    }

    @Test public void everySongHasEqualAudibleLayersThatLoopWithoutClick() {
        for (int s = 0; s < MusicEngine.SONG_COUNT; s++) {
            short[][] st = MusicEngine.stems(s);
            assertEquals(MusicEngine.LAYERS, st.length);
            for (short[] l : st) {
                assertEquals(st[0].length, l.length);
                assertTrue("şarkı " + s, rms(l) > 200);
                assertTrue("dikiş " + s, Math.abs(l[0] - l[l.length - 1]) < 6000);
            }
        }
    }

    @Test public void moreShadowsMakeMusicLouderAndFaster() {
        for (int s = MusicEngine.NEON; s <= MusicEngine.ABYSS; s++) {
            short[][] st = MusicEngine.stems(s);
            double last = 0;
            for (int in = 0; in <= MusicEngine.MAX_INTENSITY; in++) {
                MusicEngine m = new MusicEngine();
                m.setIntensity(in);
                m.setSong(st);
                play(m, 6f);
                double r = rms(play(m, 8f));
                assertTrue("şarkı " + s + " yoğunluk " + in + ": " + last + " → " + r, r > last * 0.97);
                last = Math.max(last, r);
                if (in > 0) assertTrue(MusicEngine.tempo(in) > MusicEngine.tempo(in - 1));
            }
        }
    }

    @Test public void consecutiveMapsUseDifferentSongs() {
        for (int i = 1; i < Maps.ALL.length; i++) {
            assertNotEquals("harita " + i, MusicEngine.songFor(Maps.ALL[i - 1]), MusicEngine.songFor(Maps.ALL[i]));
        }
    }

    @Test public void songChangeIsCrossfadedWithoutJump() {
        MusicEngine m = new MusicEngine();
        m.setIntensity(5);
        m.setSong(MusicEngine.stems(MusicEngine.MENU));
        play(m, 3f);
        m.setSong(MusicEngine.stems(MusicEngine.HUNT));
        assertTrue(rms(play(m, 0.4f)) > 500);
        assertTrue(rms(play(m, 3f)) > 500);
    }
}
