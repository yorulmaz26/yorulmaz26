# Modül haritası ve ekran şablonları (V1)

Kaynak: `lib/core/flags/feature_registry.dart` → [`route-manifest.json`](route-manifest.json). Bu tablo manifestten üretilmiştir.

## Tüm modüller için ortak durum sözleşmesi

| Durum | Bileşen | Ne zaman |
|---|---|---|
| Yükleniyor | `LoadingState` (canlı bölge duyurusu) | Veri akışı ilk değeri vermeden |
| Boş | `EmptyState` + gerçek eylem (örnek veri YOK) | Kayıt yoksa |
| Hata | `ErrorState` + Tekrar dene | Yerel işlem/servis hatası |
| Çevrimdışı | `OfflineState` | Yalnızca ağ gerektiren işlemler (hesap); dolap çevrimdışı çalışır |
| İzin | `PermissionState` + amaç açıklaması | Bildirim (hatırlatma açılınca); kamera sistem uygulamasıyla |
| Yakında | `ComingSoonScreen` | Kodu bu sürümde olmayan özellik |
| Geçici kapalı | `TemporarilyUnavailableState` | Uzak bayrakla kapatılan, kodu olan özellik |

Ekran şablonu: `AppScaffold` (başlık `Semantics(header)`, isteğe bağlı alt başlık, sağ üst eylemler, 16 dp yatay boşluk, en fazla 840 dp içerik) → bölüm başlıkları (`SectionHeader`) → kart grupları (`AppCard`/`FeatureCard`) → birincil CTA (ekran altı veya FAB). Erişilebilirlik etiketi = modül adı (`labelKey`); Yakında kartlarında "ad, Yakında".

## Ana Sayfa

**Yerleşim:** Başlık + bildirim zili; bugünün kombin kartı; hızlı kıyafet ekle; sabit sıralı 8 araç kartı; haftalık plan özeti  
**CTA:** Bugünün kombini yoksa "Planla / Öner"; boş dolapta "İlk kıyafetini ekle"

| featureId | Rota | Başlık (tr) | Üst | Sürüm | V1 durumu |
|---|---|---|---|---|---|
| `home` | `/home` | Ana Sayfa | — | V1 | aktif |
| `notifications` | `/notifications` | Bildirim merkezi | home | V1 | aktif |
| `daily_style` | `/daily-style` | Günün stili | home | V2 | Yakında |
| `style_chat` | `/style-chat` | Stil asistanı | home | V2 | Yakında |
| `shopping` | `/shopping` | Alışveriş listesi | home | V1 | aktif |
| `shopping_add` | `/shopping/add` | Listeye ekle | shopping | V1 | aktif |
| `shopping_item` | `/shopping/item/:id` | Liste öğesi | shopping | V1 | aktif |
| `shopping_analyze` | `/shopping/analyze` | Satın almadan analiz | shopping | V2 | Yakında |
| `travel` | `/travel` | Valiz hazırla | home | V2 | Yakında |
| `inspiration` | `/inspiration` | İlham panosu | home | V2 | Yakında |
| `special_events` | `/special-events` | Özel günler | home | V2 | Yakında |

## Dolabım

**Yerleşim:** Dolap seçici; kategori çipleri; arama + filtre; 3:4 fotoğraf ızgarası; ekleme FAB; bakım ve V2 modül kartları  
**CTA:** FAB: Ekle (tekli / toplu / görselsiz)

| featureId | Rota | Başlık (tr) | Üst | Sürüm | V1 durumu |
|---|---|---|---|---|---|
| `wardrobe` | `/wardrobe` | Dolabım | — | V1 | aktif |
| `wardrobe_add` | `/wardrobe/add` | Kıyafet ekle | wardrobe | V1 | aktif |
| `wardrobe_batch` | `/wardrobe/batch` | Toplu ekle | wardrobe | V1 | aktif |
| `wardrobe_item` | `/wardrobe/item/:id` | Kıyafet detayı | wardrobe | V1 | aktif |
| `wardrobe_item_edit` | `/wardrobe/item/:id/edit` | Kıyafeti düzenle | wardrobe_item | V1 | aktif |
| `wardrobe_filter` | `/wardrobe/filter` | Filtreler | wardrobe | V1 | aktif |
| `wardrobe_care_basic` | `/wardrobe/care/basic` | Bakım ve çamaşır | wardrobe | V1 | aktif |
| `wardrobe_locations` | `/wardrobe/locations` | Dolap konumları | wardrobe | V2 | Yakında |
| `wardrobe_care_advanced` | `/wardrobe/care/advanced` | Gelişmiş bakım | wardrobe_care_basic | V2 | Yakında |
| `wardrobe_archive` | `/wardrobe/archive` | Arşiv | wardrobe | V2 | Yakında |
| `wardrobe_capsule` | `/wardrobe/capsule` | Kapsül dolap | wardrobe | V2 | Yakında |
| `wardrobe_optimize` | `/wardrobe/optimize` | Dolap optimizasyonu | wardrobe | V2 | Yakında |
| `wardrobe_import` | `/wardrobe/import` | İçe aktar | wardrobe | V2 | Yakında |
| `wardrobe_challenges` | `/wardrobe/challenges` | Dolap görevleri | wardrobe | V2 | Yakında |

## Kombinler (+ Takvim)

**Yerleşim:** "Kombinler | Takvim" bölümlü kontrol; mod kartları (manuel, akıllı, sanal deneme); kayıtlı kombin ızgarası 4:5; V2 modül kartları  
**CTA:** Manuel oluştur / Akıllı öneri; takvimde gün → plan

| featureId | Rota | Başlık (tr) | Üst | Sürüm | V1 durumu |
|---|---|---|---|---|---|
| `outfits` | `/outfits` | Kombinler | — | V1 | aktif |
| `outfits_create` | `/outfits/create` | Kombin oluştur | outfits | V1 | aktif |
| `outfits_suggest_basic` | `/outfits/suggest/basic` | Akıllı kombin | outfits | V1 | aktif |
| `outfits_suggest_advanced` | `/outfits/suggest/advanced` | Hava durumuna göre | outfits_suggest_basic | V2 | Yakında |
| `outfits_try_on` | `/outfits/try-on` | Sanal deneme | outfits | V2 | Yakında |
| `outfits_one_five` | `/outfits/one-five` | 1 parça 5 kombin | outfits | V2 | Yakında |
| `outfits_replace` | `/outfits/replace` | Parça değiştir | outfits | V2 | Yakında |
| `outfits_mood` | `/outfits/mood` | Ruh haline göre | outfits | V2 | Yakında |
| `outfits_recreate` | `/outfits/recreate` | Görünümü yeniden oluştur | outfits | V2 | Yakında |
| `outfits_refresh` | `/outfits/refresh` | Kombin tazele | outfits | V2 | Yakında |
| `outfits_poll` | `/outfits/poll` | Kombin anketi | outfits | V2 | Yakında |
| `outfits_couple` | `/outfits/couple` | Çift kombini | outfits | V2 | Yakında |
| `outfits_accessories` | `/outfits/accessories` | Aksesuar önerisi | outfits | V2 | Yakında |
| `outfit_edit` | `/outfits/:id/edit` | Kombini düzenle | outfit_detail | V1 | aktif |
| `outfit_detail` | `/outfits/:id` | Kombin detayı | outfits | V1 | aktif |
| `calendar` | `/calendar` | Takvim | outfits | V1 | aktif |
| `calendar_day` | `/calendar/day/:date` | Günlük plan | calendar | V1 | aktif |
| `calendar_week_plan` | `/calendar/week-plan` | Haftalık plan | calendar | V2 | Yakında |
| `calendar_weather` | `/calendar/weather` | Hava durumu | calendar | V2 | Yakında |
| `calendar_journal` | `/calendar/journal` | Stil günlüğü | calendar | V2 | Yakında |

## Stil Dünyası

**Yerleşim:** V1: ComingSoonScreen. Nihai yerleşim (test-only): Keşfet/Takip/Trendler sekmeleri, arama, gönderi kartı 4:5  
**CTA:** V2: "Kendi dolabımla oluştur"

| featureId | Rota | Başlık (tr) | Üst | Sürüm | V1 durumu |
|---|---|---|---|---|---|
| `style_world` | `/style-world` | Stil Dünyası | — | V2 | Yakında |
| `style_world_following` | `/style-world/following` | Takip ettiklerim | style_world | V2 | Yakında |
| `style_world_trends` | `/style-world/trends` | Trendler | style_world | V2 | Yakında |
| `style_world_search` | `/style-world/search` | Keşfet araması | style_world | V2 | Yakında |
| `style_world_wardrobe_match` | `/style-world/wardrobe-match` | Gardırobumla keşfet | style_world | V2 | Yakında |
| `style_world_post` | `/style-world/post/:id` | Gönderi | style_world | V2 | Yakında |
| `style_world_publish` | `/style-world/publish` | Paylaş | style_world | V2 | Yakında |
| `style_world_user` | `/style-world/user/:id` | Kullanıcı profili | style_world | V2 | Yakında |
| `style_world_collections` | `/style-world/collections` | Koleksiyonlar | style_world | V2 | Yakında |
| `style_world_remix` | `/style-world/remix/:id` | Yeniden oluştur | style_world | V2 | Yakında |
| `style_world_lineage` | `/style-world/lineage/:id` | Kombin soy ağacı | style_world | V2 | Yakında |
| `style_world_budget` | `/style-world/budget/:id` | Bütçe ve tarz uyarlama | style_world | V2 | Yakında |
| `style_world_try_on` | `/style-world/try-on/:id` | Paylaşımı dene | style_world | V2 | Yakında |
| `style_world_challenges` | `/style-world/challenges` | Yarışmalar | style_world | V2 | Yakında |
| `style_world_battles` | `/style-world/battles` | Kombin oylaması | style_world | V2 | Yakında |
| `style_world_clubs` | `/style-world/clubs` | Stil kulüpleri | style_world | V2 | Yakında |
| `style_world_advice` | `/style-world/advice` | Stil danışma | style_world | V2 | Yakında |
| `style_world_collab` | `/style-world/collab` | Ortak kombin | style_world | V2 | Yakında |
| `style_world_badges` | `/style-world/badges` | Rozetler | style_world | V2 | Yakında |
| `style_world_creator` | `/style-world/creator` | Üretici analizi | style_world | V2 | Yakında |
| `style_world_report` | `/style-world/report` | Şikâyet ve engelleme | style_world | V2 | Yakında |
| `style_world_privacy` | `/style-world/privacy` | Sosyal gizlilik | style_world | V2 | Yakında |
| `style_world_brands` | `/style-world/brands` | Marka profilleri | style_world | V3 | Yakında |
| `style_world_affiliate` | `/style-world/affiliate` | Ürün bağlantıları | style_world | V3 | Yakında |

## Profil

**Yerleşim:** Hesap başlığı (misafir/üye); gruplu satırlar: Hesap, Stil, Aile, Analiz, Premium, Ayarlar, Gizlilik, İzinler, Destek, Senkron  
**CTA:** Misafirde "Giriş yap / Üye ol"

| featureId | Rota | Başlık (tr) | Üst | Sürüm | V1 durumu |
|---|---|---|---|---|---|
| `profile` | `/profile` | Profil | — | V1 | aktif |
| `profile_settings` | `/profile/settings` | Ayarlar | profile | V1 | aktif |
| `profile_privacy` | `/profile/privacy` | Gizlilik ve veriler | profile | V1 | aktif |
| `profile_style_basic` | `/profile/style/basic` | Stil profilim | profile | V1 | aktif |
| `profile_stats_basic` | `/profile/stats/basic` | Gardırop analizi | profile | V1 | aktif |
| `profile_account` | `/profile/account` | Hesap | profile | V1 | aktif |
| `profile_permissions` | `/profile/permissions` | İzinler | profile | V1 | aktif |
| `profile_support` | `/profile/support` | Destek | profile | V1 | aktif |
| `profile_appearance` | `/profile/appearance` | Tema ve görünüm | profile_settings | V1 | aktif |
| `profile_style_advanced` | `/profile/style/advanced` | Gelişmiş stil profili | profile_style_basic | V2 | Yakında |
| `profile_color_analysis` | `/profile/color-analysis` | Renk analizi | profile | V2 | Yakında |
| `profile_sizes` | `/profile/sizes` | Beden bilgilerim | profile | V2 | Yakında |
| `profile_family` | `/profile/family` | Aile | profile | V2 | Yakında |
| `profile_stats_advanced` | `/profile/stats/advanced` | Gardırop sağlık puanı | profile_stats_basic | V2 | Yakında |
| `profile_sync` | `/profile/sync` | Bulut senkronizasyonu | profile | V2 | Yakında |
| `profile_premium` | `/profile/premium` | Premium | profile | V2 | Yakında |

## Açılış ve hesap akışı (alt menü dışında)

| featureId | Rota | Başlık (tr) |
|---|---|---|
| `splash` | `/splash` | Dolabımda Ne Var? |
| `welcome_language` | `/welcome/language` | Dil seçimi |
| `onboarding` | `/onboarding` | Tanıtım |
| `welcome_auth` | `/welcome/auth` | Hoş geldin |
| `onboarding_style` | `/onboarding/style` | Stil tercihleri |
| `auth_sign_in` | `/auth/sign-in` | Giriş yap |
| `auth_sign_up` | `/auth/sign-up` | Üye ol |
| `auth_verify` | `/auth/verify` | E-posta doğrulama |
| `auth_reset` | `/auth/reset` | Parola sıfırlama |

Sıra: marka → dil → onboarding (atla) → giriş / üye ol / misafir → stil tercihleri (atla) → ana sayfa. Tamamlanan adım tekrar gösterilmez (`onboardingRedirect`).

Kapsam dışı (kart veya rota YOK): fiş/garanti takibi, ana ekran widget'ı.

Derin bağlantı: `dolabimda://app/<rota>` (ör. `dolabimda://app/calendar/day/2026-05-01`).
