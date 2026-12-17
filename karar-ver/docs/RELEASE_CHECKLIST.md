# İlk yayın öncesi kontrol listesi

## Derleme
- [ ] `versionCode` / `versionName` güncel (1 / 1.0.0)
- [ ] `keystore.properties` ile release imzası; anahtar güvenli yedeklendi; Play App Signing etkin
- [ ] `./gradlew :domain:test :app:testDebugUnitTest :app:lintRelease :app:bundleRelease` başarılı
- [ ] R8 küçültmeli release APK/AAB cihazda açılıyor, tüm akışlar çalışıyor

## Gerçek cihaz (en az 2 cihaz: küçük ekran + büyük ekran)
- [ ] Uçak modunda tüm özellikler çalışıyor
- [ ] Onboarding → üç yöntem; “Tanıtımı yeniden göster”
- [ ] Hızlı Seçim: ekle/çoklu ekle/düzenle/sil/sırala, yinelenen uyarısı, çark ve animasyonsuz seçim, kaydet
- [ ] Evet/Hayır: sor, bir kez daha sor, kaydet
- [ ] Karşılaştırma: eksik puan uyarısı, beraberlik, döküm, nihai karar + not, düzenle
- [ ] Geçmiş: filtre, detay, başlık/not düzenleme, onaylı silme, boş durum
- [ ] Ayarlar: tema, titreşim, ses, animasyon azaltma, tüm verileri sil
- [ ] Uygulamayı kapatıp açınca kayıtlar korunuyor
- [ ] Ekran döndürme sırasında girdiler korunuyor

## Erişilebilirlik
- [ ] TalkBack ile tüm ekranlar gezilebiliyor; simge düğmeleri okunuyor; sonuçlar duyuruluyor
- [ ] Yazı boyutu en büyük + ekran boyutu en büyük: metinler kırpılmıyor
- [ ] Koyu ve açık temada kontrast yeterli (Accessibility Scanner)

## Mağaza
- [ ] Mağaza metinleri, ikon 512, öne çıkan görsel, ekran görüntüleri (`docs/PLAY_STORE.md`)
- [ ] Gizlilik politikası URL'si yayında
- [ ] Veri güvenliği formu: veri toplanmıyor
- [ ] İçerik derecelendirme anketi
- [ ] Dahili test kanalı → kapalı test → üretim
