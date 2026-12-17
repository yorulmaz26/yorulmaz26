# V3 abonelik ve hak matrisi

V3'te yeni gelir modeli, yeni ücretli özellik veya fiyat değişikliği **yoktur**.
Ayrıntılı özellik/kota tablosu: `docs/v2-feature-matrix.md` (geçerli).
Kaynak kod: `lib/core/flags/feature_registry.dart` (`entitlement`, `requires`),
`lib/core/entitlements/entitlements.dart`, `firebase/functions/src/lib/quota.ts`.

## Kullanıcı türlerine göre

| Yetenek | Misafir | Ücretsiz üye | Premium |
|---|---|---|---|
| Dolap, kombin, takvim, alışveriş, valiz, analiz, tüm yerel V2 modülleri | ✔ (cihazda) | ✔ | ✔ |
| Altı dil, tema, görünüm tercihleri | ✔ | ✔ | ✔ |
| Dışa aktarma / yerel veriyi silme | ✔ | ✔ | ✔ |
| Bulut yedekleme / senkron | — (hesap gerekir) | ✔ temel hak | ✔ |
| Aile, çift kombini, anket | — | ✔ | ✔ |
| Stil sohbeti (sunucu AI) | — | Günlük/aylık küçük kota | Geniş kota |
| Sanal deneme | — | Küçük deneme kotası | Geniş kota |
| Stil Dünyası (sosyal) | Yakında | Yakında (açıldığında ücretsiz) | Yakında |
| Marka / affiliate / global keşfet | Yakında | Yakında | Yakında |

Sunucu yeteneği kapalıysa satır, kullanıcı türünden bağımsız olarak "Geçici
olarak kullanılamıyor" gösterir (sahte sonuç yok).

## Kurallar (V2'den korunan, V3 testleriyle doğrulanan)

- Premium yalnız sunucunun yazdığı `entitlements` belgesinden: `active` veya
  `in_grace_period` ve süresi dolmamış. Beklemede, askıda, iade, süresi dolmuş
  → Premium değil.
- Fiyat, deneme ve yenileme bilgisi yalnız mağazadan; kodda fiyat yok.
- Premium bitince veri silinmez; yalnız yeni ücretli işlem durur. Eski
  kullanıcılar mağdur edilmez: ücretsiz olan hiçbir V1/V2 özelliği V3'te
  ücretli yapılmadı.
- Yakında özelliğe abonelik satılmaz. Takipçi, beğeni, oy, XP veya sıralama
  satın alınamaz (Stil Dünyası açıldığında da).
- Kota tüketimi sunucuda transaction + idempotency anahtarıyla; başarısız
  sağlayıcı çağrısı kotayı iade eder.
- Çocuk/aile alt profilleri sanal denemeye ve sosyal paylaşıma kapalı.
