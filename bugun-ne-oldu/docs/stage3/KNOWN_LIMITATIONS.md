# Bilinen kısıtlamalar — 2.0.0

Bu liste, bu depoda **yapılmış** ile **yapılmamış / doğrulanamamış** olanı ayırmak içindir.

## Gerçek servislerde doğrulanmadı

Bu ortamda Firebase projesi, Play Console ve AI sağlayıcı anahtarı yok. Bu nedenle:

| Bileşen | Bu depoda doğrulanan | Doğrulanmayan |
|---|---|---|
| Firestore/Storage kuralları | Emülatörde 14 kural testi | Gerçek projede dağıtım |
| Cloud Functions | 34 birim testi + 4 emülatör entegrasyon testi (hesap silme) | Gerçek dağıtım; Play/Claude çağrıları gerçek API'ye karşı |
| Android senkron motoru | Sahte uzak depoyla birim testleri (çakışma, yeniden deneme, devam eden yükleme, tombstone) | `FirebaseCloudServices` (Firestore/Storage/Functions/Auth uygulaması) yalnızca derleniyor; gerçek cihaz + gerçek proje testi yapılmadı |
| Play Billing | `PremiumManager` sahte Play ve sahte sunucuyla testli | `PlayBillingGateway` gerçek Play'e karşı (lisans test hesabı, test kartları, bekleyen ödeme, ek süre, askı) denenmedi |
| AI | İstek hazırlama, onay, kaynak bağlama, önbellek, hata eşleme testli; sunucu tarafı sahte LLM ile testli | Gerçek model çıktısının kalitesi ve gecikmesi ölçülmedi |
| Telemetri | Varsayılan kapalılık ve izin listesi testli; birleşik manifest kontrol edildi | Firebase Console'da olayların görünmesi |

`google-services.json` olmadan derlenen sürümde bulut, Premium ve AI ekranları "bu sürümde kullanılamıyor" der; uygulamanın
geri kalanı 1.1.0 ile aynı çalışır.

## Bilinen davranış sınırları

- Uçtan uca şifreleme yok (bkz. THREAT_MODEL.md).
- Otomatik periyodik senkron yalnızca Premium'da; ücretsiz kullanıcı "Şimdi yedekle" ile elle yedekler.
- İki ucu da eksik olan olay–kayıt bağlantısı senkronda atlanır (bir sonraki senkronda uç gelirse uygulanır).
- Storage kullanım sayacı işlem içi değildir; kısa süreli kota aşımı mümkündür.
- İptal edilen AI isteği sunucuda başlamışsa aylık kotadan düşebilir.
- AI önbelleği yalnızca oturum içidir (bellekte); AI çıktısı diske yazılmaz.
- Çevrimdışıyken Premium temalar son doğrulanan bitiş tarihine kadar uygulanır; bulut/AI her istekte sunucu yetkisine bakar.
- Premium için Google hesabıyla giriş gerekir (sunucu doğrulaması hesaba bağlanır). Giriş bulut yedeklemeyi kendiliğinden açmaz.
- Karanlık tema yok (1.x'te de yoktu); erişilebilirlik ihtiyacı olabileceği için ücretli yapılmadı.
- Çeviriler (en, de, fr, it, es) yapay zekâ destekli hazırlandı; anadil konuşanlarca gözden geçirilmeleri önerilir.
  Kullanıcı içeriği hiçbir zaman otomatik çevrilmez.
- Gizlilik politikası ve veri güvenliği formu taslaktır; hukuki inceleme gerekir.

## Sizin yapmanız gerekenler ([sizde])

Firebase projeleri (staging/prod), `google-services.json`, Google ile giriş için SHA-1/SHA-256, Secret Manager'a AI anahtarı,
Play Console'da `premium` aboneliği ve `monthly`/`yearly` temel planları, RTDN Pub/Sub konusu (`play-rtdn`), Play Developer API
servis hesabı yetkisi, App Check kaydı, yükleme anahtarıyla imzalama, gizlilik politikası ve hesap silme sayfası URL'leri.
Adımlar: `backend/README.md`.
