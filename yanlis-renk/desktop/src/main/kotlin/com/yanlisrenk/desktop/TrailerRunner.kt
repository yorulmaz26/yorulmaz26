package com.yanlisrenk.desktop

import com.badlogic.gdx.Gdx
import com.badlogic.gdx.backends.lwjgl3.Lwjgl3Application
import com.badlogic.gdx.backends.lwjgl3.Lwjgl3ApplicationConfiguration
import com.badlogic.gdx.graphics.GL20
import com.badlogic.gdx.scenes.scene2d.Actor
import com.badlogic.gdx.scenes.scene2d.Group
import com.badlogic.gdx.scenes.scene2d.Stage
import com.badlogic.gdx.scenes.scene2d.actions.Actions
import com.badlogic.gdx.scenes.scene2d.ui.Image
import com.badlogic.gdx.scenes.scene2d.ui.ScrollPane
import com.badlogic.gdx.scenes.scene2d.ui.Table
import com.badlogic.gdx.utils.Align
import com.badlogic.gdx.utils.ScreenUtils
import com.badlogic.gdx.utils.Scaling
import com.badlogic.gdx.utils.viewport.ExtendViewport
import com.yanlisrenk.game.Brand
import com.yanlisrenk.game.YanlisRenkGame
import com.yanlisrenk.game.screens.*
import com.yanlisrenk.game.ui.Pal
import com.yanlisrenk.game.ui.Ui
import com.yanlisrenk.logic.i18n.L
import com.yanlisrenk.logic.shop.Currency
import java.io.File
import java.io.OutputStream

/**
 * Tanıtım videosu kaydedici. Oyunu GERÇEK oynanışla (otomatik oyuncu) sabit 1/FPS adımlarla çalıştırır,
 * her kareyi ham RGBA olarak ffmpeg'e aktarır (H.264). Altyazı (SRT) ve sahne listesi aynı veriden yazılır.
 *
 * Argümanlar: <çıktı.mp4> lang=tr|en variant=store|social size=1080x1920 fps=30
 * Sahne metinleri: tools/trailer/captions_<lang>.json (düzenlenebilir kaynak).
 */
class TrailerGame(
    platform: DesktopPlatform,
    private val out: File,
    private val lang: String,
    private val variant: String,
    private val fps: Int,
    private val captions: Map<String, String>,
    private val cut: String = "classic",
) : com.badlogic.gdx.ApplicationListener {
    val game = YanlisRenkGame(platform)
    private lateinit var overlay: Stage
    private lateinit var ffmpeg: Process
    private lateinit var pipe: OutputStream
    private var shotIndex = -1
    private var shotFrame = 0
    private var totalFrames = 0
    private val srt = StringBuilder()
    private var srtIndex = 0
    private var lastCaption: String? = null
    private var captionStart = 0f
    private var scrollPane: ScrollPane? = null
    private var captionActor: Actor? = null
    private var scrollFrom = 0f
    private var scrollTo = 0f

    /** dur: saniye; caption: captions_<lang>.json anahtarı; setup: sahneyi kurar. */
    /** Reklam kurgusu: sahne içinde [at] saniyede ekrana çarpan büyük yazı. */
    private class Slam(val at: Float, val text: String, val color: com.badlogic.gdx.graphics.Color, val dur: Float = 0.95f)
    private class Shot(val dur: Float, val caption: String?, val scroll: Float = 0f, val world: Int = 0,
                       val speed: Float = 1f, val slams: List<Slam> = emptyList(), val setup: () -> Unit)
    /** Vurgu kareleri (kesme + yazı çarpması): sonradan ffmpeg ile yakınlaşma/sarsıntı efekti için. */
    private val hits = ArrayList<Int>()
    private val shots = ArrayList<Shot>()

    private fun play(mode: Mode, level: Int, skip: Float): () -> Unit = {
        val s = game.session
        s.data.unlockedLevel = maxOf(s.data.unlockedLevel, level); s.lives.refill()
        game.go({ GameScreen(game, mode, level) }, remember = false)
        (game.screen as GameScreen).debugStart(skip)
    }

    override fun create() {
        game.autoSync = false
        game.create()
        val s = game.session
        s.data.settings.language = lang
        L.setLanguage(lang)
        s.data.settings.reducedMotion = false
        for (i in 1..37) s.data.levelStars[i] = 3
        s.data.unlockedLevel = 38
        s.data.areaIntroSeen.addAll(1..100)
        s.data.tutorialsSeen.add("intro")
        s.credit(Currency.GOLD, 5200, "trailer"); s.credit(Currency.DIAMOND, 60, "trailer")
        listOf("char_robot", "char_panda", "char_kedi", "char_uzayli", "char_kristal").forEach { s.data.owned.add(it) }
        s.data.equipped["CHARACTER"] = "char_kedi"
        s.addXp(900); s.pendingAchievementToasts.clear()
        overlay = Stage(ExtendViewport(720f, 1280f))

        if (cut == "ad30" || cut == "ad60") {
            buildAd(cut == "ad60")
        } else if (cut == "highlight") {
            // Öne çıkanlar: 14 dünyadan en etkileyici bölümler, hızlı kurgu (her sahne gerçek oynanış)
            fun lv(level: Int, skip: Float, dur: Float, cap: String?) =
                Shot(dur, cap, world = com.yanlisrenk.logic.level.AreaCatalog.area(com.yanlisrenk.logic.level.AreaCatalog.areaOfLevel(level)).world, setup = play(Mode.LEVEL, level, skip))
            shots += lv(64, 7.0f, 1.5f, "hook")        // yanıltıcı renk kelimeleri
            shots += lv(489, 8.0f, 1.5f, "hook")       // Büyük Renk Evreni
            shots += lv(4, 3.5f, 2.0f, "tap")          // = kapılar
            shots += lv(9, 5.0f, 2.0f, "rule")         // ≠ kapılar
            shots += lv(34, 6.0f, 1.25f, "levels")     // Şeker Diyarı – dönen kapılar
            shots += lv(54, 9.0f, 1.25f, "levels")     // Bulut Krallığı – ayna
            shots += lv(84, 6.0f, 1.25f, "levels")     // Buz Vadisi – hafıza zinciri
            shots += lv(134, 7.0f, 1.25f, "levels")    // Kristal Mağarası – yanıp sönen
            shots += lv(159, 8.0f, 1.25f, "surprise")  // Güneş Çölü – sis
            shots += lv(194, 7.0f, 1.25f, "surprise")  // Oyuncak Şehri
            shots += lv(209, 7.0f, 1.25f, "surprise")  // Su Altı – dalga hızı
            shots += lv(239, 7.0f, 1.25f, "surprise")  // Gökkuşağı Adaları – renk pedleri
            shots += lv(289, 8.0f, 1.0f, "twists")     // Balon Dünyası
            shots += lv(409, 8.0f, 1.0f, "twists")     // Prizma Sarayı – ayna salonu
            shots += lv(459, 8.0f, 1.0f, "twists")     // Renk Karnavalı – atlıkarınca
            shots += lv(499, 9.0f, 1.0f, "twists")     // Büyük Renk Evreni
            shots += Shot(1.3f, "characters", scroll = 700f) { game.go({ CharactersScreen(game) }, remember = false) }
            shots += Shot(1.3f, "duel") {
                game.go({ TwoPlayerScreen(game, 7L) }, remember = false)
                (game.screen as TwoPlayerScreen).let { it.debugPlay(9f); it.autoPlay = true }
            }
            shots += Shot(2.0f, "stars") {
                game.go({ GameScreen(game, Mode.LEVEL, 12) }, remember = false)
                (game.screen as GameScreen).debugStart(200f)
            }
            shots += Shot(1.4f, "endless", setup = play(Mode.ENDLESS, 0, 32f))
        } else {
            // 0–3 sn: kanca · 3–8: mekanik · 8–15: deneyim · 15–22: çeşitlilik · 22–27: başarı · 27–30: marka
            shots += Shot(3.0f, "hook", setup = play(Mode.LEVEL, 63, 8.5f))
            shots += Shot(2.5f, "tap", setup = play(Mode.LEVEL, 3, 4.0f))
            shots += Shot(2.5f, "rule", setup = play(Mode.LEVEL, 7, 6.5f))
            shots += Shot(3.5f, "twists", setup = play(Mode.LEVEL, 52, 11.0f))
            shots += Shot(3.5f, "surprise", setup = play(Mode.LEVEL, 82, 6.0f))
            shots += Shot(1.6f, "levels", scroll = -900f) { game.go({ SagaMapScreen(game, 30) }, remember = false) }
            shots += Shot(1.2f, "worlds", setup = play(Mode.LEVEL, 278, 8.0f))
            shots += Shot(1.2f, "worlds", setup = play(Mode.LEVEL, 428, 7.0f))
            shots += Shot(1.4f, "characters", scroll = 700f) { game.go({ CharactersScreen(game) }, remember = false) }
            shots += Shot(1.6f, "duel") {
                game.go({ TwoPlayerScreen(game, 7L) }, remember = false)
                (game.screen as TwoPlayerScreen).let { it.debugPlay(9f); it.autoPlay = true }
            }
            shots += Shot(2.5f, "stars") {
                game.go({ GameScreen(game, Mode.LEVEL, 12) }, remember = false)
                (game.screen as GameScreen).debugStart(200f)
            }
            shots += Shot(2.5f, "endless", setup = play(Mode.ENDLESS, 0, 32f))
        }
        if (!cut.startsWith("ad")) shots += Shot(3.0f, null) { brandCard() }

        val (w, h) = Gdx.graphics.backBufferWidth to Gdx.graphics.backBufferHeight
        out.parentFile?.mkdirs()
        ffmpeg = ProcessBuilder(
            "ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgba", "-s", "${w}x$h", "-r", "$fps", "-i", "-",
            "-vf", "vflip", "-c:v", "libx264", "-preset", "medium", "-crf", "18", "-pix_fmt", "yuv420p", "-r", "$fps", out.absolutePath,
        ).redirectErrorStream(true).redirectOutput(ProcessBuilder.Redirect.INHERIT).start()
        pipe = ffmpeg.outputStream.buffered(1 shl 22)
        nextShot()
    }

    private fun nextShot() {
        shotIndex++
        shotFrame = 0
        if (shotIndex >= shots.size) { finish(); return }
        val sh = shots[shotIndex]
        overlay.clear()
        sh.setup()
        scrollPane = null
        if (sh.scroll != 0f) {
            (game.screen as? BaseScreen)?.stage?.let { st ->
                st.act(0f); st.root.children.forEach { (it as? Group)?.validateAll() }
                scrollPane = findScroll(st.root)?.also { sp ->
                    sp.layout(); sp.updateVisualScroll()
                    scrollFrom = sp.scrollY; scrollTo = (sp.scrollY + sh.scroll).coerceIn(0f, sp.maxY)
                    if (scrollTo == scrollFrom) { scrollFrom = (sp.maxY * 0.15f); scrollTo = (scrollFrom + kotlin.math.abs(sh.scroll)).coerceAtMost(sp.maxY) }
                }
            }
        }
        setCaption(sh.caption)
        hits += totalFrames
        if (cut.startsWith("ad") && shotIndex > 0) {
            val fl = Image(game.assets.drawable("white")); fl.setFillParent(true); fl.color.set(1f, 1f, 1f, 0.9f)
            fl.addAction(Actions.sequence(Actions.fadeOut(0.14f), Actions.removeActor())); overlay.addActor(fl)
        }
        if (cut.startsWith("ad")) for (sl in sh.slams) overlay.addAction(Actions.delay(sl.at, Actions.run { slam(sl) }))
        if (cut == "highlight") {
            // geçişte kısa beyaz parlama
            val fl = Image(game.assets.drawable("white")); fl.setFillParent(true); fl.color.set(1f, 1f, 1f, 0.85f)
            fl.addAction(Actions.sequence(Actions.fadeOut(0.18f), Actions.removeActor())); overlay.addActor(fl)
            if (sh.world > 0) {
                val w = com.yanlisrenk.logic.level.AreaCatalog.worlds[sh.world - 1]
                val tag = Table(); tag.setFillParent(true); tag.bottom().padBottom(60f)
                val chip = Table(); chip.background = game.ui.pill(Pal.hex(0x253858, 0.78f)); chip.pad(10f, 28f, 12f, 28f)
                chip.add(game.ui.label(L.f("saga.dunya", w.id, w.name), Ui.Size.M, Pal.WHITE))
                tag.add(chip); overlay.addActor(tag)
            }
        }
    }

    private fun Group.validateAll() { (this as? com.badlogic.gdx.scenes.scene2d.utils.Layout)?.validate(); children.forEach { (it as? Group)?.validateAll() } }

    private fun findScroll(a: Actor): ScrollPane? {
        if (a is ScrollPane) return a
        if (a is Group) for (c in a.children) findScroll(c)?.let { return it }
        return null
    }

    private val now: Float get() = totalFrames / fps.toFloat()

    private fun setCaption(key: String?) {
        val text = key?.let { captions[it] }
        if (text == lastCaption) { captionActor?.let { if (it.stage == null) overlay.addActor(it) }; return }
        closeSrt()
        lastCaption = text
        captionStart = now
        captionActor = null
        if (text == null) return
        val ui = game.ui
        val t = Table(); t.setFillParent(true); t.top().padTop(185f)
        val card = Table(); card.background = ui.pill(Pal.hex(0xFFFFFF, 0.93f)); card.pad(18f, 40f, 22f, 40f)
        card.add(ui.label(text, Ui.Size.XL, Pal.TEXT, Align.center, wrap = true)).width(600f)
        t.add(card).maxWidth(680f)
        card.isTransform = true; card.setOrigin(Align.center)
        card.color.a = 0f; card.setScale(0.85f)
        card.addAction(Actions.parallel(Actions.fadeIn(0.18f), Actions.scaleTo(1f, 1f, 0.25f, com.badlogic.gdx.math.Interpolation.swingOut)))
        overlay.addActor(t); captionActor = t
        t.layout(); card.setOrigin(Align.center)
    }

    private fun closeSrt() {
        val text = lastCaption ?: return
        if (now - captionStart < 0.05f) return
        srtIndex++
        srt.append(srtIndex).append('\n').append(ts(captionStart)).append(" --> ").append(ts(now)).append('\n').append(text.replace("\n", " ")).append("\n\n")
    }

    private fun ts(t: Float): String {
        val ms = (t * 1000).toLong()
        return "%02d:%02d:%02d,%03d".format(ms / 3600000, ms / 60000 % 60, ms / 1000 % 60, ms % 1000)
    }

    private val texCache = HashMap<String, com.badlogic.gdx.graphics.Texture>()
    /** tools/trailer/assets içindeki görseller (çalışma klasörü android/assets). */
    private fun tex(name: String) = texCache.getOrPut(name) {
        com.badlogic.gdx.graphics.Texture(Gdx.files.absolute(File("../../tools/trailer/assets/$name").canonicalPath), true).also {
            it.setFilter(com.badlogic.gdx.graphics.Texture.TextureFilter.MipMapLinearLinear, com.badlogic.gdx.graphics.Texture.TextureFilter.Linear)
        }
    }

    /** Stüdyo açılışı: koyu arka plan yavaşça yaklaşır, Magic Lumos logosu büyüyerek gelir, ışık süzülür, parlayarak çıkar. */
    private fun studioIntro() {
        game.go({ SplashLikeBackground(game) }, remember = false)
        val bg = Image(com.badlogic.gdx.graphics.g2d.TextureRegion(tex("magic_lumos_bg.jpg"))); bg.setFillParent(true)
        overlay.addActor(bg)
        bg.setOrigin(360f, 640f); bg.color.a = 0f; bg.setScale(1.12f)
        bg.addAction(Actions.parallel(Actions.fadeIn(0.25f), Actions.scaleTo(1f, 1f, 2f, com.badlogic.gdx.math.Interpolation.sineOut)))
        val reg = com.badlogic.gdx.graphics.g2d.TextureRegion(tex("magic_lumos_intro.png"))
        val w = 720f; val h = w * reg.regionHeight / reg.regionWidth
        val holder = Table(); holder.setFillParent(true)
        val logo = Image(reg); holder.add(logo).size(w, h)
        overlay.addActor(holder); holder.layout()
        logo.setOrigin(Align.center); logo.setScale(0.55f); logo.color.a = 0f
        logo.addAction(Actions.sequence(Actions.delay(0.1f), Actions.run { hits += totalFrames },
            Actions.parallel(Actions.fadeIn(0.2f), Actions.scaleTo(1f, 1f, 0.6f, com.badlogic.gdx.math.Interpolation.pow3Out)),
            Actions.scaleTo(1.05f, 1.05f, 0.9f),
            Actions.parallel(Actions.scaleTo(1.25f, 1.25f, 0.2f), Actions.fadeOut(0.2f))))
        // altta küçük "presents" yok; sade marka
        val fl = Image(game.assets.drawable("white")); fl.setFillParent(true); fl.color.set(1f, 1f, 1f, 0f)
        overlay.addActor(fl)
        fl.addAction(Actions.sequence(Actions.delay(1.82f), Actions.alpha(0.9f, 0.16f)))
    }

    /** Oyun logosu: çarparak gelir, zıplar, yıldızlar saçılır, alt başlık belirir. */
    private fun gameLogoIntro() {
        game.go({ SplashLikeBackground(game) }, remember = false)
        val ui = game.ui
        val t = Table(); t.setFillParent(true); t.padBottom(120f)
        val logo = Image(game.assets.drawable(Brand.logo(game.assets)), Scaling.fit)
        t.add(logo).size(680f, if (Brand.turkishMain) 500f else 280f).row()
        val sub = ui.label(Brand.subName, Ui.Size.XL, Pal.TEXT); t.add(sub).padTop(6f).row()
        overlay.addActor(t); t.layout()
        logo.setOrigin(Align.center); logo.setScale(2.4f); logo.rotation = 8f; logo.color.a = 0f
        logo.addAction(Actions.sequence(Actions.run { hits += totalFrames },
            Actions.parallel(Actions.fadeIn(0.06f), Actions.scaleTo(1f, 1f, 0.32f, com.badlogic.gdx.math.Interpolation.pow3Out), Actions.rotateTo(0f, 0.32f)),
            Actions.scaleTo(1.06f, 0.94f, 0.08f), Actions.scaleTo(1f, 1f, 0.22f, com.badlogic.gdx.math.Interpolation.swingOut),
            Actions.forever(Actions.sequence(Actions.scaleTo(1.03f, 1.03f, 0.45f), Actions.scaleTo(1f, 1f, 0.45f)))))
        sub.color.a = 0f
        sub.addAction(Actions.sequence(Actions.delay(0.45f), Actions.fadeIn(0.25f)))
        // yıldız patlaması
        val cx = 360f; val cy = 720f
        for (k in 0 until 10) {
            val st = ui.icon(if (k % 2 == 0) "star_full" else "sparkle", 70f)
            st.setPosition(cx - 35f, cy - 35f); st.setOrigin(Align.center); st.color.a = 0f; st.setScale(0.4f)
            val ang = Math.toRadians(k * 36.0 + 10); val r = 300f + (k % 3) * 60f
            st.addAction(Actions.sequence(Actions.delay(0.25f),
                Actions.parallel(Actions.fadeIn(0.05f), Actions.moveBy((Math.cos(ang) * r).toFloat(), (Math.sin(ang) * r).toFloat(), 0.7f, com.badlogic.gdx.math.Interpolation.pow2Out),
                    Actions.scaleTo(1f, 1f, 0.3f), Actions.rotateBy(180f, 0.7f)),
                Actions.fadeOut(0.3f)))
            overlay.addActor(st)
        }
    }

    private val YEL = Pal.hex(0xFFC933); private val RED = Pal.hex(0xFF5A5F); private val BLU = Pal.hex(0x3D8BFF)
    private val GRN = Pal.hex(0x3CC46B); private val PNK = Pal.hex(0xFF5E8E); private val NAVY = Pal.hex(0x1B2440)

    /** Ekrana çarpan büyük yazı: lacivert gölge + renkli katman + beyaz yazı, büyükten küçüğe çarpma, hafif eğim. */
    private fun slam(sl: Slam) {
        hits += totalFrames
        val ui = game.ui
        fun lbl(c: com.badlogic.gdx.graphics.Color) = ui.label(sl.text, Ui.Size.HUGE, c).also { it.setAlignment(Align.center); (it as? com.yanlisrenk.game.ui.FitLabel)?.minScale = 0.3f }
        val st = com.badlogic.gdx.scenes.scene2d.ui.Stack()
        val back = Table(); back.add(lbl(NAVY)).width(590f).padLeft(20f).padTop(22f)
        val mid = Table(); mid.add(lbl(sl.color)).width(590f).padLeft(10f).padTop(11f)
        val front = Table(); front.add(lbl(Pal.WHITE)).width(590f).padRight(2f)
        st.add(back); st.add(mid); st.add(front)
        val holder = Table(); holder.setFillParent(true); holder.center().padBottom(260f)
        holder.add(st).width(620f)
        overlay.addActor(holder); holder.layout()
        st.isTransform = true; st.setOrigin(Align.center)
        st.setScale(2.6f); st.rotation = -9f; st.color.a = 0f
        st.addAction(Actions.sequence(
            Actions.parallel(Actions.fadeIn(0.06f), Actions.scaleTo(1f, 1f, 0.16f, com.badlogic.gdx.math.Interpolation.pow3Out),
                Actions.rotateTo(-3f, 0.16f)),
            Actions.scaleTo(1.04f, 1.04f, maxOf(0.05f, sl.dur - 0.3f)),
            Actions.parallel(Actions.scaleTo(1.3f, 1.3f, 0.12f), Actions.fadeOut(0.12f)),
            Actions.run { holder.remove() }))
    }

    /** Reklam kurgusu (30 / 60 sn), müzikle hizalı (120 BPM: 1 vuruş 0,5 sn). */
    private fun buildAd(long: Boolean) {
        fun lv(level: Int, skip: Float, dur: Float, speed: Float = 1f, vararg sl: Slam) =
            Shot(dur, null, speed = speed, slams = sl.toList(), setup = play(Mode.LEVEL, level, skip))
        fun t(k: String, d: String) = captions[k] ?: d
        // 0–4 sn: açılış — Magic Lumos Software logosu (2 sn) + oyun logosu (2 sn), müziğin giriş bölümüyle hizalı
        shots += Shot(2f, null) { studioIntro() }
        shots += Shot(2f, null) { gameLogoIntro() }
        // kanca (davullar 4. saniyede girer)
        shots += lv(64, 7.0f, 2f, 0.45f, Slam(0.1f, t("ad_hook1", "THINK YOU'RE\nFAST?"), YEL, 1.8f))
        if (long) {
            shots += lv(489, 8.0f, 2f, 1.15f, Slam(0.0f, t("ad_hook2", "THINK AGAIN."), RED, 1.9f))
            shots += lv(4, 3.5f, 2f, 1f, Slam(0.0f, t("ad_tap", "TAP"), BLU, 0.9f), Slam(1.0f, t("ad_switch", "SWITCH\nCOLORS"), PNK, 0.95f))
            shots += lv(4, 6.0f, 1f, 1f, Slam(0.0f, t("ad_same", "SAME\nCOLOR"), GRN, 0.95f))
            shots += lv(9, 5.0f, 1f, 1f, Slam(0.0f, t("ad_diff", "DIFFERENT\nCOLOR"), RED, 0.95f))
        } else {
            shots += lv(489, 8.0f, 1f, 1.15f, Slam(0.0f, t("ad_hook2", "THINK AGAIN."), RED, 0.95f))
            shots += lv(4, 3.5f, 1f, 1f, Slam(0.0f, t("ad_tap", "TAP"), BLU, 0.95f))
            shots += lv(4, 6.0f, 1f, 1f, Slam(0.0f, t("ad_same", "SAME\nCOLOR"), GRN, 0.95f))
            shots += lv(9, 5.0f, 1f, 1f, Slam(0.0f, t("ad_diff", "DIFFERENT\nCOLOR"), RED, 0.95f))
        }
        // dünyalar montajı (her vuruşta bir kesme)
        val worlds = if (long) listOf(34 to 6f, 54 to 9f, 84 to 6f, 134 to 7f, 159 to 8f, 194 to 7f, 209 to 7f, 239 to 7f,
            279 to 8f, 289 to 8f, 304 to 7f, 334 to 7f, 384 to 8f, 409 to 8f, 459 to 8f, 499 to 9f)
        else listOf(34 to 6f, 54 to 9f, 84 to 6f, 134 to 7f, 194 to 7f, 239 to 7f)
        val montageSlams = mapOf(0 to Slam(0f, t("ad_worlds", "20\nWORLDS"), YEL), 2 to Slam(0f, t("ad_levels", "500\nLEVELS"), BLU),
            4 to Slam(0f, t("ad_twists", "NEW\nTWISTS"), PNK), 8 to Slam(0f, t("ad_cute", "CUTE"), GRN), 10 to Slam(0f, t("ad_tricky", "TRICKY"), RED),
            12 to Slam(0f, t("ad_fast", "FAST"), YEL))
        worlds.forEachIndexed { i, (l, sk) -> shots += lv(l, sk, 1f, 1f, *listOfNotNull(montageSlams[i]).toTypedArray()) }
        if (long) {
            shots += Shot(2f, null, scroll = 700f, slams = listOf(Slam(0f, t("ad_chars", "30\nCHARACTERS"), PNK, 1.9f))) { game.go({ CharactersScreen(game) }, remember = false) }
            shots += Shot(2f, null, scroll = -900f, slams = listOf(Slam(0f, t("ad_journey", "EPIC\nJOURNEY"), BLU, 1.9f))) { game.go({ SagaMapScreen(game, 30) }, remember = false) }
        }
        // mekanikler (sakin bölümde vuruşlara çarpan tek kelimeler)
        val twists = listOf(Triple(54, 9f, "MIRRORS"), Triple(159, 8f, "FOG"), Triple(84, 6f, "MEMORY"), Triple(134, 7f, "FLICKER"),
            Triple(64, 9f, "WORD\nTRICKS"), Triple(129, 7f, "FAKE\nGATES"), Triple(29, 6f, "LOCKED\nCOLORS"), Triple(39, 7f, "RAINBOWS"))
        val tw = if (long) twists else twists.take(4)
        val colors = listOf(BLU, YEL, PNK, GRN, RED, YEL, BLU, PNK)
        tw.forEachIndexed { i, (l, sk, w) -> shots += lv(l, sk, 1f, 1f, Slam(0f, t("ad_tw$i", w), colors[i])) }
        // yükseliş
        shots += Shot(2f, null, slams = listOf(Slam(0.4f, t("ad_combo", "COMBO!"), YEL, 1.5f)), setup = play(Mode.ENDLESS, 0, 32f))
        shots += Shot(1f, null, slams = listOf(Slam(0f, t("ad_1v1", "1 VS 1"), RED))) {
            game.go({ TwoPlayerScreen(game, 7L) }, remember = false)
            (game.screen as TwoPlayerScreen).let { it.debugPlay(9f); it.autoPlay = true }
        }
        shots += lv(499, 10f, 1f, 1.35f)
        // drop
        shots += Shot(2f, null, slams = listOf(Slam(0.35f, t("ad_perfect", "PERFECT!"), GRN, 1.5f))) {
            game.go({ GameScreen(game, Mode.LEVEL, 12) }, remember = false)
            (game.screen as GameScreen).debugStart(200f)
        }
        if (long) {
            shots += Shot(2f, null, slams = listOf(Slam(0f, t("ad_friend", "CHALLENGE\nA FRIEND"), PNK, 1.9f))) {
                game.go({ TwoPlayerScreen(game, 9L) }, remember = false)
                (game.screen as TwoPlayerScreen).let { it.debugPlay(6f); it.autoPlay = true }
            }
            shots += Shot(2f, null, slams = listOf(Slam(0f, t("ad_record", "BEAT YOUR\nRECORD"), YEL, 1.9f)), setup = play(Mode.ENDLESS, 0, 45f))
            shots += lv(474, 8f, 1f, 1.2f); shots += lv(424, 8f, 1f, 1.2f); shots += lv(489, 9f, 1f, 1.2f); shots += lv(64, 8f, 1f, 1.2f)
        }
        shots += Shot(if (long) 6f else 4f, null) { adEndCard() }
    }

    /** Reklam kapanışı: logo düşer ve zıplar, slogan çarpar, "oyna" çağrısı nabız gibi atar. */
    private fun adEndCard() {
        game.go({ SplashLikeBackground(game) }, remember = false)
        val ui = game.ui
        val t = Table(); t.setFillParent(true)
        val logo = Image(game.assets.drawable(Brand.logo(game.assets)), Scaling.fit)
        t.add(logo).size(660f, if (Brand.turkishMain) 480f else 270f).row()
        t.add(ui.label(Brand.subName, Ui.Size.XL, Pal.TEXT)).padTop(2f).row()
        val tag = ui.label(captions["ad_tagline"] ?: "DON'T TRUST YOUR EYES.", Ui.Size.XL, NAVY)
        t.add(tag).padTop(40f).row()
        val b = ui.button(captions["ad_cta"] ?: "PLAY FREE", Pal.GREEN, "play", Ui.Size.XL) {}
        t.add(b).width(540f).height(150f).padTop(44f).row()
        val badge = Image(com.badlogic.gdx.graphics.g2d.TextureRegion(tex("google_play_badge_${if (lang == "tr") "tr" else "en"}.png")))
        t.add(badge).size(440f, 170f).padTop(28f).row()
        t.add(ui.label(Brand.DEVELOPER, Ui.Size.M, Pal.TEXT_SOFT)).padTop(36f).row()
        overlay.addActor(t); t.layout()
        logo.setOrigin(Align.center); logo.setScale(0.2f); logo.color.a = 0f
        logo.addAction(Actions.sequence(Actions.parallel(Actions.fadeIn(0.08f), Actions.scaleTo(1f, 1f, 0.55f, com.badlogic.gdx.math.Interpolation.swingOut))))
        tag.color.a = 0f; tag.setOrigin(Align.center)
        tag.addAction(Actions.sequence(Actions.delay(0.5f), Actions.run { hits += totalFrames }, Actions.fadeIn(0.08f)))
        badge.color.a = 0f; badge.setOrigin(Align.center)
        badge.addAction(Actions.sequence(Actions.delay(1.3f), Actions.parallel(Actions.fadeIn(0.15f), Actions.sequence(Actions.scaleTo(0.8f, 0.8f), Actions.scaleTo(1f, 1f, 0.3f, com.badlogic.gdx.math.Interpolation.swingOut)))))
        b.isTransform = true; b.setOrigin(Align.center); b.color.a = 0f; b.setScale(0.6f)
        b.addAction(Actions.sequence(Actions.delay(1.0f), Actions.parallel(Actions.fadeIn(0.1f), Actions.scaleTo(1f, 1f, 0.3f, com.badlogic.gdx.math.Interpolation.swingOut)),
            Actions.forever(Actions.sequence(Actions.scaleTo(1.07f, 1.07f, 0.25f), Actions.scaleTo(1f, 1f, 0.25f)))))
    }

    /** 27–30 sn: marka kapanışı (logo, iki dilli ad, geliştirici; sosyal sürümde çağrı butonu). */
    private fun brandCard() {
        game.go({ SplashLikeBackground(game) }, remember = false)
        val ui = game.ui
        val t = Table(); t.setFillParent(true)
        val key = Brand.logo(game.assets)
        t.add(Image(game.assets.drawable(key), Scaling.fit)).size(620f, if (Brand.turkishMain) 470f else 260f).row()
        t.add(ui.label(Brand.subName, Ui.Size.XL, Pal.TEXT)).padTop(4f).row()
        if (variant == "social") {
            val b = ui.button(captions["cta"] ?: "", Pal.GREEN, "play", Ui.Size.XL) {}
            t.add(b).width(560f).height(150f).padTop(50f).row()
            b.isTransform = true
            b.addAction(Actions.forever(Actions.sequence(Actions.scaleTo(1.06f, 1.06f, 0.45f), Actions.scaleTo(1f, 1f, 0.45f))))
            captions["cta_sub"]?.let { t.add(ui.label(it, Ui.Size.M, Pal.TEXT_SOFT)).padTop(18f).row() }
        } else {
            captions["tagline"]?.let { t.add(ui.label(it, Ui.Size.L, Pal.TEXT_SOFT)).padTop(36f).row() }
        }
        t.add(ui.label(Brand.DEVELOPER, Ui.Size.M, Pal.TEXT_SOFT)).padTop(70f).row()
        t.color.a = 0f
        t.addAction(Actions.fadeIn(0.35f))
        overlay.addActor(t)
        t.layout()
        overlay.root.children.forEach { a -> if (a is Table) a.children.forEach { c -> if (c is com.badlogic.gdx.scenes.scene2d.ui.Button) c.setOrigin(Align.center) } }
    }

    override fun render() {
        if (shotIndex >= shots.size) return
        val dt = 1f / fps
        Gdx.gl.glClearColor(1f, 1f, 1f, 1f)
        Gdx.gl.glClear(GL20.GL_COLOR_BUFFER_BIT)
        game.screen?.render(dt * shots[shotIndex].speed)
        scrollPane?.let { sp ->
            val k = (shotFrame + 1f) / (shots[shotIndex].dur * fps)
            val e = com.badlogic.gdx.math.Interpolation.smooth.apply(k.coerceIn(0f, 1f))
            sp.scrollY = scrollFrom + (scrollTo - scrollFrom) * e; sp.updateVisualScroll()
        }
        overlay.viewport.apply()
        overlay.act(dt); overlay.draw()
        val w = Gdx.graphics.backBufferWidth; val h = Gdx.graphics.backBufferHeight
        val px = ScreenUtils.getFrameBufferPixels(0, 0, w, h, false)
        pipe.write(px)
        totalFrames++; shotFrame++
        if (shotFrame >= Math.round(shots[shotIndex].dur * fps)) nextShot()
    }

    private fun finish() {
        closeSrt(); lastCaption = null
        pipe.flush(); pipe.close()
        val code = ffmpeg.waitFor()
        File(out.parentFile, out.nameWithoutExtension + ".srt").writeText(srt.toString())
        File(out.parentFile, out.nameWithoutExtension + "_hits.txt").writeText(hits.joinToString(","))
        File(out.parentFile, out.nameWithoutExtension + "_shots.txt").writeText(
            "frames=$totalFrames fps=$fps duration=${"%.2f".format(now)}s ffmpeg=$code lang=$lang variant=$variant\n")
        println("TRAILER OK: ${out.absolutePath} frames=$totalFrames ffmpeg=$code")
        Gdx.app.exit()
    }

    override fun resize(width: Int, height: Int) { game.resize(width, height); overlay.viewport.update(width, height, true) }
    override fun pause() {}
    override fun resume() {}
    override fun dispose() { runCatching { game.dispose() } }
}

/** Marka kapanışı için yalnızca menü arka planını çizen boş ekran. */
class SplashLikeBackground(game: YanlisRenkGame) : BaseScreen(game) {
    override val showBanner: Boolean = false
    override fun build() {}
}

fun main(args: Array<String>) {
    val out = File(args.firstOrNull() ?: "build/trailer.mp4")
    val opts = args.drop(1).filter { '=' in it }.associate { it.substringBefore('=') to it.substringAfter('=') }
    val lang = opts["lang"] ?: "tr"
    val variant = opts["variant"] ?: "store"
    val fps = opts["fps"]?.toIntOrNull() ?: 30
    val (w, h) = (opts["size"] ?: "1080x1920").split('x').map { it.toInt() }
    val capFile = File(opts["captions"]?.takeIf { it.isNotBlank() } ?: "../../tools/trailer/captions_$lang.json")
    val captions = L.parse(capFile.readText())
    val cut = opts["cut"] ?: "classic"
    val tmp = kotlin.io.path.createTempDirectory("yrtrailer").toFile()
    val platform = DesktopPlatform(tmp).also { it.allowNetwork = false; it.fakeAds = FakeAds(bannerPx = 0) }
    val cfg = Lwjgl3ApplicationConfiguration()
    cfg.setTitle("Trailer")
    cfg.setWindowedMode(w, h)
    cfg.setResizable(false)
    cfg.setBackBufferConfig(8, 8, 8, 8, 16, 0, 4)
    cfg.setForegroundFPS(0)
    cfg.useVsync(false)
    cfg.disableAudio(true)
    Lwjgl3Application(TrailerGame(platform, out, lang, variant, fps, captions, cut), cfg)
}
