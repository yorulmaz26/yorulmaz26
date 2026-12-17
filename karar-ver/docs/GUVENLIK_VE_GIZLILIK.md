# Karar Ver 2.0 — Güvenlik, gizlilik, veri akışı ve KVKK

> Hukuki not: Bu belge teknik bir envanter ve **taslaktır**; aydınlatma metni ve VERBİS gerekliliği yayından önce
> bir KVKK/GDPR danışmanınca gözden geçirilmelidir. Veri sorumlusu: Magic Lumos Software ([adres], [e-posta]).

## 1. Veri akışı
```
             (her zaman, yalnız cihaz)              (yalnızca açık onayla, TLS)
Kullanıcı ─▶ Room DB + DataStore ──────────────▶ [hesap] ─▶ /v1/sync  ─▶ PostgreSQL (AES-256-GCM)
                 │                                         ─▶ /v1/ai    ─▶ Anthropic API (kaydedilmez)
                 │                                         ─▶ /v1/billing ─▶ Google Play Developer API
                 │                                  [onay] ─▶ /v1/telemetry ─▶ günlük toplam sayaç
                 └─ Android paylaşımı (kullanıcı başlatır, önizlemeli, notlar varsayılan hariç)
```
- **Misafir (hesapsız)**: hiçbir sunucuya veri gitmez. Backend yapılandırılmamış derlemede ağ isteği hiç yapılmaz.
- **Hesap**: Google ile giriş. Sunucu yalnızca Google `sub` değerinin HMAC-SHA-256 özetini ve rastgele bir kullanıcı UUID'si tutar;
  **e-posta, ad, fotoğraf okunmaz/saklanmaz**.
- **Bulut yedekleme** (`cloudSync` onayı): karar ve şablon içeriği (başlık, seçenekler, ölçütler, puanlar, notlar, sonuçlar)
  sunucuda AES-256-GCM ile şifreli saklanır (AAD = kullanıcı|koleksiyon|kimlik|sürüm; anahtarlar döndürülebilir).
- **AI** (`ai` onayı + Premium + her istekte kullanıcı onayı): yalnızca önizlemede gösterilen alanlar (başlık, seçenekler, ölçütler;
  not yalnızca kullanıcı “Notumu da gönder”i açarsa) Anthropic'e iletilir. Sunucu AI içeriğini **saklamaz ve loglamaz**;
  yalnızca kota sayacı (kullanıcı başına dakika/gün, 2 gün tutulur).
- **Ödeme**: satın alma belirtecinin özeti, ürün, durum ve bitiş tarihi. Kart/ödeme bilgisi Google Play'dedir, bize gelmez.
- **Anonim istatistik** (`analytics` onayı, varsayılan kapalı): izin listeli olay adları ve sabit değerli özellikler
  (ör. `decision_saved{type: COMPARE}`). Başlık/seçenek/not **asla**. Sunucu installId saklamaz, yalnızca günlük toplam tutar.
  Onay kapatılınca cihazdaki rastgele installId silinir.
- **Çökme raporu** (aynı onay): yalnızca istisna sınıf adı + sınıf/metot adlarından SHA-256 özeti; mesaj, satır, kullanıcı içeriği yok.

## 2. KVKK kişisel veri envanteri
| Veri kategorisi | Örnek alanlar | Amaç | Hukuki sebep (KVKK m.5/6) | Konum | Saklama | Aktarım |
|---|---|---|---|---|---|---|
| Kimlik (takma adlı) | kullanıcı UUID, Google `sub` HMAC özeti | hesap, eşitleme | sözleşmenin ifası (m.5/2-c) | Backend DB | hesap silinene dek | — |
| İşlem güvenliği | yenileme belirteci özeti, oturum zamanları, güvenlik olayı türü, IP HMAC özeti | kötüye kullanımı önleme | meşru menfaat (m.5/2-f) | Backend DB | belirteç 30 gün; olay 365 gün; hesap silinince IP özeti temizlenir | — |
| Kullanıcı içeriği | karar/şablon içeriği, notlar | bulut yedekleme | **açık rıza** (m.5/1) | Backend DB (şifreli) | onay geri alınana / hesap silinene dek; mezar taşı 90 gün | Yurt dışı barındırma ise m.9 kapsamında açık rıza/taahhüt |
| Kullanıcı içeriği (geçici) | AI için gönderilen alanlar | öneri üretimi | **açık rıza** (m.5/1) | Saklanmaz (bellekte işlenir) | 0 | **Anthropic (ABD)** — m.9 yurt dışı aktarım: açık rıza metninde belirtilir |
| Müşteri işlem | satın alma belirteci özeti, ürün, durum, bitiş | yetkilendirme | sözleşmenin ifası | Backend DB | hesap silinene dek | Google (doğrulama) |
| Onay kayıtları | onay değeri, politika sürümü, zaman | ispat yükümlülüğü | hukuki yükümlülük (m.5/2-ç) | Backend DB | hesap silinene dek | — |
| Anonim istatistik | günlük olay sayıları | ürün iyileştirme | açık rıza | Backend DB | toplu, kişiyle ilişkilendirilemez | — |
| Cihaz verisi | tüm kararlar, ayarlar | uygulamanın çalışması | — (cihazda kalır) | Telefon | kullanıcı silene dek | — |

Özel nitelikli kişisel veri (sağlık vb.) **istenmez**; AI önizleme metni kullanıcıyı bu tür bilgileri yazmamaya yönlendirir.
Kullanıcı yine de yazarsa, yalnızca açık rıza ile ve yalnızca kendi seçtiği akışta işlenir.

## 3. İlgili kişi hakları (KVKK m.11) ve uygulamadaki karşılıkları
| Hak | Nasıl |
|---|---|
| Bilgi talep / erişim | Hesap › “Sunucudaki verilerimi indir (JSON)” → `GET /v1/me/export` |
| Düzeltme | Kararlar uygulamada düzenlenir; eşitleme sunucuyu günceller |
| Silme | Hesap › “Hesabımı sil” (aşağıdaki prosedür); bulut onayını kapatmak tüm bulut verisini siler |
| Rızayı geri alma | Hesap ekranındaki anahtarlar; Ayarlar › anonim istatistik |
| İtiraz/şikâyet | [e-posta]; Kişisel Verileri Koruma Kurumu'na başvuru hakkı |

## 4. Kalıcı silme prosedürü
**Kullanıcı tarafından (uygulama içi):** Hesap › Hesabımı sil › onay diyaloğu → `DELETE /v1/me`.
1. Sunucu tek veritabanı işleminde kullanıcı satırını ve bağlı tüm satırları siler (oturumlar, onaylar, onay geçmişi,
   senkron belgeleri, satın alma bağlantıları, AI sayaçları — `ON DELETE CASCADE`).
2. Güvenlik olaylarında `user_id` NULL yapılır, IP özetleri temizlenir; kimlik içermeyen `account_deleted` olayı yazılır.
3. Mevcut erişim belirteçleri hemen geçersizdir (her istekte kullanıcı varlığı denetlenir).
4. Cihazda: oturum silinir, senkron meta verisi sıfırlanır; **yerel kararlar cihazda kalır** (kullanıcı ayrıca Ayarlar ›
   “Tüm verilerimi sil” ile silebilir).
5. Google Play aboneliği otomatik iptal **edilmez** — uygulama silme diyaloğu kullanıcıyı Play abonelik yönetimine yönlendirir.

**Destek kanalıyla (uygulamaya erişimi olmayan kullanıcı):** kimlik doğrulama için kullanıcıdan uygulamadaki kullanıcı
kimliğini (Hesap ekranında görünür) ve giriş yaptığı Google hesabıyla e-posta göndermesi istenir; operatör
`DELETE /v1/me` ile aynı SQL işlemini çalıştıran yönetici betiğini kullanır. 30 gün içinde yanıt verilir (KVKK m.13).

**Yedekler:** Veritabanı yedekleri en fazla [7–35] gün tutulur; silinen veriler bu süre sonunda yedeklerden de kalkar.
Yedekten geri dönüş gerekirse silme günlüğü yeniden uygulanır.

**Play Console “Veri silme” URL'si:** bu prosedürü anlatan herkese açık sayfa (zorunlu).

## 5. Güvenlik kontrolleri
| Alan | Önlem |
|---|---|
| Aktarım | Yalnız HTTPS (TLS 1.2+ ters vekilde), HSTS; Android'de açık metin trafiğe izin yok (varsayılan, API 28+) |
| Kimlik doğrulama | Google ID token (aud/iss/exp doğrulama, nonce), 15 dk HS256 JWT, 30 gün döndürülen tek kullanımlık yenileme belirteci; yeniden kullanımda tüm aile iptal |
| Yetkilendirme | Her uçta `user_id` belirteçten alınır; başka kullanıcının verisine erişim yolu yok; Premium yetkisi yalnızca sunucuda (Play doğrulaması) |
| Depolama | Sunucu: AES-256-GCM içerik şifreleme + yönetilen DB'nin disk şifrelemesi; özetlenmiş tanımlayıcılar. Cihaz: oturum AndroidKeyStore ile şifreli, yedeğe/aktarıma dahil değil |
| Hız sınırı / kota | IP başına 120/dk, auth 20/dk; AI 5/dk, 50/gün |
| Girdi doğrulama | zod şemaları; gövde/yük boyut sınırları; telemetri izin listesi |
| Güvenli loglama | Gövde/başlık/sorgu loglanmaz; pino redaksiyonu; istemcide gövde loglanmaz, çökme raporu içeriksiz |
| Güvenlik olayları | `refresh_token_reuse`, `rtdn_auth_failed`, `purchase_token_conflict`, `account_deleted` vb. + metrik uyarıları |
| Gizli anahtarlar | Uygulamada anahtar yok; sunucuda gizli bilgi yöneticisi; `.env`, `google-services.json`, keystore git dışı |
| Yapay zekâ | Prompt injection'a karşı kullanıcı verisi etiket içinde veri olarak işaretlenir; yapılandırılmış çıktı; yüksek riskli konularda öneri yerine profesyonele sorulacak sorular |
| Bağımlılıklar | Backend `npm audit`: 0 açık (2026-12-17). Android: lint `GradleDependency`/`NewerVersionAvailable` uyarıları izlenir; bilinen açık yok |

## 6. Güvenlik incelemesi (3. aşama) — bulgular
| # | Bulgu | Durum |
|---|---|---|
| 1 | Silinmiş kaydın kendi eski sürümüyle “uzakta düzenlenmiş” sanılıp geri gelmesi (veri bütünlüğü) | **Düzeltildi** (`SyncEngine`, `plainDeletePropagates` testi) |
| 2 | Sunucu sync sayfalamasında imlecin metin olarak sıralanması | **Düzeltildi** (backend testi) |
| 3 | Çakışmada sunucu belgesi yoksa (`server: null`) istemci çökebilirdi | **Düzeltildi** (`serverLostDocumentIsRepushedWithoutDataLoss`) |
| 4 | Oturum DataStore'unun cihaz aktarımıyla yeni cihaza taşınması | **Düzeltildi** (`data_extraction_rules.xml` hariç tutma) |
| 5 | CSV dışa aktarımında formül enjeksiyonu | **Önlendi** (`=,+,-,@` ile başlayan hücreler kaçışlanır) |
| 6 | Hız sınırı sayaçları süreç içi; çok kopyada sınır gevşer | Kabul edildi — ölçeklenince Redis deposu (backend README) |
| 7 | Sertifika sabitleme (pinning) yok | Kabul edildi — sertifika döndürme riski; Play Integrity ileride değerlendirilebilir |
| 8 | Gerçek Google/Play/Anthropic/Pub/Sub kimlik bilgileriyle uçtan uca test yapılmadı | **Açık** — yayın öncesi kontrol listesinde |
