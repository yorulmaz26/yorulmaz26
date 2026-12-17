# Tehdit modeli (STRIDE) — 3. aşama (2.0.0)

Varlıklar: günlük metinleri, medya, kapsül mesajları, satın alma token'ları, AI sağlayıcı anahtarı, Play servis hesabı.
Güven sınırları: cihaz ↔ Firebase (TLS), Functions ↔ Claude/Play API, Play ↔ RTDN (Pub/Sub).

"Doğrulama" sütunu yalnızca bu depoda gerçekten var olan testleri gösterir. Gerçek Firebase/Play/Claude üzerinde
uçtan uca doğrulama henüz yapılmadı (bkz. KNOWN_LIMITATIONS.md).

| # | Tehdit | Senaryo | Önlem (uygulanan) | Doğrulama |
|---|---|---|---|---|
| S1 | Kimlik sahteciliği | Sahte ID token ile çağrı | Firebase Auth ID token'ı callable fonksiyonlarda ve kurallarda doğrulanır. App Check (Play Integrity) istemcide kurulu; sunucuda zorunluluk `APP_CHECK_ENFORCE=true` ile açılır | `rules.test.ts` kimliksiz erişim reddi |
| S2 | Oturum çalma | Çalınan cihazda açık oturum | Uygulama kilidi tüm ekranları (bulut dahil) korur; "Çıkış yap" yerel senkron durumunu ve Premium önbelleğini temizler; hesap silme son 5 dk içinde yeniden giriş ister (`requireRecentLogin`); Auth kullanıcısı silinince yenileme token'ları geçersiz olur | `PremiumManagerTest.signOut_clearsCachedPremium`, `misc.test.ts` (requireRecentLogin) |
| T1 | Veri kurcalama / IDOR | `users/{baskaUid}/entries` okuma/yazma | Kurallar: `request.auth.uid == uid`; alan şeması, boyut sınırı, `rev` tam +1, `serverUpdatedAt == request.time`; fiziksel silme yasak (tombstone) | `rules.test.ts` IDOR + şema senaryoları |
| T2 | Yetki yükseltme | İstemcinin `entitlement`'a `premium:true` yazması | `private/*` istemciye salt-okunur; yalnızca Admin SDK yazar. İstemci Premium'u yalnızca sunucu yanıtından uygular | kural testi; `PremiumManagerTest` (sunucu doğrulaması olmadan Premium yok) |
| T3 | Satın alma tekrar kullanımı | Aynı token ile ikinci hesapta Premium | `purchaseTokens/{sha256(token)}` tek hesaba bağlar (işlem içinde); `obfuscatedAccountId = sha256("bno:"+uid)` hem istemcide hem sunucuda karşılaştırılır; `linkedPurchaseToken` zinciri izlenir | `billing.test.ts`; `PremiumManagerTest.accountId_matchesBackendHash`, `purchaseOfOtherAccount_isNotVerifiedHere` |
| T4 | Sahte satın alma | İstemci "satın aldım" der | Premium yalnızca Play Developer API (subscriptionsv2) doğrulamasından sonra; acknowledge sunucuda; bekleyen ödeme yetki vermez | `billing.test.ts`; `PremiumManagerTest.pendingPurchase_grantsNothing` |
| T5 | İade sonrası kullanım | İade/iptal sonrası Premium sürer | RTDN `voided` → yetki geri alınır; açılışta yetki tazelenir; çevrimdışı önbellek Premium değilse silinir | `billing.test.ts` (RTDN), `PremiumManagerTest.refundOrExpiry_…` |
| R1 | İnkâr | "Hesabımı silmedim" | Silme, içerik içermeyen yapılandırılmış logla (uid karması + zaman) Cloud Logging'e yazılır | kod incelemesi (`account.ts`) |
| I1 | Bilgi sızıntısı (log) | Günlük metninin/URL'nin loglanması | Functions'ta `safeLog` yalnızca izinli anahtarları yazar (uid karması, görev, sayı, süre); AI istek/yanıt gövdesi loglanmaz. Android'de içerik loglanmaz | `misc.test.ts` (safeLog) |
| I2 | Medya URL'si sızıntısı | Kalıcı indirme URL'si paylaşımı | `getDownloadUrl` kullanılmaz; kimlikli SDK indirmesi; kurallar sahip kontrolü | kural testi |
| I3 | AI'ya izinsiz veri | Onaysız içerik gönderimi | Veri türü başına ayrı onay (başlık/metin/ruh hâli); onaysız alan isteğe hiç girmez; medya hiç gönderilmez; sunucu `consentVersion` ister | `AiAssistantTest.prepare_sendsOnlyConsentedFields`, `summary_withoutConsent_neverCallsServer`; `ai.test.ts` |
| I4 | AI uydurması | Olmayan kayıt/tarih | Yapılandırılmış çıktı; her öğe kaynak kimliği içermeli, bilinmeyen kimlikli veya kaynaksız öğe hem sunucuda hem istemcide atılır; "AI tarafından oluşturuldu" etiketi; otomatik kayıt yok; veri yoksa üretim yok | `ai.test.ts` (groundItems), `AiAssistantTest.parse_dropsUngrounded…`, `summary_emptyPeriod_noGeneration` |
| I5 | Telemetriyle içerik sızıntısı | Analitik olayına metin girmesi | Telemetri varsayılan kapalı; olaylar sabit tipli; parametre değerleri izin listesinde; AD_ID ve reklam atfı izinleri kaldırıldı | `TelemetryTest` |
| D1 | Hizmet engelleme / maliyet | AI çağrı yağmuru | Aylık 60 istek kotası (işlem içinde, başarısızlıkta iade), istek başına 200 kayıt / 120 000 karakter, 60 sn sunucu zaman aşımı, `maxInstances: 10`, istemci önbelleği | `ai.test.ts` (kota, iade, zaman aşımı) |
| D2 | Depolama kötüye kullanımı | Dev dosya / yanlış tür | Storage kuralı: ad UUID + uzantı, içerik türü (image/video/audio), ≤ 50 MB (video ≤ 500 MB), kota (ücretsiz 1 GB / Premium 50 GB) | kural testi |
| E1 | Anahtar sızıntısı | APK'dan AI anahtarı çıkarma | Anahtar yalnızca Secret Manager'da (`ANTHROPIC_API_KEY`); APK'da yok | CI'da kaynak taraması önerilir (henüz eklenmedi) |

## Kalan riskler (açıkça kabul edilen)

- Uçtan uca şifreleme yok: Firebase'de Google yönetimli şifreleme kullanılır; servis işletmecisi teknik olarak veriye erişebilir
  (IAM ve denetim loglarıyla sınırlanır). Gizlilik politikasında yazılıdır.
- Storage kullanım sayacı tetikleyicilerle güncellenir, işlem içi değildir; kısa süreli kota aşımı mümkündür.
- Google girişinde nonce kullanılmıyor: Firebase, Google ID token'ında nonce doğrulaması yapmadığından eklemek gerçek koruma sağlamaz.
- İptal edilen bir AI isteği sunucuda başlamışsa kotadan düşebilir.
- KVKK m.9 (yurt dışına aktarım) ve GDPR açısından metinler taslaktır; hukuki uygunluk için uzman incelemesi gerekir — garanti verilmez.
