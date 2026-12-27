package com.magiclumos.phantrail.core;

import static org.junit.Assert.*;
import org.junit.Test;

public class SynthTest {
    @Test public void allSfxAreAudibleAndBounded() {
        for (int id = 0; id < Synth.SFX_COUNT; id++) {
            short[] pcm = Synth.sfx(id);
            assertTrue(pcm.length > 1000);
            int peak = 0;
            for (short s : pcm) peak = Math.max(peak, Math.abs(s));
            assertTrue("sfx " + id + " peak " + peak, peak > 3000);
        }
    }

    /** Efektler birbirine benzemesin: süre, parlaklık (sıfır geçişi) ve zarf biçimine göre her çift ayrışmalı. */
    @Test public void sfxAreDistinctFromEachOther() {
        double[][] f = new double[Synth.SFX_COUNT][];
        for (int id = 0; id < f.length; id++) {
            short[] p = Synth.sfx(id);
            int zc = 0;
            double e = 0, c = 0;
            for (int i = 1; i < p.length; i++) {
                if ((p[i] >= 0) != (p[i - 1] >= 0)) zc++;
                double q = p[i] * (double) p[i];
                e += q;
                c += q * i;
            }
            f[id] = new double[]{Math.log(p.length) * 1.5, Math.log(1.0 + zc / (p.length / 22050.0)), 3 * c / (e * p.length)};
        }
        for (int a = 0; a < f.length; a++) for (int b = a + 1; b < f.length; b++) {
            double d = Math.hypot(Math.hypot(f[a][0] - f[b][0], f[a][1] - f[b][1]), f[a][2] - f[b][2]);
            assertTrue("sfx " + a + " ~ " + b + " uzaklık " + d, d > 0.25);
        }
    }

    @Test public void wavHeaderIsValid() {
        byte[] b = Synth.wav(new short[]{0, 1000, -1000}, 22050);
        assertEquals('R', b[0]);
        assertEquals('W', b[8]);
        assertEquals(44 + 6, b.length);
        int rate = (b[24] & 0xff) | (b[25] & 0xff) << 8 | (b[26] & 0xff) << 16;
        assertEquals(22050, rate);
        assertEquals((byte) (1000 & 0xff), b[46]);
    }
}
