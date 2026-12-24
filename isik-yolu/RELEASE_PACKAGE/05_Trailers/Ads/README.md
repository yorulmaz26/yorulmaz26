# Reklam videoları — Prismway (İngilizce, 30 sn ve 60 sn)

Reklam kampanyaları (Google Ads / YouTube, Meta, TikTok, Unity/AppLovin vb.) için hazırlanmış, hızlı kurgulu, müziğe senkron tanıtım videoları.
Tüm görüntüler oyunun **gerçek oynanışıdır**: oyun, testte gerçek çizimle 60 FPS oynatılıp kaydedildi (`PromoCaptureTest.adClips`).
Oyunda olmayan hiçbir özellik, sahte arayüz, reklam ya da filigran yok. Ekrandaki her iddia oyunla doğrulandı
(500 bölüm, 5 dünya, prizma, renk süzgeci, anahtar/kapı, blok itme, görünümler oyun içi parayla açılır, günlük bulmaca, internetsiz oynanış, 3 yıldız).

| Dosya | Süre | Çözünürlük | Kullanım |
|---|---|---|---|
| `prismway_ad_30s_9x16.mp4` | 30,0 sn | 1080×1920 (9:16) | TikTok, Reels, Shorts, Stories, uygulama reklam ağları |
| `prismway_ad_30s_1x1.mp4` | 30,0 sn | 1080×1080 (1:1) | Facebook/Instagram akışı |
| `prismway_ad_30s_16x9.mp4` | 30,0 sn | 1920×1080 (16:9) | YouTube, Google Ads, web |
| `prismway_ad_60s_9x16.mp4` | 60,0 sn | 1080×1920 | aynı (uzun sürüm) |
| `prismway_ad_60s_1x1.mp4` | 60,0 sn | 1080×1080 | aynı |
| `prismway_ad_60s_16x9.mp4` | 60,0 sn | 1920×1080 | aynı |

Teknik: H.264 High 4.2, 60 FPS, yuv420p, en fazla 12 Mb/sn · AAC 256 kb/sn 48 kHz stereo · ses −14 LUFS, gerçek tepe ≤ −1,5 dBTP
(sosyal platformların ses düzeyi standardı) · `+faststart`.

**Videolar git deposunda değildir** (toplam ~400 MB; 60 sn dosyaları GitHub'ın dosya sınırına yakın). Teslim edilen dosyaları sakla;
yeniden üretmek için aşağıdaki araçları kullan.

## Kurgu

120 BPM'lik özgün müzik üzerinde her kesim vuruşa denk gelir: kanca → mekanikler → yükseliş (tek vuruşluk kesimler) → drop (ışık süpürmesi + darbe sesi) →
ara → ikinci drop → kapanış kartı. Efektler: vuruşa göre kamera yakınlaşması, kazanma anında ağır çekim + ışık patlaması + hafif sarsıntı, ışıma (bloom),
renk düzenleme, kinetik yazı (Roboto Black, neon parlama), kesimlerde ışık çakması. Oyun sesleri (döndürme, itme, kazanma) gerçek hamlelere senkron eklenir.

**30 sn:** CAN YOU SOLVE LEVEL 500? → ROTATE / REFLECT / SPLIT / MIX → BEND THE LIGHT → 500 MIND-BENDING LEVELS → 5 WORLDS → KEYS & DOORS →
PUSH THE BLOCKS → UNLOCK SKINS → EARN 3 STARS → DAILY PUZZLE → PLAY OFFLINE → THINK FIRST. THEN MOVE. → kapanış kartı (son 4 sn).

**60 sn:** aynı yapı, ek olarak GUIDE THE LIGHT TO EVERY TARGET, EVERY LEVEL A NEW PUZZLE, PRISMS, COLOR FILTERS, MAKE IT YOURS,
A NEW PUZZLE EVERY DAY, NO WIFI? NO PROBLEM., PLAN EVERY MOVE, EVERY MOVE COUNTS, FEWER MOVES / MORE STARS, OUTSMART EVERY PUZZLE,
BECOME A LIGHT MASTER, LEVEL 500 IS WAITING., JUST ONE MORE LEVEL → kapanış kartı (son 6 sn).

Kapanış kartı: amblem, PRISMWAY / IŞIK YOLU, "Guide the light, find the way.", **DOWNLOAD NOW** düğmesi, "Free to play · Google Play", Magic Lumos Software.

**Önemli:** Kapanışta "DOWNLOAD NOW" ve "Google Play" yazar. Videoları oyun Google Play'de yayına girmeden reklamda kullanma.
Oyunda isteğe bağlı uygulama içi satın alma (reklamsız sürüm, can doldurma) var; "Free to play" ifadesi buna uygundur
(Play sayfasında "Uygulama içi satın alma içerir" etiketi zaten görünür).

## Telif

- Müzik: `tools/magaza/reklam/music.py` ile tamamen sentezlendi (örnek/loop kullanılmadı), özgün; ticari kullanım engeli yok.
- Oyun sesleri: oyunun kendi sesleri (`app/src/main/res/raw`).
- Yazı tipi: Roboto (Apache 2.0).

## Yeniden üretme

```bash
cd isik-yolu
./gradlew :app:testDebugUnitTest --tests '*PromoCaptureTest.adClips' -PpromoDir=/tmp/kayit -PpromoLang=en -PpromoAd
python3 tools/magaza/reklam/music.py 30 /tmp/muzik/music30.wav
python3 tools/magaza/reklam/music.py 60 /tmp/muzik/music60.wav
AD_MUSIC_DIR=/tmp/muzik python3 tools/magaza/reklam/ad_video.py /tmp/kayit 30 v prismway_ad_30s_9x16.mp4   # v=9:16, s=1:1, h=16:9
```
Gerekenler: Python 3 (numpy, scipy, Pillow), ffmpeg (libx264, aac). Yazılar ve kurgu planı `ad_video.py` içindeki `plan30()` / `plan60()` fonksiyonlarındadır.
Belirli klipleri yeniden kaydetmek için `-PpromoOnly=ad_500,ad_300` kullanılabilir.
