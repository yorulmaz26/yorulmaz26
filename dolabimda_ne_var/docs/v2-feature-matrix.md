# V2 özellik / kota / hak matrisi

Kaynaklar: `lib/core/flags/feature_registry.dart` (rota, sürüm, `implementedIn`,
`requires`, `entitlement`), `firebase/functions/src/lib/quota.ts`
(`DEFAULT_QUOTAS`; canlı değerler `config/quotas` belgesinden okunur).

**Durum sütunu:** `Çalışır` = cihazda, ücretsiz, çevrimdışı. `Sunucu` = kod
hazır; `config/capabilities` içindeki yetenek `true` olana kadar uygulama
"Geçici olarak kullanılamıyor" gösterir (sahte servis yok). `Yakında` = kod yok.

## Ana Sayfa

| Özellik | Rota | Durum | Hak | Sunucu kotası |
|---|---|---|---|---|
| Günlük stil asistanı | /daily-style | Çalışır (hava elle girilir) | Ücretsiz | — |
| Stil sohbeti (yazılı + sesli) | /style-chat | Sunucu (`ai`) — sağlayıcı yoksa yerel motorla yanıt | Ücretsiz sınırlı / Premium geniş | `chat` |
| Alışveriş listesi | /shopping | Çalışır (V1) | Ücretsiz | — |
| Satın almadan analiz | /shopping/analyze | Çalışır | Ücretsiz | — |
| Seyahat / valiz | /travel | Çalışır (hava elle girilir) | Ücretsiz (temel valiz ücretsiz) | — |
| İlham panosu | /inspiration | Çalışır (parçalar elle etiketlenir) | Ücretsiz | — |
| Özel günler | /special-events | Çalışır | Ücretsiz | — |

## Dolabım

| Özellik | Rota | Durum | Hak |
|---|---|---|---|
| Dolap konumları | /wardrobe/locations | Çalışır | Ücretsiz |
| Gelişmiş bakım (semboller elle) | /wardrobe/care/advanced | Çalışır | Ücretsiz |
| Mevsimsel arşiv | /wardrobe/archive | Çalışır | Ücretsiz |
| Kapsül gardırop | /wardrobe/capsule | Çalışır | Ücretsiz |
| Optimizasyon + elden çıkarma geçmişi | /wardrobe/optimize | Çalışır | Ücretsiz |
| İçe aktarma (uygulamanın kendi dışa aktarımı) | /wardrobe/import | Çalışır | Ücretsiz |
| Keşif görevleri | /wardrobe/challenges | Çalışır | Ücretsiz |

## Kombinler ve Takvim

| Özellik | Rota | Durum | Hak | Sunucu kotası |
|---|---|---|---|---|
| Gelişmiş öneri (kilit, değiştir, hava, etkinlik, his) | /outfits/suggest/advanced | Çalışır | Ücretsiz | — |
| Tek parça → beş kombin | /outfits/one-five | Çalışır | Ücretsiz | — |
| Parça değiştir | /outfits/replace | Çalışır | Ücretsiz | — |
| Hissiyat | /outfits/mood | Çalışır | Ücretsiz | — |
| Kombin yenileme | /outfits/refresh | Çalışır | Ücretsiz | — |
| Aksesuar önerisi | /outfits/accessories | Çalışır | Ücretsiz | — |
| Sanal deneme | /outfits/try-on | Sunucu (`tryOn`) — sağlayıcı sözleşmesi yok | Premium (ücretsiz küçük deneme hakkı kotada tanımlı) | `tryOn` |
| "Hangisini giysem?" anketi | /outfits/poll | Sunucu (`polls`) | Ücretsiz | — |
| Çift kombini | /outfits/couple | Sunucu (`family`) | Ücretsiz | — |
| Kombini yeniden oluştur (Stil Dünyası remix) | /outfits/recreate | Yakında (sosyal modülle) | — | — |
| Haftalık plan | /calendar/week-plan | Çalışır | Ücretsiz | — |
| Hava durumu planı | /calendar/weather | Çalışır (elle) | Ücretsiz | — |
| Stil günlüğü | /calendar/journal | Çalışır | Ücretsiz | — |

## Profil

| Özellik | Rota | Durum | Hak |
|---|---|---|---|
| Gelişmiş stil profili | /profile/style/advanced | Çalışır | Ücretsiz |
| Renk analizi (cihazda örnekleme, kişi çıkarımı yok) | /profile/color-analysis | Çalışır | Ücretsiz |
| Beden rehberi | /profile/sizes | Çalışır | Ücretsiz |
| Gelişmiş istatistik + sağlık puanı | /profile/stats/advanced | Çalışır | Ücretsiz |
| Aile | /profile/family | Sunucu (`family`) | Ücretsiz |
| Bulut yedekleme / senkron | /profile/sync | Sunucu (`cloudSync`) | Ücretsiz temel hak |
| Premium | /profile/premium | Sunucu (`billing`) — Play ürünleri tanımlanınca | — |

## Stil Dünyası

Tüm `/style-world/**` rotaları **Yakında**. Gerçek moderasyon işletimi, yaş
kontrolü ve mağaza UGC koşulları sağlanmadan açılmaz (yayın kapısı:
`docs/v2-interfaces-and-migration.md`).

## Kota varsayılanları (sunucu, `config/quotas` ile değiştirilebilir)

| Özellik | Ücretsiz (gün / ay) | Premium (gün / ay) |
|---|---|---|
| `chat` (stil sohbeti) | 5 / 30 | 40 / 600 |
| `tryOn` (sanal deneme) | 1 / 3 | 5 / 40 |
| `recognition` (sunucu kıyafet tanıma; V2'de istemci kullanmıyor) | 10 / 60 | 60 / 1200 |

- Cihaz içi işlemler sunucu kotası tüketmez.
- Başarısız sağlayıcı çağrısı kotayı iade eder; tüketim Firestore
  transaction'ı ile yarış durumuna karşı korunur.
- Premium yalnız sunucunun yazdığı `entitlements` belgesinden belirlenir
  (aktif veya grace, süresi dolmamış). Beklemede, askıda, iade edilmiş ya da
  süresi dolmuş abonelik hak vermez.
- Premium sona erince hiçbir kayıt silinmez; yalnız yeni ücretli işlem durur.
- Fiyat, deneme süresi ve yenileme bilgisi yalnız mağazadan (ProductDetails)
  gösterilir; uygulamada sabit fiyat yoktur. Reklam SDK'sı yoktur.

## Kapsam dışı

Fiş/garanti takibi (19) ve ana ekran widget'ı (21): kart, rota veya Yakında
kaydı yoktur (testle doğrulanır).
