# Gizlilik, veri envanteri ve Play Console kontrol listesi (V1)

> Bu belge teknik veri envanteridir; **hukuki uygunluk doğrulaması değildir**. KVKK ve hedef pazarların (GDPR vb.) gereklilikleri hukuk danışmanıyla teyit edilmelidir.

## İlkeler (V1'de uygulanan)

- En az veri: hesap için yalnızca e-posta/Google kimliği; geri kalan her şey cihazda.
- Konum, beden ve fotoğraf isteğe bağlıdır. Fotoğrafların EXIF bilgisi (GPS dahil) kayıt sırasında silinir.
- Galeri erişimi istenmez: Android Photo Picker kullanılır (yalnızca seçilen fotoğraf). Kamera, sistem kamera uygulamasıyla açılır.
- Bildirim izni yalnızca kullanıcı plan hatırlatmasını açtığında istenir; izinsiz bildirim gönderilmez.
- Kullanıcı fotoğrafları ve dolap içeriği hiçbir AI servisine veya analitiğe gönderilmez. Cihaz içi analiz (ML Kit görüntü etiketleme/konu ayırma) cihazda çalışır. Bulut ve AI izinleri V2'de **ayrı ayrı** onaylanacaktır.
- Analitik, reklam ve üçüncü taraf izleme SDK'sı yoktur. Uygulama ücretsizdir, reklam yoktur.
- Üretim derlemesinde hassas içerik loglanmaz (`debugPrint` kapatılır; e-posta/parola loglanmaz).
- Android otomatik yedekleme ve cihazlar arası aktarım dolap verisini içermez (`data_extraction_rules.xml`).

## Veri envanteri

| Veri | Nerede | Amaç | Zorunlu mu | Paylaşım | Silme |
|---|---|---|---|---|---|
| E-posta, Firebase UID, Google hesap kimliği | Firebase Authentication (bulut) | Hesap ve oturum | Hayır (misafir modu var) | Yok | Profil › Hesap › Hesabı sil |
| Görünen ad (isteğe bağlı) | Firebase Authentication | Selamlama | Hayır | Yok | Hesap silme |
| Kıyafet kayıtları, kombinler, planlar, giyilme, alışveriş listesi, bakım günlüğü | Cihaz (SQLite) | Uygulama işlevi | — | Yok | Profil › Gizlilik › Yerel veriyi sil |
| Kıyafet fotoğrafları | Cihaz (uygulama özel dizini), EXIF silinmiş | Uygulama işlevi | Hayır (görselsiz kayıt) | Yok | Kıyafeti sil / yerel veriyi sil |
| Beden, stil, cinsiyet tercihi, favori renkler | Cihaz | Kişiselleştirme | Hayır | Yok | Yerel veriyi sil |
| Dil, tema, onboarding durumu, Yakında ilgi kayıtları | Cihaz (SharedPreferences) | Ayarlar | — | Yok | Yerel veriyi sil / uygulamayı kaldır |

Dışa aktarma: Profil › Gizlilik › Verilerimi dışa aktar (JSON; fotoğraflar isteğe bağlı).

Misafir → hesap aktarımı: kullanıcının onayıyla cihazdaki misafir kayıtları hesabın sahiplik kimliğine taşınır; aynı fotoğraf (içerik özeti) ve kıyafet iki kez oluşturulmaz. Çıkışta dolap cihazda hesaba bağlı kalır ve başka hesapla görünmez; kullanıcı çıkışta silmeyi seçebilir.

## Play Console — Veri güvenliği formu taslağı

| Soru | Yanıt (V1) |
|---|---|
| Uygulama kullanıcı verisi topluyor veya paylaşıyor mu? | **Evet, topluyor** (hesap açan kullanıcıların e-posta adresi ve kullanıcı kimliği). Paylaşım: **Hayır**. |
| Toplanan veri türleri | Kişisel bilgiler › E-posta adresi; Kişisel bilgiler › Kullanıcı kimlikleri. |
| Amaç | Hesap yönetimi. (Uygulama işlevselliği) |
| İsteğe bağlı mı? | Evet — uygulama hesap olmadan (misafir) kullanılabilir. |
| Aktarımda şifreleniyor mu? | Evet (Firebase, TLS). |
| Silme talebi | Evet — uygulama içinden ve web bağlantısından. |
| Fotoğraflar | Cihazda işlenir ve saklanır, geliştiriciye iletilmez → Play tanımına göre "toplanmaz". |
| Konum | Toplanmaz (EXIF konumu silinir). |
| Uygulama etkinliği/analitik/reklam kimliği | Toplanmaz. |

## Play Console kontrol listesi

- [ ] Uygulama kimliği `com.magiclumos.dolabimda_ne_var` (kalıcı); Play App Signing etkin, yükleme anahtarı güvenli yerde.
- [ ] Hedef API seviyesi: 36 (Flutter varsayılanı); minSdk 24.
- [ ] Gizlilik politikası URL'si (`PRIVACY_URL`) — yayınlanmış, uygulama içi gizlilik metniyle tutarlı.
- [ ] **Hesap silme**: uygulama içi yol (Profil › Hesap › Hesabı sil) + web üzerinden silme talebi bağlantısı (ör. destek formu/e-posta) Play Console › Uygulama içeriği › Veri silme bölümüne girilir.
- [ ] Veri güvenliği formu yukarıdaki tabloya göre dolduruldu.
- [ ] İzin beyanları: POST_NOTIFICATIONS (kullanıcı açtığında), RECEIVE_BOOT_COMPLETED (hatırlatmaları yeniden kurma). Fotoğraf/medya izni yok (Photo Picker) → "Fotoğraf ve video izinleri" beyanı gerekmez.
- [ ] İçerik derecelendirme anketi (kullanıcılar arası etkileşim V1'de yok; Stil Dünyası V2'de UGC ile birlikte yeniden doldurulacak).
- [ ] Hedef kitle: 13+ önerilir (V2 sosyal özellikler için yaş kontrolü planlı).
- [ ] Reklam içermez: "Hayır".
- [ ] Mağaza metinleri ve ekran görüntüleri altı dilde — [`store-listing.md`](store-listing.md).
- [ ] Ücretsiz; uygulama içi satın alma yok (Premium V2).
- [ ] Kapalı test kanalı → üretim.

## iOS (V1 mimari uyumlu, mağaza yayını opsiyonel)

- `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription` Türkçe açıklamalar Info.plist'te (diğer diller için `InfoPlist.strings` eklenecek).
- Uygulama içi hesap silme (App Store gereği) mevcut.
- App Privacy: "Contact Info › Email" ve "Identifiers › User ID" — App Functionality, kullanıcıya bağlı, izleme yok.
