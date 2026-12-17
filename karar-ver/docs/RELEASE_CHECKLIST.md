# Yayın kontrol listesi — 2.0.0 (versionCode 3)

Durum işaretleri: ✅ bu depoda doğrulandı · ⬜ yayın sahibi yapacak (kimlik bilgisi / cihaz / hukuk gerektirir)

## 1. Derleme ve otomatik kontroller
- ✅ `versionCode 3` / `versionName 2.0.0`
- ✅ `./gradlew :domain:test :app:testDebugUnitTest` → 121 test, 0 hata
- ✅ `./gradlew :app:lintRelease` → 0 hata; ✅ `:app:assembleRelease` (R8) başarılı
- ✅ `cd backend && npm ci && npm run build && npm test` → 99 test, 0 hata; ✅ `npm audit` → 0 açık
- ✅ Room 1→2→3 migration testleri; şema `app/schemas/.../3.json` commit'li
- ⬜ `keystore.properties` ile imzalı `:app:bundleRelease` (AAB); Play App Signing
- ⬜ Release derlemesinde `kararver.apiBaseUrl` ve `kararver.googleWebClientId` üretim değerleri ile
- ⬜ Release AAB'de `API_BASE_URL` `https://` ile başlıyor (açık metin trafik yok)

## 2. Backend dağıtımı (`backend/README.md`)
- ⬜ Yönetilen PostgreSQL 16 (disk şifreleme, PITR yedek, `sslmode=verify-full`), migration'lar çalıştırıldı
- ⬜ Gizli bilgiler gizli bilgi yöneticisinde: `JWT_SECRET`, `SUB_PEPPER`, `DATA_KEYS`, `METRICS_TOKEN`, `ANTHROPIC_API_KEY`, Play hizmet hesabı
- ⬜ TLS 1.2+ ters vekil, `TRUST_PROXY` doğru; `/healthz`, `/readyz` izleniyor; `/metrics` uyarıları kurulu
- ⬜ Docker imajı derlendi ve çalıştırıldı (bu ortamda Docker yoktu)
- ⬜ `MIN_SUPPORTED_VERSION_CODE=1`, `LATEST_VERSION_CODE=3`, `POLICY_VERSION=2026-12`
- ⬜ Özellik bayrakları: ilk gün `FEATURE_AI=false` ile başlayıp kademeli açma önerilir

## 3. Gerçek ortam uçtan uca testleri (sahte bağımlılıklarla test edildi; gerçekleri yapılmadı)
- ⬜ Google ile giriş: Web OAuth istemci kimliği + Android istemcisi (paket adı + imza SHA-1) Google Cloud'da tanımlı; giriş → `/v1/me`
- ⬜ Oturum: 15 dk sonra sessiz yenileme; başka cihazda çıkış; hesap silme sonrası eski belirteç 401
- ⬜ İki gerçek cihazda eşitleme: çevrimdışı düzenleme → çevrimiçi; aynı kaydı iki cihazda düzenleme → çakışma kopyası; silme/düzenleme
- ⬜ Play: lisans test hesabıyla satın alma, deneme, bekleyen ödeme, iptal, geri yükleme, iade, plan değişikliği; 3 gün içinde acknowledge doğrulandı
- ⬜ RTDN: Play Console test bildirimi 204; gerçek yenileme bildirimi yetkiyi güncelliyor
- ⬜ Anthropic: gerçek anahtarla 6 dilde her görev; yüksek riskli örnekler (sağlık/hukuk/finans/kendine zarar) güvenli yanıt veriyor; gecikme ve maliyet ölçüldü
- ⬜ Yük testi (eşzamanlı push, kota)

## 4. Gizlilik, hukuk ve politika
- ✅ Taslaklar: `PRIVACY_POLICY.md` (2026-12), `GUVENLIK_VE_GIZLILIK.md` (KVKK envanteri, silme prosedürü), `AI_GUVENLIK.md`
- ⬜ KVKK/GDPR danışmanı incelemesi; yurt dışı aktarım (Anthropic ABD, barındırma bölgesi) dayanağı; VERBİS gerekliliği
- ⬜ Anthropic veri saklama süresi güncel sözleşmeden politikaya yazıldı
- ⬜ Gizlilik politikası 6 dilde yayında (URL); web hesap silme sayfası yayında
- ⬜ Play Data safety formu `PLAY_STORE.md` “2.0.0” tablosuna göre güncellendi
- ⬜ AI içerik politikası: AI diyaloğuna uygunsuz yanıtı **bildirme** yolu eklenmeli (destek e-postası belirlenince) — açık iş
- ⬜ İçerik derecelendirme anketi yenilendi; hedef kitle 13+

## 5. Mağaza
- ✅ 6 dilde ad/kısa/tam açıklama, ekran görüntüsü yazıları, sürüm notu (`store/MAGAZA_METINLERI.md`, uzunluk denetimi geçti)
- ⬜ Çeviriler anadili konuşanlarca gözden geçirildi (uygulama metinleri + mağaza)
- ⬜ Her dil için gerçek cihaz ekran görüntüleri (taslaklar `ScreenshotTest` ile üretilebilir)
- ⬜ Abonelik ürünü, planlar, fiyatlar, ülkeler Play Console'da

## 6. Gerçek cihaz kontrolleri (en az 2 cihaz, Android 8 ve 14+)
- ⬜ Uçak modunda ve hesapsız tüm 1. ve 2. aşama özellikleri (regresyon)
- ⬜ Backend kapalıyken/erişilemezken uygulama donmuyor; hatalar yerel veriyi etkilemiyor
- ⬜ Android 13+ uygulama dili ayarı 6 dili listeliyor; Almanca + en büyük yazıda metin taşması yok; RTL dil seçiliyken düzen aynalı
- ⬜ TalkBack: hesap, Premium, AI diyaloğu, onay diyalogları okunuyor
- ⬜ Cihazdan cihaza aktarımda oturum taşınmıyor (yeni cihazda yeniden giriş)
- ⬜ Uygulama güncellemesi 1.1.0 → 2.0.0 gerçek verilerle (migration)

## 7. Yayın
- ⬜ Dahili test → kapalı test (lisans testçileri) → %10 aşamalı üretim → %100
- ⬜ İlk 48 saat: çökme oranı, 5xx, `refresh_token_reuse`, RTDN hataları, AI hata oranı izleniyor
