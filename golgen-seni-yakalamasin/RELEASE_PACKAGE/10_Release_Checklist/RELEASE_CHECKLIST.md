# Google Play yayın kontrol listesi — Doppelglow / Gölgen Seni Yakalamasın 1.2.0 (versionCode 3)

Durum anahtarı: ✅ TAMAMLANDI / TEST EDİLDİ · 🔑 ERİŞİM GEREKLİ · ✋ MANUEL KONTROL GEREKLİ · ➖ UYGULANAMAZ

## Teknik
| Madde | Durum | Not |
|---|---|---|
| Hedef API seviyesi 36 (31 Ağu 2026 kuralı) | ✅ | `targetSdk 36`, `compileSdk 36`; Android 16 emülatöründe UI testi |
| Android App Bundle (AAB) | ✅ | CI `bundleRelease` → `01_Game_Build/AAB` |
| 64 bit / 16 KB sayfa boyutu | ✅ | APK'da native (.so) kütüphane yok; yalnızca Java/Kotlin → kural etkilemez |
| Paket adı / Application ID | ✅ | `com.magiclumos.doppelglow` (kod paketi com.golgen.oyun) |
| Sürüm kodu / adı | ✅ | 3 / 1.2.0 (1.1.0 = versionCode 2) |
| Yükleme anahtarıyla imzalama (1.1.0) | ✅ | `01_Game_Build/AAB/Doppelglow-1.1.0-upload-signed.aab` yükleme anahtarıyla imzalı (anahtar depoda değil, sahibinde); Play App Signing açılmalı |
| Yükleme anahtarıyla imzalama (1.2.0) | 🔑 | Anahtar bu oturumun sunucusunda yok. Android Studio / jarsigner ile imzalayın veya GitHub Secrets ekleyin (CI imzalı AAB üretir). Bkz. `12_Update_Guide` Bölüm 6 |
| Uygulama içi satın alma (Google Play Billing) | ✅ | `remove_ads` (kalıcı), `lives_refill` (tüketilebilir); birim testleri + emülatörde sahte mağaza ile uçtan uca test |
| Play Console'da ürünleri oluşturma | ✋ | Ödeme profili gerekli; ürün kimlikleri ve 6 dilde metinler `12_Update_Guide` Bölüm 3-4 |
| Gerçek Google Play ödeme akışı (lisans testçisiyle) | ✋ | Emülatörde test edilemez; test kanalından kurup deneyin |
| AdMob gerçek kimlikleri | 🔑 | Şu an Google TEST kimlikleri. `-PadmobAppId -PadmobBannerId -PadmobInterstitialId -PadmobRewardedId` |
| `app-ads.txt` | 🔑 | Geliştirici web sitesinde yayınlanmalı |
| İzinler | ✅ | VIBRATE + AdMob/WorkManager'ın eklediği izinler (bkz. 09_Privacy_And_Legal) |
| SDK güncelliği | ✋ | 23 Aralık 2026 CI raporu: play-services-ads kullanılan 23.6.0 / en güncel 25.6.0; UMP 3.1.0 / 4.0.0; Billing kullanılan sürüm `app/build.gradle` / en güncel 9.2.1. Reklam SDK'sının ana sürüm yükseltmesi ayrı bir güncellemede test edilerek yapılmalı (API değişiklikleri olabilir) |

## Mağaza girişi
| Madde | Durum | Not |
|---|---|---|
| Uygulama adı, kısa/uzun açıklama (6 dil) | ✅ | `06_Store_Descriptions`, karakter sınırları betikle doğrulandı; 1.2.0'da "satın alma yok" ifadeleri kaldırıldı, isteğe bağlı satın almalar eklendi |
| Simge 512×512 | ✅ | `04_PlayStore/App_Icon/app_icon_512.png` |
| Kapak görseli 1024×500 (TR/EN) | ✅ | `04_PlayStore/Feature_Graphics` |
| Telefon ekran görüntüleri (6 dil × 8) | ✅ | `04_PlayStore/Phone_Screenshots` |
| Tablet 7"/10" ekran görüntüleri | ✅ | `04_PlayStore/Tablet_*` |
| Tanıtım videosu | ✋ | Play, YouTube bağlantısı ister: videoyu YouTube'a sizin yüklemeniz gerekir |
| Gizlilik politikası URL'si | ✅ | https://yorulmaz26.github.io/yorulmaz26/doppelglow/privacy/ (23 Aralık 2026: satın alma bölümü eklendi) |
| Veri güvenliği formu | ✋ | Taslak hazır; AdMob satırları Google'ın resmî sayfasıyla doğrulanmalı |
| İçerik derecelendirmesi (IARC) | ✋ | Önerilen yanıtlar hazır; anketi Play Console'da doldurun |
| Hedef kitle 13+ / reklam içerir: Evet / uygulama içi satın alma: **Var** (1.2.0) | ✋ | Play Console'da beyan; IARC anketinde "dijital ürün satın alma: Evet" |
| İngilizce adın marka araştırması | ✋ | WIPO/EUIPO/USPTO/TÜRKPATENT sorgulanamadı (`02_Game_Name_Research/Final_Name.md`) |

## Yayın
| Madde | Durum |
|---|---|
| Dahili test kanalında gerçek cihaz testi (performans, dokunma hissi, ses) | ✋ |
| Kapalı test (Play'in yeni kişisel hesaplar için 12 testçi × 14 gün kuralı geçerliyse) | ✋ |
| Üretime yayın | ✋ Yalnızca sizin onayınızla |
