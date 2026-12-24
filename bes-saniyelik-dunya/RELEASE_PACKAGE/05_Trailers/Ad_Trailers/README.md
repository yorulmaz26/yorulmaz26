# Stopwatch Shuffle – Reklam Videoları (Ad Trailers)

| Dosya | Süre | Format | Kullanım |
|---|---|---|---|
| StopwatchShuffle_Ad_30s_16x9.mp4 | 30 sn | 1920x1080, 60 fps | YouTube, Google Ads (yatay), Play Store tanıtım videosu |
| StopwatchShuffle_Ad_60s_16x9.mp4 | 60 sn | 1920x1080, 60 fps | YouTube, uzun yatay reklam |
| StopwatchShuffle_Ad_30s_9x16.mp4 | 30 sn | 1080x1920, 60 fps | TikTok, Instagram Reels, YouTube Shorts, dikey reklam |
| StopwatchShuffle_Ad_60s_9x16.mp4 | 60 sn | 1080x1920, 60 fps | TikTok, Reels, Shorts (uzun dikey) |

- Dil: İngilizce. Görüntülerin hepsi oyunun gerçek oynanışıdır (İngilizce arayüz).
- Video: H.264 High, yuv420p, faststart. Ses: AAC 256 kbps 48 kHz, -14 LUFS (YouTube/TikTok/Meta normu).
- Müzik ve ses efektleri bu proje için sentezlendi (`tools/media/ad_music.py`), lisanslı örnek kullanılmadı.
- Metinlerdeki iddialar oyunla birebir: 500 bölüm, 10 dünya, 9 kural (Normal Dünya hariç), 20 kahraman, Sonsuz Mod, çevrimdışı oynanış.
- Açılış (ilk 3,75 sn): animasyonlu Magic Lumos Software stüdyo logosu (ışık süzülmesi, veri çizgileri), ardından animasyonlu oyun logosu.
- Bitiş kartı: oyun logosu, "A NEW WORLD EVERY 5 SECONDS", "PLAY FREE NOW", resmi "GET IT ON Google Play" rozeti, Magic Lumos Software ve Google marka uyarı satırı.
- Google Play rozeti play.google.com'daki resmi dosyadır (`tools/media/brand/google_play_badge_en.png`), değiştirilmeden yalnızca ölçeklendi.

## Yeniden üretmek
1. Oynanış kaydı (2560x1440, 60 fps):
   `./gradlew :desktop:run -Drecord=<klasör> -Dwin=2560x1440 -Dlang=en -DrecFps=60 -DrecEndlessSec=14 -DrecLevels=46,85,145,175,216,252,342,379,447,465,120,2`
2. Çekim listesi: `python3 tools/media/make_shots.py <klasör>` (oyuncunun yerini bulup yakınlaştırma odağını hesaplar; `manual` işaretli çekimler korunur).
3. Video: `python3 tools/media/ad_trailer.py <klasör> 30|60 h|v <çıktı.mp4> --fps 60`
