# Test raporu

## 1. aşama (1.0.0)

Ortam: Linux, JDK 21, Android SDK 36, Gradle 8.14.3. Fiziksel cihaz/KVM yok → emülatör testi CI'da (GitHub Actions) çalışır.

### Otomatik testler — `./gradlew :app:testDebugUnitTest` → **55/55 geçti**

| Sınıf | Test | Kapsam |
|---|---|---|
| `JournalDaoTest` | 11 | metin kaydı, aynı güne çok kayıt (sıra), favori, ruh hâli, tarih aralığı (dahil), fotoğraflı filtre + cascade silme ve dosya temizliği, Türkçe harf duyarsız arama (İSTANBUL/istanbul, şule/sule, ÇAY), `%` kaçışı, düzenlemeden sonra arama, birleşik filtre, takvim gün özetleri, taslak bayrağı |
| `PhotoManagementTest` | 6 | fotoğraf kopyası (kaynak silinse de kalır = izin değişimi senaryosu), çoklu fotoğraf sırası ve yeniden sıralama, kaldırma + sıra sıkıştırma, okunamayan URI (dosya bırakmaz), yetim dosya temizliği, tümünü sil |
| `EditorViewModelTest` | 8 | duraksamada tek taslak, aynı taslağın güncellenmesi, boş kaydı engelleme, hızlı Kaydet'te çift kayıt olmaması, varsayılan/özel tarih ve gelecek tarih engeli, boşaltılan taslağın silinmesi, ekrandan çıkarken bekleyen değişikliğin yazılması, mevcut kaydın boşaltılarak kaybolmaması, yalnız fotoğraflı kayıt |
| `BackupManagerTest` | 8 | dışa aktar → değiştir ile tam geri yükleme (fotoğraf, favori, ruh hâli, tarih, taslak), birleştir (cihazdaki ezilmez), eski dosyaların temizliği, `../` reddi, yedek olmayan ZIP, yeni sürüm reddi, eksik medya (veri değişmez), bilinmeyen alanlar |
| `AppLockTest` | 6 | PIN düz metin yok/tuzlu, başka cihaz anahtarıyla doğrulanmaz, PIN kuralları, etkinleştir → arka planda kilit → yanlış/doğru PIN → 5 hatada bekleme (doğru PIN bile reddedilir) → süre sonunda açılma, seçici dönüşü muafiyeti (tek seferlik), kapatınca PIN verisinin silinmesi |
| `ReminderWorkerTest` | 5 | bildirim metni + ertesi gün planı, o gün kayıt varsa bildirim yok, **bildirim izni reddi: çökme yok, plan sürer**, kapalı hatırlatma, iptal |
| `TimeTest` | 6 | hatırlatma gecikmesi (bugün/yarın/tam an), yaz saati ileri/geri (23/25 saatlik gün), tarih seçici ↔ takvim günü 4 saat diliminde (29 Şubat dahil) |
| `SearchNormalizerTest` | 3 | Türkçe büyük/küçük harf ve harf sadeleştirme, LIKE kaçışı |
| `MigrationTest` | 1 | v1 şeması dışa aktarılmış ve kullanılabilir (2. aşama migration testlerinin altyapısı) |
| `AppFlowTest` (Robolectric, gerçek MainActivity + Room + gezinme, tr-TR, 393×852 dp) | 1 | boş durum → alt menüden Yeni Kayıt → metin + ruh hâli → otomatik kayıt → Kaydet → detay → favori → ana sayfa (bugünün ruh hâli, günün en güzel anı, son anılar, fotoğraf küçük resimleri) → Anılarım arama "DENİZ"/sonuç yok/Fotoğraflı filtresi → Takvim → Profil → kilit (kilitliyken içerik yok, yanlış PIN, doğru PIN). 8 ekran görüntüsü. |

Diğer doğrulamalar: `assembleDebug`, `assembleDebugAndroidTest`, `assembleRelease`/`bundleRelease` (R8) başarılı;
geçici anahtarla imzalı AAB `jarsigner -verify` ile doğrulandı; birleşik manifest izinleri incelendi.

### CI'da (emülatör, API 34) — `JournalEndToEndTest`
Kayıt oluştur → detay → favori → ana sayfa → Anılarım arama ("SEMSIYE" → "Şemsiye") → takvim → sil. Sonuç GitHub Actions
"Bugün Ne Oldu? (Android)" iş akışında görülür.

### Elle doğrulanacaklar (gerçek cihaz gerektirir — burada çalıştırılmadı)
- Photo Picker ile galeriden çoklu seçim (sistem arayüzü); büyük (>20 MB) fotoğraf.
- Biyometrik istem (parmak izi/yüz) ve Android Keystore anahtar üretimi (Robolectric'te sahte anahtar kullanıldı).
- Hatırlatmanın gerçek saatte gelmesi, cihaz yeniden başlatma sonrası sürmesi, Android 13+ izin diyaloğu.
- Dışa aktarma/geri yüklemede sistem dosya seçicisi (Drive/indirilenler).
- Küçük ekran (ör. 320 dp) ve en büyük yazı boyutunda taşma kontrolü; TalkBack ile gezinme.
- Release (R8) APK'nın temiz kurulum ve sonraki sürümden güncelleme senaryosu.

Bilinen sınırlamalar: Robolectric `ImageDecoder` desteklemediği için testte Coil BitmapFactory'ye yönlendirildi (uygulama kodu değişmedi).
