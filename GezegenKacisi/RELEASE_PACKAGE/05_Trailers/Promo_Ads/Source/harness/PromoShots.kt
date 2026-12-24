import android.app.Activity
import android.graphics.Bitmap
import android.graphics.Canvas
import com.example.gezegenkacisi.PlanetType
import com.example.gezegenkacisi.Skin
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode
import java.io.File

/**
 * Reklam fragmanı için ham oynanış klipleri (yazısız, 60 fps) ve marka parçaları.
 * Her klibin yanına kare kare roket konumu / puan / dokunma bilgisi (JSON) yazılır; kurgu Python'da yapılır.
 * Çalıştırma: -Dpromo.dir=... -Dpromo.clips=lava,storm,... (boşsa hepsi)
 */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34], qualifiers = "w360dp-h640dp-xxhdpi")
@GraphicsMode(GraphicsMode.Mode.NATIVE)
class PromoShots {
    private val out = File(System.getenv("PROMO_DIR") ?: "/tmp/promo")
    private val want = (System.getenv("PROMO_CLIPS") ?: "").split(",").filter { it.isNotBlank() }.toSet()
    private val W = (System.getenv("PROMO_W") ?: "1440").toInt()
    private val H = (System.getenv("PROMO_H") ?: "2560").toInt()
    private val FPS = 60

    private class Rec(val file: File, w: Int, h: Int, fps: Int) {
        val vid = VideoOut(File(file.path + ".mp4"), w, h, fps)
        val rows = StringBuilder()
        fun add(s: Studio, tap: Boolean, ev: Boolean = false) {
            val sc = (s.get("scale") as Number).toFloat()
            val x = (s.get("rocketX") as Number).toFloat() * sc
            val y = (s.get("rocketY") as Number).toFloat() * sc
            val score = s.get("score") as Int
            val coins = (s.get("runCoins") as Int) + (s.get("coins") as Int)
            if (rows.isNotEmpty()) rows.append(',')
            rows.append("[%.1f,%.1f,%d,%d,%d,%d,\"%s\"]".format(x, y, score, coins, if (tap) 1 else 0, if (ev) 1 else 0, s.stateName()))
            vid.frame(s.render())
        }
        fun close() { vid.close(); File(file.path + ".json").writeText("[$rows]") }
    }

    private class Spec(val name: String, val kind: String, val map: Int = 0, val diff: Int = 1, val pre: Float = 3f,
                       val sec: Float = 6f, val skin: Skin = Skin.CLASSIC, val level: Int = 16)

    private val specs = listOf(
        Spec("earth", "endless", 0, 1, 2f, 7f, Skin.CLASSIC),
        Spec("ice", "endless", 1, 1, 3f, 6f, Skin.COMET),
        Spec("lava", "endless", 2, 1, 5f, 7f, Skin.CLASSIC),
        Spec("gas", "endless", 3, 1, 4f, 6f, Skin.SHUTTLE),
        Spec("asteroid", "endless", 4, 1, 4f, 6f, Skin.NIGHT),
        Spec("blackhole", "endless", 5, 1, 4f, 7f, Skin.UFO),
        Spec("storm", "endless", 6, 1, 5f, 7f, Skin.GOLD),
        Spec("meteor", "endless", 7, 0, 5f, 7f, Skin.CRYSTAL),
        Spec("toxic", "endless", 8, 1, 4f, 6f, Skin.EMERALD),
        Spec("core", "endless", 9, 1, 4f, 7f, Skin.LAVA_PLANET),
        Spec("hard", "endless", 0, 2, 6f, 7f, Skin.CLASSIC),
        Spec("ringed", "endless", 3, 2, 5f, 6f, Skin.RING_PLANET),
        Spec("win", "level", sec = 5f, level = 16),
        Spec("maps", "maps", sec = 5f),
        Spec("shop", "shop", sec = 3.5f),
        Spec("mp", "mp", map = 3, sec = 6f),
    )

    @Test fun clips() {
        val act = Robolectric.buildActivity(Activity::class.java).create().start().get()
        out.mkdirs()
        for (sp in specs) {
            if (want.isNotEmpty() && sp.name !in want) continue
            val t0 = System.currentTimeMillis()
            val sc = Scenes(act, W, H, "en", FPS, 1)
            sc.extra = mapOf("skins" to Skin.entries.joinToString(",") { it.name }, "skin" to sp.skin.name)
            val rec = Rec(File(out, sp.name), W, H, FPS)
            when (sp.kind) {
                "endless" -> sc.endless(sp.map, sp.diff, sp.pre, sp.sec, { s, _, tp -> rec.add(s, tp) })
                "level" -> sc.levelWin(sp.level, sp.sec, { s, _, tp -> rec.add(s, tp) })
                "maps" -> { sc.extra = emptyMap(); sc.mapCarousel(sp.sec, 0.5f, 0) { s, _, ev -> rec.add(s, false, ev) } }
                "shop" -> { sc.extra = emptyMap(); sc.shop(sp.sec, 1.2f, 5) { s, _, ev -> rec.add(s, false, ev) } }
                "mp" -> sc.multiplayer(sp.sec, sp.map, { s, _, _ -> rec.add(s, false) })
            }
            rec.close()
            println("klip ${sp.name}: ${rec.vid.frames} kare, ${(System.currentTimeMillis() - t0) / 1000}s")
        }
    }

    /** Saydam marka parçaları: amblem, her araç, birkaç gezegen (kinetik yazı ve kapanış kartı için). */
    @Test fun assets() {
        if (want.isNotEmpty() && "assets" !in want) return
        val act = Robolectric.buildActivity(Activity::class.java).create().start().get()
        val s = Studio(act, 1080, 1920, "en")
        val b = Brand(s)
        val dir = File(out, "assets"); dir.mkdirs()
        fun png(name: String, size: Int, draw: (Canvas) -> Unit) {
            val bmp = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
            draw(Canvas(bmp)); b.save(bmp, File(dir, "$name.png"))
        }
        png("emblem", 1600) { b.emblem(it, 800f, 800f, 1500f) }
        for (sk in Skin.entries) png("skin_${sk.name.lowercase()}", 800) { b.rocket(it, 400f, 400f, 6.2f, 0f, sk, 1f) }
        val types = listOf(PlanetType.GAS to true, PlanetType.LAVA to false, PlanetType.OCEAN to false, PlanetType.ICE to false,
            PlanetType.CRYSTAL to false, PlanetType.TOXIC to true, PlanetType.ROCKY to false, PlanetType.DARK to true)
        for ((t, ring) in types) png("planet_${t.name.lowercase()}", 1000) { b.planet(it, 500f, 500f, if (ring) 300f else 440f, t, ring) }
        println("varlıklar tamam")
    }
}
