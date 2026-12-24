# Planet Gap — reklam fragmanı kaynakları (İngilizce, 30/60 sn, 9:16 + 16:9)

1. **Ham oynanış klipleri** (Robolectric, oyunun kendi çizimi, 1440x2560, 60 fps, otomatik pilot):
   `harness/PromoShots.kt` ve güncellenmiş `harness/Scenes.kt` dosyalarını, diğer harness dosyalarıyla
   (`../../Source_Files/harness/Studio.kt, Media.kt, Pilot.kt, Brand.kt`) birlikte `app/src/test/java/` altına kopyalayın:
   `PROMO_DIR=/klasör SHOTS_DIR=x ROBOLECTRIC_DEPS=/android-all-klasörü ./gradlew :app:testDebugUnitTest --tests PromoShots --rerun`
2. **Müzik** (özgün, kodla sentezlenir, 128 BPM): `python3 music.py 30 music30.wav m30.json` (60 için de aynı).
3. **Kurgu**: `python3 edit.py 30 9x16 <klip_klasörü> <çıkış_tabanı>` (16x9 ve 60 için de aynı). Google Play rozeti `../dl/gp_badge_en.png`.
4. **Ses miksajı + birleştirme** (-14 LUFS): `python3 mix.py music30.wav <çıkış_tabanı> PlanetGap_Trailer_EN_30s_9x16.mp4`

Gereken Python paketleri: numpy, scipy, opencv-python-headless, pillow. Yazı tipi: Inter Display.
