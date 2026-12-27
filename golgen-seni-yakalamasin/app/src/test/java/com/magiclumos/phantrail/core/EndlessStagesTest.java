package com.magiclumos.phantrail.core;

import static org.junit.Assert.*;

import java.util.ArrayList;
import java.util.List;
import org.junit.Test;

/** Sonsuz mod: 10 aşamada bir yeni harita, 50 aşamada bir gölge avı; kalkan ödülü. */
public class EndlessStagesTest {
    private final List<Integer> events = new ArrayList<>();

    private GameWorld world() {
        GameWorld w = new GameWorld(5);
        w.setArenaHeight(1778f);
        w.start(DifficultyProfile.endless(), null, 5);
        w.spawnObstacles = w.spawnDiamonds = w.spawnPowerups = false;
        w.setEvents((t, x, y) -> events.add(t));
        return w;
    }

    private float a;

    /** Gölgelerden uzak, geniş daire. */
    private void circle(GameWorld w, float s) {
        for (int i = 0; i < Math.round(s * 60f) && w.state == GameWorld.RUNNING; i++) {
            a += 0.012f;
            w.setTarget(500f + (float) Math.cos(a) * 340f, 1150f + (float) Math.sin(a) * 340f);
            w.update(1f / 60f);
        }
    }

    private int count(int t) {
        int n = 0;
        for (int e : events) if (e == t) n++;
        return n;
    }

    @Test public void mapChangesEveryTenStagesWithItsObstaclesAndFeatures() {
        GameWorld w = world();
        w.shadowsHarmless = true;
        assertEquals(Maps.ENDLESS, w.theme);
        circle(w, 53f);
        assertEquals(Maps.ENDLESS, w.theme);
        for (int k = 1; k <= 4; k++) {
            while (w.stage < 10 * k) circle(w, 0.5f);
            assertEquals(k, w.theme.id);
            assertSame(Maps.ALL[k].weights, w.profile().weights);
            assertEquals(w.theme.has(MapTheme.F_WIND), w.profile().wind > 0f);
            assertEquals(w.theme.has(MapTheme.F_ICE), w.profile().iceGrip > 0f);
            assertEquals(w.theme.has(MapTheme.F_STORM), w.profile().meteorInterval > 0f);
        }
        assertEquals(4, count(GameEvents.THEME));
        assertEquals(0, count(GameEvents.FEAST_START));
    }

    @Test public void narrowWallsCloseSmoothlyAndKeepPlayerInside() {
        GameWorld w = world();
        w.shadowsHarmless = true;
        w.setTarget(0f, 1300f);
        for (int i = 0; i < 60; i++) w.update(1f / 60f);
        w.applyTheme(Maps.ALL[14]);
        float last = w.px;
        for (int i = 0; i < 180; i++) {
            w.update(1f / 60f);
            assertTrue(Math.abs(w.px - last) < 5f);
            last = w.px;
        }
        assertEquals(60f, w.profile().narrow, 0.01f);
        assertTrue(w.px >= w.minPlayerX() - 0.01f);
    }

    @Test public void huntAtStageFiftyThenEatenShadowsReturnOneByOne() {
        GameWorld w = world();
        w.shadowsHarmless = true;
        while (w.stage < 50) circle(w, 0.05f);
        assertEquals(1, count(GameEvents.FEAST_START));
        assertEquals(5, w.shadows.size());
        w.shadowsHarmless = false;
        float px = w.px, py = w.py;
        w.setTarget(px, py);
        int before = w.bonus;
        float t0 = w.time;
        while (w.feastTimer > 0f) { w.setTarget(px, py); w.update(1f / 60f); }
        assertEquals("av 5 sn sürer", 5f, w.time - t0, 0.1f);
        assertEquals(GameWorld.RUNNING, w.state);
        int eaten = w.feastEaten;
        assertTrue("yenen " + eaten, eaten >= 3);
        assertEquals(5 - eaten, w.shadows.size());
        assertEquals(eaten, count(GameEvents.SHADOW_EATEN));
        assertTrue(w.bonus - before >= 100 * eaten * (eaten + 1) / 2);
        // Yenenler birer birer döner
        w.shadowsHarmless = true;
        for (int k = 1; k <= eaten; k++) {
            circle(w, k == 1 ? 1.2f : GameWorld.RESPAWN_GAP);
            assertEquals(5 - eaten + k, w.shadows.size());
        }
        circle(w, 20f);
        assertEquals(5, w.shadows.size());
    }

    @Test public void huntLastsFiveRealSecondsInSlowTime() {
        GameWorld w = world();
        w.shadowsHarmless = true;
        w.startFeast();
        int frames = 0;
        while (w.feastTimer > 0f) { w.slowTimer = 1f; w.update(1f / 60f); frames++; }
        assertEquals(5f, frames / 60f, 0.1f);
    }

    @Test public void uneatenShadowIsDangerousAgainAfterHunt() {
        GameWorld w = world();
        circle(w, 4f);
        assertEquals(1, w.shadows.size());
        w.startFeast();
        circle(w, 5.1f);
        assertEquals(0f, w.feastTimer, 0f);
        assertEquals(1, w.shadows.size());
        float x = w.px, y = w.py;
        for (int i = 0; i < 60 * 8 && w.state == GameWorld.RUNNING; i++) { w.setTarget(x, y); w.update(1f / 60f); }
        assertEquals(GameWorld.CAUSE_SHADOW, w.cause);
    }

    @Test public void shieldKeptOneMinuteGivesOneExtraHit() {
        GameWorld w = world();
        w.shadowsHarmless = true;
        w.shield = true;
        circle(w, 59f);
        assertEquals(3, w.lives);
        circle(w, 1.5f);
        assertEquals(4, w.lives);
        assertFalse("kalkan hakka dönüştü", w.shield);
        assertEquals(1, count(GameEvents.EXTRA_HIT));
        circle(w, 61f);
        assertEquals("kalkansız yeni hak yok", 4, w.lives);
        w.shield = true;
        circle(w, 61f);
        assertEquals(5, w.lives);
        assertFalse(w.shield);
        w.shield = true;
        circle(w, 61f);
        assertEquals("üst sınır", 5, w.lives);
        assertTrue("hak doluyken kalkan boşa gitmez", w.shield);
    }

    @Test public void losingShieldResetsTheMinute() {
        GameWorld w = world();
        w.shadowsHarmless = true;
        w.shield = true;
        circle(w, 50f);
        w.shield = false; // kırıldı
        circle(w, 0.1f);
        w.shield = true;
        circle(w, 30f);
        assertEquals(3, w.lives);
        circle(w, 31f);
        assertEquals(4, w.lives);
    }

    @Test public void mapModeNeverChangesThemeOrStartsHunt() {
        GameWorld w = new GameWorld(5);
        w.setArenaHeight(1778f);
        MissionDef m = Missions.ALL[0];
        w.start(m.profile(), m, 5);
        w.spawnObstacles = w.spawnDiamonds = w.spawnPowerups = false;
        w.shadowsHarmless = true;
        w.setEvents((t, x, y) -> events.add(t));
        circle(w, 310f);
        assertEquals(0, count(GameEvents.THEME) + count(GameEvents.FEAST_START));
        assertSame(m.map, w.theme);
    }
}
