package com.magiclumos.doppelglow.screens;

import android.graphics.Canvas;
import android.graphics.Paint;

import com.magiclumos.doppelglow.GameView;
import com.magiclumos.doppelglow.core.Achievements;
import com.magiclumos.doppelglow.core.L10n;
import com.magiclumos.doppelglow.core.SkinDef;
import com.magiclumos.doppelglow.core.Skins;
import com.magiclumos.doppelglow.core.Synth;
import com.magiclumos.doppelglow.ui.Button;
import com.magiclumos.doppelglow.ui.Icons;
import com.magiclumos.doppelglow.ui.Screen;
import com.magiclumos.doppelglow.ui.Theme;
import com.magiclumos.doppelglow.ui.Ui;
import com.magiclumos.doppelglow.ui.WorldRenderer;

/** Karakter seçimi: 8 görünüm, elmasla satın alma, seçme. */
public final class SkinsScreen extends Screen {
    private final WorldRenderer bg = new WorldRenderer();
    private final Button back, actionBtn;
    private int focus;
    private float gridTop, cellW, cellH, gridL;
    private final String[] priceText = new String[Skins.ALL.length];
    private String diamondText = "";
    private String title = "", nameText = "", selectedText = "", ownedText = "";

    public SkinsScreen(GameView g) {
        super(g);
        back = add(makeBackButton());
        actionBtn = add(new Button("", Icons.NONE, Button.PRIMARY, this::act));
        for (int i = 0; i < Skins.ALL.length; i++) priceText[i] = Integer.toString(Skins.ALL[i].price);
    }

    @Override
    protected void onLocalize() {
        title = L10n.t("skins.title");
        selectedText = L10n.t("skins.selected");
        ownedText = L10n.t("skins.owned");
        refresh();
    }

    @Override
    public void enter() {
        super.enter();
        focus = g.progress.selectedSkin;
        refresh();
    }

    private void refresh() {
        diamondText = Integer.toString(g.progress.diamonds);
        SkinDef s = Skins.ALL[focus];
        nameText = s.name();
        // Etiket durum ve fiyata göre değişir: test kimliği dil/fiyattan bağımsız, duruma göre sabit
        if (g.progress.isUnlocked(focus)) {
            boolean sel = g.progress.selectedSkin == focus;
            actionBtn.label = sel ? selectedText : L10n.t("skins.select");
            actionBtn.id = sel ? "karakter-secili" : "karakter-sec";
            actionBtn.icon = sel ? Icons.CHECK : Icons.NONE;
            actionBtn.style = sel ? Button.SECONDARY : Button.PRIMARY;
            actionBtn.enabled = !sel;
            actionBtn.sub = null;
        } else {
            boolean afford = g.progress.diamonds >= s.price;
            actionBtn.label = L10n.f("skins.buy", s.price);
            actionBtn.id = "karakter-satin-al";
            actionBtn.icon = Icons.NONE;
            actionBtn.style = Button.GOLD;
            actionBtn.enabled = afford;
            actionBtn.sub = afford ? null : L10n.p("skins.need_more", s.price - g.progress.diamonds);
        }
    }

    private void act() {
        if (g.progress.isUnlocked(focus)) {
            g.progress.select(focus);
            g.save();
        } else if (g.progress.buySkin(focus)) {
            g.progress.select(focus);
            g.sound.play(Synth.PURCHASE);
            g.haptics.medium();
            g.toast(L10n.f("skins.unlocked_toast", Skins.ALL[focus].name()), Icons.PERSON);
            int gained = g.progress.checkAchievements(null, null);
            for (int id = 0; id < Achievements.COUNT; id++) {
                if ((gained & (1 << id)) != 0) g.toast(L10n.f("skins.achievement_toast", Achievements.title(id)), Icons.STAR);
            }
            g.save();
        }
        refresh();
        dumpTargets();
    }

    @Override
    protected void layout() {
        layoutBack(back);
        bg.s = w / 1000f;
        float cw = Math.min(w - 100f * u, 920f * u);
        gridL = (w - cw) / 2f;
        float bh = 120f * u;
        float btnTop = headerBottom() + 420f * u;
        actionBtn.set(w / 2f - 300f * u, btnTop, w / 2f + 300f * u, btnTop + bh);
        gridTop = btnTop + bh + 60f * u;
        cellW = cw / 4f;
        float avail = h - safeB - 40f * u - gridTop;
        cellH = Math.min(270f * u, avail / 3f);
    }

    @Override
    protected void dumpExtraTargets(String screen) {
        for (int i = 0; i < Skins.ALL.length; i++) {
            g.debugTarget(screen, "kart-" + i, gridL + (i % 4) * cellW + cellW / 2f, gridTop + (i / 4) * cellH + cellH / 2f);
        }
    }

    @Override
    protected void onTap(float x, float y) {
        if (y < gridTop || x < gridL || x > gridL + cellW * 4f) return;
        int col = (int) ((x - gridL) / cellW);
        int row = (int) ((y - gridTop) / cellH);
        if (row < 0 || row > 2 || col < 0 || col > 3) return;
        if (row * 4 + col >= Skins.ALL.length) return;
        focus = row * 4 + col;
        g.sound.play(Synth.TAP, 0.6f, 1.1f);
        refresh();
        dumpTargets();
    }

    @Override
    public boolean wantsBanner() { return true; }

    @Override
    public boolean onBack() {
        g.goMenu();
        return true;
    }

    @Override
    public void update(float dt) {
        super.update(dt);
        bg.update(dt, 0f);
    }

    @Override
    public void draw(Canvas c) {
        bg.drawBackground(c, w, h, time * 40f);
        drawHeader(c, title);
        Ui.diamondPill(c, w - safeR - 40f * u, safeT + 40f * u, 96f * u, diamondText, true);

        // Önizleme
        SkinDef s = Skins.ALL[focus];
        float cx = w / 2f, py = headerBottom() + 150f * u;
        float t = time * 1.4f;
        WorldRenderer.drawSkinPreview(c, s, cx - 150f * u + (float) Math.sin(t - 0.8f) * 40f * u, py + 20f * u, 70f * u, 0f, 0.9f, true);
        WorldRenderer.drawSkinPreview(c, s, cx + (float) Math.sin(t) * 40f * u, py, 90f * u, (float) Math.sin(t) * 0.25f, 1f, false);
        Ui.textFit(c, nameText, cx, py + 205f * u, 50f * u, w - 120f * u, Theme.WHITE, Paint.Align.CENTER, Ui.BOLD);

        // Izgara
        for (int i = 0; i < Skins.ALL.length; i++) {
            SkinDef k = Skins.ALL[i];
            int col = i % 4, row = i / 4;
            float l = gridL + col * cellW + 10f * u, tp = gridTop + row * cellH + 10f * u;
            float r = l + cellW - 20f * u, b = tp + cellH - 20f * u;
            boolean unlocked = g.progress.isUnlocked(i);
            boolean selected = g.progress.selectedSkin == i;
            int border = i == focus ? Theme.TEAL : (selected ? Theme.alpha(Theme.TEAL, 0.5f) : Theme.LINE);
            Ui.panel(c, l, tp, r, b, 32f * u, Theme.alpha(Theme.CARD, 0.95f), border, i == focus ? 4f * u : 2f * u);
            float ccx = (l + r) / 2f, ccy = tp + (b - tp) * 0.4f;
            float sz = Math.min(cellW, cellH) * 0.17f;
            if (unlocked) {
                WorldRenderer.drawSkinPreview(c, k, ccx, ccy, sz, 0f, 1f, false);
            } else {
                Ui.fill.setColor(Theme.alpha(Theme.MUTED, 0.35f));
                Ui.shape(c, k.shape, ccx, ccy, sz, 0f, Ui.fill);
                Icons.draw(c, Icons.LOCK, ccx, ccy, sz * 0.55f, Theme.WHITE);
            }
            float ly = b - (b - tp) * 0.16f;
            float lmax = r - l - 16f * u;
            if (selected) {
                Ui.textFit(c, selectedText, ccx, Ui.centerY(ly, 26f * u), 26f * u, lmax, Theme.TEAL, Paint.Align.CENTER, Ui.BOLD);
            } else if (unlocked) {
                Ui.textFit(c, ownedText, ccx, Ui.centerY(ly, 26f * u), 26f * u, lmax, Theme.MUTED, Paint.Align.CENTER, Ui.BOLD);
            } else {
                float tw = Ui.measure(priceText[i], 30f * u, Ui.NUMBERS);
                Ui.diamond(c, ccx - tw / 2f - 8f * u, ly, 13f * u, 1f);
                Ui.text(c, priceText[i], ccx + 14f * u, Ui.centerY(ly, 30f * u), 30f * u, Theme.GOLD, Paint.Align.CENTER, Ui.NUMBERS);
            }
        }
        drawButtons(c);
    }
}
