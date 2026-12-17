# V2 maliyet modeli ve sağlayıcı listesi

Bu belgede **uydurma fiyat yoktur**. Birim fiyatlar, sağlayıcıların güncel
fiyat sayfalarından alınıp aşağıdaki formüllere girilmelidir. Bu sayfalara bu
geliştirme ortamından erişilemediği için, rakamlar bilerek boş bırakılmıştır.

## Sağlayıcılar

| Alan | Sağlayıcı | Durum | Not |
|---|---|---|---|
| Kimlik | Firebase Authentication | V1'den beri bağlı (yapılandırma `--dart-define`) | E-posta + Google |
| Veritabanı / senkron | Cloud Firestore | Kod + kurallar hazır, dağıtım bekliyor | `europe-west1` önerilir |
| Fotoğraf yedeği | Cloud Storage for Firebase | Kurallar hazır | Yalnız açık yedekleme onayıyla |
| Sunucu mantığı | Cloud Functions (2. nesil, Node 22) | Kod hazır, 35 birim + emülatör testi | App Check zorunlu |
| AI sohbet | Anthropic Messages API (adaptör) | Anahtar yok → `ai_not_configured` | Anahtar yalnız Secret Manager'da |
| Sanal deneme | — | **Sözleşmeli sağlayıcı yok** → `tryon_not_configured` | Adaptör arayüzü hazır |
| Hava | Open-Meteo (anahtarsız) | Varsayılan **kapalı** | Ücretsiz katman ticari kullanıma kapalı; ticari plan ya da başka sağlayıcı gerekir |
| Ödeme | Google Play Billing + Play Developer API | Ürün kimlikleri yok → `billing_not_configured` | StoreKit tarafı `in_app_purchase` ile; App Store sunucu doğrulaması henüz yok |
| Yerel bildirim | flutter_local_notifications | Çalışır | Sunucu push (FCM) V2'de kullanılmıyor |
| Ses → metin | speech_to_text (platform tanıyıcı) | Çalışır (cihaz) | Metin, göndermeden önce kullanıcıya gösterilir |

## Maliyet formülleri (aylık)

Değişkenler: `MAU` aktif kullanıcı, `p_sync` yedekleme açan oran, `p_ai` AI
rızası veren oran, `p_prem` Premium oranı.

- **Firestore:** `MAU × p_sync × (yazım/ay × B_write + okuma/ay × B_read) + depolama_GB × B_store`
  - Senkron yalnız değişen kayıtları yazar. Kuyruk sayesinde tekrar deneme aynı `opId` ile yazılır, çift yazım oluşmaz.
- **Storage:** `MAU × p_sync × ortalama_fotoğraf_MB × fotoğraf_sayısı / 1024 × B_GB + indirme_GB × B_egress`
- **Functions:** `çağrı × B_invoke + GB-sn × B_compute`. Zamanlanmış işler: her 10 dk anket kapatma, her 15 dk try-on süpürme, günlük yetenek yenileme.
- **AI sohbet:** `MAU × p_ai × min(ortalama_mesaj, kota) × (girdi_token × B_in + çıktı_token × B_out)`
  - Girdi en az veriyle sınırlıdır: en fazla N kıyafet, yalnız kimlik, kategori, renk, mevsim, desen ve malzeme.
  - Tavan şu kontrollerle sabitlenir: kota (`config/quotas`), dakika başı hız sınırı, devre kesici, geçersiz yanıtta tek tekrar ve ardından yerel motor.
- **Sanal deneme:** `MAU × p_prem × min(deneme, kota_premium) × B_tryon + ücretsiz_deneme × B_tryon`
- **Play ücreti:** mağaza komisyonu Play Console'daki geçerli orana göre hesaplanır.

## Maliyet kontrolleri (kodda)

- Kota, sunucuda transaction ile tüketilir; başarısız işlemde iade edilir.
- Hız sınırı ve devre kesici: `system/aiBreaker`.
- Hava önbelleği 3 saattir; konum yaklaşık 0,1°'ye yuvarlanır.
- Try-on işinde zaman aşımı, kota iadesi ve süre sonunda sonuç silme vardır (`TRYON_RETENTION_DAYS`).
- Cihaz içi özellikler sunucu maliyeti doğurmaz.

## Sürümler ve lisanslar

Flutter/Dart paket sürümleri `pubspec.lock`, sunucu paketleri
`firebase/functions/package-lock.json` içindedir. Yeni V2 istemci paketleri
şunlardır:

- `cloud_firestore` 7.3, `cloud_functions` 7.2, `firebase_storage` 14.2: BSD-3
- `in_app_purchase` 3.3: BSD-3
- `speech_to_text` 7.5: BSD-3
- `file_selector`: BSD-3
