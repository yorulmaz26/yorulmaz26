# Reklam videoları — Prismway / Işık Yolu (İngilizce ve Türkçe, 30 sn ve 60 sn)

Reklam kampanyaları (Google Ads / YouTube, Meta, TikTok, Unity/AppLovin vb.) için hazırlanmış, hızlı kurgulu, müziğe senkron tanıtım videoları.
Tüm görüntüler oyunun **gerçek oynanışıdır**: oyun, testte gerçek çizimle 60 FPS oynatılıp kaydedildi (`PromoCaptureTest.adClips`).
Oyunda olmayan hiçbir özellik, sahte arayüz, reklam ya da filigran yok. Ekrandaki her iddia oyunla doğrulandı
(500 bölüm, 5 dünya, prizma, renk süzgeci, anahtar/kapı, blok itme, görünümler oyun içi parayla açılır, günlük bulmaca, internetsiz oynanış, 3 yıldız).

Dosya adları: `Prismway_Ad_<EN|TR>_<30s|60s>_<9x16|1x1|16x9>.mp4` (2 dil × 2 süre × 3 biçim = 12 video).
Türkçe videolarda oyun arayüzü de Türkçedir (ayrı Türkçe kayıt).

| Biçim | Çözünürlük | Kullanım |
|---|---|---|
| `9x16` | 1080×1920 | TikTok, Reels, Shorts, Stories, uygulama reklam ağları |
| `1x1` | 1080×1080 | Facebook/Instagram akışı |
| `16x9` | 1920×1080 | YouTube, Google Ads, web |

Teknik: H.264 High 4.2, 60 FPS, yuv420p, en fazla 12 Mb/sn · AAC 256 kb/sn 48 kHz stereo · ses −14 LUFS, gerçek tepe ≤ −1,5 dBTP
(sosyal platformların ses düzeyi standardı) · `+faststart`.

**Videolar git deposunda değildir** (12 video toplam ~500 MB). Teslim edilen dosyaları sakla;
yeniden üretmek için aşağıdaki araçları kullan.

## Kurgu

Akış: **Magic Lumos Software açılışı** (0–2 sn: devre desenli logo merkezden ışıkla açılır, parıltı süpürmesi, beyaz çakmayla geçiş) →
**oyun logosu** (2–4 sn: amblem yaylanarak gelir, şok halkası, oyun adı ışıkla soldan sağa "yazılır", alt ad belirir) → oynanış → kapanış kartı.

120 BPM'lik özgün müzik üzerinde her kesim vuruşa denk gelir: logo girişi (atmosferik) → kanca → mekanikler → yükseliş (tek vuruşluk kesimler) →
drop (ışık süpürmesi + darbe sesi) → ara → ikinci drop → kapanış. Efektler: vuruşa göre kamera yakınlaşması, kazanma anında ağır çekim + ışık patlaması +
hafif sarsıntı, ışıma (bloom), renk düzenleme, kinetik yazı (Roboto Black, neon parlama), kesimlerde ışık çakması. Oyun sesleri gerçek hamlelere senkron eklenir.

**30 sn (EN / TR):** CAN YOU SOLVE LEVEL 500? / 500. BÖLÜMÜ ÇÖZEBİLİR MİSİN? → ROTATE · REFLECT · SPLIT · MIX / DÖNDÜR · YANSIT · AYIR · KARIŞTIR →
BEND THE LIGHT / IŞIĞI BÜK, YOLU BUL → 500 LEVELS · 5 WORLDS / 500 BÖLÜM · 5 DÜNYA → KEYS & DOORS / ANAHTARLAR VE KAPILAR →
PUSH THE BLOCKS / TAŞLARI KAYDIR → UNLOCK SKINS / GÖRÜNÜMLERİ AÇ → EARN 3 STARS / 3 YILDIZI TOPLA → THINK FIRST. THEN MOVE. / ÖNCE DÜŞÜN. SONRA OYNA. → kapanış (son 4 sn).

**60 sn:** aynı yapı; ek olarak EVERY LEVEL A NEW PUZZLE, PRISMS, COLOR FILTERS, MAKE IT YOURS, A NEW PUZZLE EVERY DAY, NO WIFI? NO PROBLEM.,
EVERY MOVE COUNTS, FEWER MOVES / MORE STARS, OUTSMART EVERY PUZZLE, BECOME A LIGHT MASTER, LEVEL 500 IS WAITING., JUST ONE MORE LEVEL
(Türkçe karşılıklarıyla) → kapanış (son 6 sn).

Kapanış kartı: amblem, PRISMWAY / IŞIK YOLU (Türkçede IŞIK YOLU / PRISMWAY), slogan ("Guide the light, find the way." / "Işığı yönlendir, yolu bul."),
**DOWNLOAD FREE / ÜCRETSİZ İNDİR** düğmesi, **resmî Google Play rozeti** ("GET IT ON" / "İNDİRİN"; play.google.com'daki resmî rozet dosyası, değiştirilmeden),
Magic Lumos Software ve "Google Play and the Google Play logo are trademarks of Google LLC." satırı.

**Önemli:** Kapanışta indirme çağrısı ve Google Play rozeti var. Videoları oyun Google Play'de yayına girmeden reklamda kullanma.
Oyunda isteğe bağlı uygulama içi satın alma (reklamsız sürüm, can doldurma) var; "Free to play" ifadesi buna uygundur
(Play sayfasında "Uygulama içi satın alma içerir" etiketi zaten görünür).

## Telif

- Müzik: `tools/magaza/reklam/music.py` ile tamamen sentezlendi (örnek/loop kullanılmadı), özgün; ticari kullanım engeli yok.
- Oyun sesleri: oyunun kendi sesleri (`app/src/main/res/raw`).
- Yazı tipi: Roboto (Apache 2.0).
- Magic Lumos Software logosu: stüdyonun kendi görseli (`tools/magaza/reklam/assets/studio_logo.png`, "AI tarafından oluşturulan içerik" damgası kırpılarak).
- Google Play rozeti: Google'ın resmî rozeti; Google Play marka kurallarına göre değiştirilmeden kullanılır.

## Yeniden üretme

```bash
cd isik-yolu
./gradlew :app:testDebugUnitTest --tests '*PromoCaptureTest.adClips' -PpromoDir=/tmp/kayit -PpromoLang=en -PpromoAd
python3 tools/magaza/reklam/music.py 30 /tmp/muzik/music30.wav
python3 tools/magaza/reklam/music.py 60 /tmp/muzik/music60.wav
AD_LANG=en AD_MUSIC_DIR=/tmp/muzik python3 tools/magaza/reklam/ad_video.py /tmp/kayit 30 v Prismway_Ad_EN_30s_9x16.mp4   # v=9:16, s=1:1, h=16:9
# Türkçe: kaydı -PpromoLang=tr ile ayrı klasöre al, AD_LANG=tr ile üret
```
Gerekenler: Python 3 (numpy, scipy, Pillow), ffmpeg (libx264, aac). Yazılar ve kurgu planı `ad_video.py` içindeki `plan30()` / `plan60()` fonksiyonlarındadır.
Belirli klipleri yeniden kaydetmek için `-PpromoOnly=ad_500,ad_300` kullanılabilir.
