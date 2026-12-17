# V2 güvenlik ve gizlilik veri envanteri

Bu envanter KVKK, GDPR ve mağaza veri beyanları (Play Data safety, App Store
Privacy Nutrition Label) **hazırlığı** içindir. Hukuki uygunluk bir hukuk
uzmanınca doğrulanmamıştır; bu belge bunu iddia etmez. V1 envanteri
`docs/privacy-and-play-console.md` içindedir; aşağıdaki tablo V2 eklerini
kapsar.

| Veri | Nerede | Amaç | Varsayılan | Rıza / kontrol | Saklama ve silme |
|---|---|---|---|---|---|
| Dolap kayıtları (kıyafet, kombin, plan, giyilme, bakım, alışveriş, valiz, ilham, günlük, beden, görev, elden çıkarma, kapsül, öneri geri bildirimi) | Cihaz (Drift); onaylıysa Firestore `users/{uid}/…` | Uygulama işlevi, cihazlar arası yedek | Yalnız cihaz | `cloud_backup` rızası (Profil › Senkron); kapatınca yeni senkron durur, yerel veri silinmez | Yerel: Profil › Gizlilik › yerel veriyi sil. Bulut: hesap silme (`deleteAccount`) |
| Kıyafet / ilham / günlük fotoğrafları | Cihaz dosyası; onaylıysa Storage `users/{uid}/photos` | Görsel kayıt | Yalnız cihaz | Android Photo Picker (genel galeri izni yok); EXIF konum temizlenir | Kayıtla birlikte silinir; hesap silmede Storage öneki silinir |
| Beden ölçüleri | Cihaz; onaylıysa senkron | Beden rehberi | Boş (isteğe bağlı) | Kullanıcı girer, siler | Aynı |
| Renk analizi fotoğrafı | Yalnız bellek | Palet örnekleme | — | Kaydedilmez | Ekran kapanınca atılır |
| Analiz fotoğrafı (alışveriş) | Geçici dosya | Renk önerisi | — | Kullanıcı doğrular | Ekran kapanınca silinir |
| Öneri öğrenme verisi | Cihaz `suggestion_feedbacks` | Kişiselleştirme | Açık, kapatılabilir | Stil profili › öğrenme; kapalıyken kayıt yapılmaz | "Profili sıfırla" tümünü siler |
| AI sohbet isteği | Sunucuya: metin + kıyafet kimliği/kategori/renk/mevsim/desen/malzeme (fotoğraf, not, fiyat yok) | Stil sohbeti | Kapalı | Ayrı `ai` rızası; geri alınınca yeni istek yok | Sohbet geçmişi cihazda, silinebilir; sağlayıcı saklama şartları `docs/v2-backend.md` |
| Ses kaydı | Cihazın konuşma tanıyıcısı | Sesli istek | Kapalı | Mikrofon izni yalnız düğmeye basınca; metin göndermeden önce gösterilir | Ses uygulamada saklanmaz |
| Sanal deneme fotoğrafı | Storage `users/{uid}/tryon/{job}` | Görsel simülasyon | Kapalı (sağlayıcı yok) | Ayrı `try_on` rızası; yalnız kendi fotoğrafın; çocuk profilinde kapalı | Sonuç `TRYON_RETENTION_DAYS` sonra silinir; kullanıcı istediği an siler |
| Konum | — | Hava | Kullanılmıyor (hava elle girilir) | Sunucu hava aracı açılırsa yaklaşık konum (0,1°) | Önbellek 3 saat |
| Aile / çift üyeliği | Firestore `families/{fid}` | Paylaşım | Yok | Davet (7 gün, yalnız hash saklanır); çift kombini için iki yetişkinin onayı | Ayrılma/çıkarılma paylaşılan öğeleri siler |
| Anket oyları | Firestore `polls/{id}/votes/{uid}` | Oylama | Yok | Davetli; anonim ankette sahip tek tek oyları göremez | Anket silinince; hesap silmede |
| Abonelik | Firestore `users/{uid}/entitlements`, `purchaseTokens/{sha256}` | Premium hakkı, kötüye kullanım önleme | — | Satın alma | Hesap silmede bağlantı silinir; mağaza kayıtları Google/Apple sorumluluğunda |
| Kota kullanımı | Firestore `users/{uid}/usage` | Maliyet kontrolü | — | — | Hesap silmede |
| Rıza kayıtları | Cihaz `consent_records` + `users/{uid}.consents` | Denetim izi | — | Her değişiklik yeni kayıt | Hesap / yerel veri silmede |

## Güvenlik kontrolleri

- **Kurallar:** Firestore ve Storage kuralları varsayılan olarak her şeyi kapatır (deny-by-default). Başka kullanıcının dolabına erişim, hak ve kota yazımı, tek oyun değiştirilmesi ve silinen kaydın geri getirilmesi engellenir. Bunlar 28 emülatör testiyle doğrulanır.
- **Anahtarlar:** API anahtarları yalnız sunucuda (Secret Manager) tutulur ve istemciye gömülmez. App Check zorunludur.
- **Loglar:** Üretim loglarında içerik yer almaz (istemci `debugPrint` kapalı, sunucu yalnız kimlik ve kod loglar).
- **AI yanıtı:** Model yanıtı şemayla doğrulanır. Sahibine ait olmayan kıyafet kimlikleri hem sunucuda hem istemcide atılır. Dolap metni talimat olarak işlenmez.
- **Ortamlar:** Geliştirme/test ortamı ayrıdır (`env/*.example.json`, `demo-*` emülatör projesi).

## Mağaza beyanı için özet

- **Toplanan (isteğe bağlı, hesaplı ve onaylı):** fotoğraflar, uygulama içi içerik, satın alma geçmişi, kullanıcı kimliği (Auth).
- **Paylaşılan:** AI sağlayıcısı (yalnız `ai` rızasıyla, en az alan). Reklam veya analitik SDK'sı yoktur.
- **Silme:** Uygulama içinden hesap ve veri silme yapılabilir. Destek akışı `docs/v1-acceptance.md` ve Profil › Destek'te tanımlıdır.
