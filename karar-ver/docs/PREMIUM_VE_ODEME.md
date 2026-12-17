# Premium yetki matrisi ve faturalandırma test raporu

## Ürün
| Alan | Değer |
|---|---|
| Ürün kimliği | `karar_ver_premium` (abonelik) |
| Temel planlar | `monthly`, `yearly` (fiyat, deneme ve giriş indirimi **Play Console'da** tanımlanır; uygulamada sabit fiyat yok) |
| Kütüphane | Google Play Billing `billing-ktx` 9.2.1 (bekleyen satın alma + ön ödemeli plan, otomatik yeniden bağlanma) |
| Yetki kaynağı | **Yalnızca sunucu**: `POST /v1/billing/verify` → Play Developer API `subscriptionsv2.get` + `acknowledge`; RTDN ile güncellenir |

## Yetki matrisi (ücretsiz özellikler kısıtlanmadı)
| Özellik | Misafir | Ücretsiz hesap | Premium |
|---|---|---|---|
| Hızlı Seçim, Evet/Hayır, Karşılaştırma (gruplar, grafik, tablo, duyarlılık), Artı/Eksi | ✅ | ✅ | ✅ |
| Geçmiş, filtre, istatistik, karar günlüğü, hatırlatmalar, paylaşım | ✅ | ✅ | ✅ |
| Hazır şablonlar ve mevcut kendi şablonları (kullanma, düzenleme, silme) | ✅ sınırsız¹ | ✅ | ✅ |
| Yeni kendi şablonu oluşturma | ✅ sınırsız¹ | 10 adede kadar | `unlimited_templates` sınırsız |
| Klasik, Okyanus, Gün batımı, Yüksek kontrast çark renkleri | ✅ | ✅ | ✅ |
| Orman, Lavanta çark renkleri | — | — | `extra_themes` |
| Elle bulut yedekleme/eşitleme (“Şimdi eşitle”) | — | ✅ (onayla) | ✅ |
| Otomatik arka plan eşitleme (6 saatte bir) | — | — | `advanced_sync` |
| Geçmişi CSV dışa aktarma | — | — | `advanced_export` |
| AI yardımcısı (seçenek, artı/eksi, ölçüt fikirleri, özet) | — | — | `ai_assist` (+ AI onayı) |
| Sunucu verisini JSON indirme, hesap silme (KVKK hakları) | — | ✅ | ✅ |

¹ Backend yapılandırılmamış (Premium satın alınamayan) derlemelerde şablon sınırı uygulanmaz.
Abonelik sona ererse: mevcut şablonlar kalır; seçili premium çark rengi tercih olarak saklanır ama klasik renkle gösterilir;
bulut verisi silinmez, yalnızca otomatik eşitleme durur.

## Durumlar ve kullanıcıya gösterilenler
| Sunucu durumu | Premium? | Ekran mesajı |
|---|---|---|
| `active` | ✅ | “Premium etkin · yenileme/bitiş: tarih” |
| `canceled` (süre bitmedi) | ✅ bitişe dek | “Abonelik iptal edildi · tarihine kadar Premium” |
| `grace` | ✅ | “Ödeme alınamadı; ödeme yöntemini güncelle” |
| `on_hold` / `paused` | ❌ | “Ödeme alınamadığı için askıda” |
| `pending` | ❌ | “Ödemen beklemede; tamamlanınca otomatik açılır” |
| `expired` (süre doldu, iade, bekleyen ödeme iptali) | ❌ | ücretsiz sürüm |
Çevrimdışı: son doğrulanan yetki, bitiş tarihine kadar geçerlidir (ödeme yapan kullanıcı çevrimdışı cezalandırılmaz);
sunucuda RTDN gelmezse `active` kayıt bitişten 72 saat sonra yetki vermeyi keser.

## Şeffaflık gereksinimleri (Play politikası)
Premium ekranında: Play'den gelen yerelleştirilmiş fiyat ve dönem, ücretsiz deneme süresi ve sonrasındaki fiyat, giriş
fiyatı, otomatik yenileme/iptal/deneme koşulları metni (`premium_terms`), “Satın alımları geri yükle”, “Google Play abonelik
yönetimi” bağlantısı (`https://play.google.com/store/account/subscriptions?sku=…&package=…`). Satın alma için hesap gerekir
(doğrulama ve diğer cihazlarda geri yükleme için); bu, satın almadan önce açıkça söylenir.

## Faturalandırma test raporu (2026-12-17)
### Otomatik testler — Android (`PremiumAiTelemetryTest`, sahte Billing + sahte backend)
| Senaryo | Beklenen | Sonuç |
|---|---|---|
| Satın alma `PURCHASED` | Sunucuya belirteçle verify; yetki yalnız sunucu yanıtıyla açılır | ✅ |
| Bekleyen (`PENDING`) | Verify çağrılmaz, “beklemede” gösterilir, Premium açılmaz | ✅ |
| Kullanıcı iptal etti / Billing hatası | Hiçbir şey değişmez, hata kodu gösterilir | ✅ |
| Sunucu doğrulaması başarısız (400) | Premium açılmaz; “Geri yükle” ile yeniden doğrulanır ve açılır | ✅ |
| Başka hesaba bağlı belirteç (409) | “Başka hesaba bağlı” mesajı, Premium açılmaz | ✅ |
| Geri yükleme, etkin satın alım yok | Sunucu yetkisi tazelenir (`GET /v1/me`), “bulunamadı” mesajı | ✅ |
| Play'e ulaşılamıyor | “Şu anda Google Play'e ulaşılamıyor” | ✅ |
| Süresi dolmuş / oturumsuz önbellek yetkisi | Yetki verilmez | ✅ |
### Otomatik testler — backend (`backend/test/billing.test.ts`, gerçek PostgreSQL + sahte Play API)
Tüm Play `subscriptionState` eşlemeleri; verify (aktif → tüm özellikler, belirteç yalnız özet olarak saklanır; bekleyen,
süresi dolmuş, grace, iptal, on_hold; bekleyen ödeme asla onaylanmaz; acknowledge hatası → 503; başka kullanıcı → 409;
bilinmeyen/uyuşmayan ürün ve geçersiz belirteç reddi; `linkedPurchaseToken` eski satın alımı geçersiz kılar), RTDN (hatalı OIDC
→ 401 ve Play'e hiç sorulmaz; geçerli bildirim durumu günceller; bilinmeyen belirteç bağlanmamış satır olarak saklanır ve sonra
verify ile bağlanır; test/başka paket/bozuk mesaj → 204; Play hatası → 500 yeniden deneme), faturalandırma bayrağı kapalı → 503.
Tümü geçti (backend 99/99).
### Yapılmadı — gerçek hesap gerektirir (yayın öncesi zorunlu)
Play Console'da ürün/plan oluşturma, lisans test hesaplarıyla kapalı test kanalında: satın alma, ücretsiz deneme, bekleyen
ödeme (yavaş test kartı), iptal → bitişe dek erişim, yeniden abone olma, plan değişikliği, iade, hesap askıya alma,
RTDN test bildirimi, gerçek hizmet hesabıyla `acknowledge` (3 gün içinde onaylanmayan satın alma iade edilir!).
