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

## 2. aşama (1.1.0)

### Otomatik testler — `./gradlew :app:testDebugUnitTest` → **126/126 geçti** (Robolectric, JVM)

| Test sınıfı | Sayı | Kapsam |
|---|---|---|
| `MigrationTest` | 3 | v1 → v2 migration şema doğrulaması (Room `MigrationTestHelper`), gerçek açılış yolunda otomatik DB yedeği, temiz kurulumda yedek alınmaması |
| `VoiceNoteTest` | 11 | Kayıt başlat/durdur, en kısa süre, süre/boyut sınırı, ses odağı kaybı, arka plana geçişte kaydın korunması, yeniden kaydetme, silme, izin reddi akışı (sahte kayıt motoru) |
| `VideoAttachmentTest` | 10 | Desteklenen/desteklenmeyen MIME, 1 GB sınırı, büyük video onayı, ilerleme, küçük resim hatası, silme/temizlik, en çok 5 video |
| `OnThisDayTest` | 5 | Aynı ay-gün eşleşmesi, bu yılın hariç tutulması, 1970 öncesi tarih, 29 Şubat'ın artık olmayan yılda 28 Şubat'ta gösterilmesi |
| `TimeCapsuleTest` | 10 | Mühürlü içeriğin gizlenmesi, tarih kuralları, açılış günü değiştirme, açılma, bildirim bir kez, yeniden planlama |
| `LifeEventTest` | 11 | Yıl dönümü hesabı (29 Şubat dahil), özel kategori, kapak değiştirme/silme, kayıt bağlama, takvim olayları |
| `StatsTest` | 8 | Boş veri, seri (ay/yıl/artık gün sınırları, dün biten seri), ruh hâli eşiği, aylık/yıllık sayım, taslak hariç, yalnızca IMAGE fotoğraf sayılır |
| `MemoryBookTest` | 7 | Kapak + sayfalara bölünen uzun metin, fotoğraf küçültme (inSampleSize, en uzun kenar ≤ 1000 px), kayıp/bozuk fotoğraf, ilerleme, iptalde yarım dosyanın silinmesi, seçim/dönem/favori filtresi, SAF ile kaydetme |
| `BackupV2Test` | 6 | v2 gidiş-dönüş (foto, video + küçük resim, ses, kapsül, olay, kategori, bağlantı), değiştirmede eski dosyaların silinmesi, birleştirmede kategori adı eşleştirme, **v1 yedeğinin içe aktarılması**, bilinmeyen medya türü / eksik küçük resim / hatalı tarih reddi |
| `Stage2ScreensTest` | 1 | Gerçek MainActivity ve gezinmeyle 12 ekran görüntüsü (`app/build/ui-screenshots/stage2_*`) + erişilebilirlik: buton etiketleri birleştirilmiş semantik ağaçta |
| `AppFlowTest` (güncellendi) | 1 | İstatistik ve PDF anı kitabı ekranları akışa eklendi |
| 1. aşama testleri | 54 | Gerilemesiz geçti (yedek v1 davranışı, DAO, kilit, editör, hatırlatma, arama) |

Ekran görüntüleriyle bulunan ve düzeltilen sorun: kapsül/olay ekleme butonlarının (Material 3 ExtendedFAB) metni ekran
okuyucuya kapalıydı → açık etiket verildi.

### CI'da (emülatör, API 34)

- `JournalEndToEndTest` ve **`MemoryBookPdfTest`** (gerçek `PdfDocument` çıktısı, `PdfRenderer` ile sayfa sayısı ve A4 boyutu):
  953bd9e commit'inde **geçti**. Robolectric `PdfDocument`'in yerel kodunu çalıştıramadığı için gerçek PDF yazımı yalnızca burada doğrulanır.
- Aynı koşuda birim testi işi Maven Central'ın 429 (Too Many Requests) yanıtı yüzünden bağımlılık indirirken düştü (kod hatası değil).
- Release AAB: yerelde `bundleRelease` (R8 + kaynak daraltma) başarılı, imzasız.

### Elle doğrulanacaklar (gerçek cihaz gerektirir — burada çalıştırılmadı)

1. **1.0.0 → 1.1.0 güncellemesi**: 1.0.0 kurulu cihaza 1.1.0 yükleyin; kayıtlar ve fotoğraflar korunmalı, `db-backups` klasöründe yedek oluşmalı.
2. **Mikrofon**: gerçek kayıt kalitesi, izin reddi/kalıcı ret → Ayarlar yönlendirmesi, kayıt sırasında arama gelmesi (ses odağı), 15 dk sınırı.
3. **Video**: farklı üreticilerin MP4/HEVC/WebM dosyaları, 200 MB üstü uyarı, 1 GB sınırı, küçük resim üretimi (`MediaMetadataRetriever` cihaza bağlı), ExoPlayer ile oynatma.
4. **Zaman kapsülü bildirimi**: açılış günü 09:00'dan sonra bildirim (WorkManager; Doze nedeniyle gecikebilir), cihaz yeniden başlatıldıktan sonra.
5. **PDF**: yüzlerce kayıt ve fotoğraflı bir yılın bellek/süre davranışı (düşük RAM'li cihaz), Google Drive / Dosyalar / farklı PDF okuyucularda görünüm ve Türkçe karakterler, Sharesheet ile paylaşım.
6. **Yedek**: büyük (GB düzeyinde) videolu yedeğin dışa/içe aktarılması ve boş alan yetersizliği mesajı.
7. **TalkBack**: yeni ekranlarda (istatistik grafikleri, ses oynatıcı kaydırıcısı, kapsül geri sayımı) gerçek ekran okuyucu ile gezinme.

### Bilinen sınırlamalar

- PDF'te video ve ses gömülemez; yalnızca "bu anıda video/ses var" notu düşülür. Fotoğraflar Android PDF motorunda kayıpsız
  sıkıştırıldığından fotoğraflı PDF'ler büyük olabilir (her anıdan en çok 2 fotoğraf, en uzun kenar 1000 px).
- Uygulama arayüzü şu an yalnızca Türkçedir; PDF tarihleri cihaz diline göre biçimlenir (çoklu dil 3. aşamada).

## 3. aşama (2.0.0 / versionCode 3)

Ortam: Linux, JDK 21, Android SDK 36, Node 20, Firebase Emulator Suite. Gerçek Firebase projesi, Play Console ve AI
sağlayıcı anahtarı **yok**; bu nedenle aşağıdaki sonuçlar sahte/emülatör ortamındadır (bkz. stage3/KNOWN_LIMITATIONS.md).

### Android — `./gradlew :app:testDebugUnitTest` → **178/178 geçti** (2. aşama sonunda 120)

| Yeni sınıf | Test | Kapsam |
|---|---|---|
| `SyncEngineTest` | 10 | ilk yedeklemenin ikinci cihazda tam geri yüklenmesi, çevrimdışı→çevrimiçi veri kaybı olmaması, bağlantı kopunca yeniden denemede çift kayıt olmaması, yarım kalan yüklemenin aynı oturumla devam etmesi, kota aşımında yerel verinin korunması, eşzamanlı düzenlemenin çakışmaya dönüşmesi (benimkini/onlarınkini/ikisini de tut), tombstone ile silmenin yayılması ve düzenleme–silme çakışması, iki cihazda aynı düzenlemenin çakışma sayılmaması, sıfırlamada yerel verinin kalması |
| `PremiumManagerTest` | 16 | yapılandırma yoksa BillingClient hiç oluşturulmaz; teklifler ve fiyatlar Play'den gelir, hatalar bildirilir; satın almadan önce giriş, karma hesap kimliği (sunucuyla aynı), yetki yalnızca sunucu doğrulamasından sonra; giriş iptali, bekleyen ödeme, kullanıcı iptali, sunucunun etkin saymaması, başka hesaba bağlı jeton; yeni cihazda geri yükleme / geri yüklenecek yok / zaten sahip; iade veya süre bitiminde Premium biter, veriye dokunulmaz; ek süre ve iptal edilmiş-süresi-dolmamış durumda Premium sürer; çıkışta önbellek temizlenir |
| `AiAssistantTest` | 14 | yalnızca onay verilen alanların gönderilmesi (ruh hâli ayrı onaylı), kullanılabilir veri yoksa ağa çıkmadan durma, sınırlar içinde en yeni kayıtlar ve uzun metin kısaltma, kaynağa dayanmayan/bilinmeyen kimlikli önerilerin atılması, onaysız/yapılandırmasız/Premium'suz istekte sunucunun hiç çağrılmaması, boş dönemde üretim yapılmaması, taslak ve dönem dışı kayıtların hariç tutulması + kaynak bağlantıları + önbellek, arama hataları, onay geri alınınca istek engeli, editör yardımcılarının yalnızca kullanıcının seçtiğini uygulaması |
| `TelemetryTest` | 3 | varsayılan kapalı (hiçbir şey gönderilmez), açılınca yalnızca izin listesindeki değerler, kapatınca durma; çökme raporu izni analitikten bağımsız |
| `ThemeContrastTest` | 2 | 5 temanın tüm metin/yüzey çiftleri WCAG AA (4,5:1), Premium bitince klasik temaya dönüş |
| `LocalizedScreensTest` | 6 | **tr, en, de, fr, it, es** — 320 dp dar ekranda Ana sayfa, Profil, Premium, AI, Tema, Bulut, Veri yönetimi, Gizlilik, İstatistikler, Anı kitabı gezilir; görünen her metnin düzeni alınıp kırpılma/üç nokta aranır; abonelik süre etiketleri ve PIN çoğulları; anı kitabı PDF'i her dilde üretilir; Türkçe kullanıcı içeriğinin çevrilmeden kaldığı doğrulanır. Ekran görüntüleri: `app/build/ui-screenshots/i18n_*` |
| `AppFlowTest` (genişletildi) | 1 | bulut/Premium/AI yapılandırılmamışken uygulamanın yerel çalışması ve dürüst "bu sürümde kullanılamıyor" metinleri |

Dil testi ilk çalıştırmada gerçek hatalar buldu ve düzeltildi: alt menüde "Ana Sayfa", "Neuer Eintrag", "Erinnerungen",
"Nouvelle note", "Nueva entrada" kırpılıyordu (etiket artık küçülerek sığar; uzun çeviriler kısaltıldı). Dil belirtmeyen
iki eski test İngilizce kaynakla çalışmaya başlamıştı; Robolectric varsayılanı tr-TR yapıldı.

### Backend (`backend/`)

| Komut | Sonuç | Kapsam |
|---|---|---|
| `functions: npx jest` | **34/34** | Play doğrulama: bilinmeyen ürün/jeton, doğrulayıp hesaba bağlama ve sunucuda acknowledge, aynı hesapta idempotent geri yükleme, başka hesaba bağlı jetonun reddi (IDOR), bekleyen ödemenin Premium vermemesi, acknowledge hatasında yetkinin korunması. RTDN: ek süre → askı, iade (voided) ile yetki kaldırma, iptalde süre sonuna kadar Premium, bilinmeyen ürün. AI: kaynağa dayalı öneriler, onay+Premium şartı, veri yoksa üretim yok, aylık kota ve hata/zaman aşımı/rette kota iadesi, girdi doğrulama, istemde tanı yasağı ve yalnızca seçili alanlar. Diğer: loglarda içerik/ham kimlik olmaması, hesap silmede yakın zamanda giriş şartı |
| `rules-tests` (Firestore + Storage emülatörü) | **14/14** | sahip kendi verisini okur/yazar; başkasının ağacı ve medyası okunamaz/yazılamaz (IDOR); oturumsuz erişim yok; `rev` her yazmada +1 (eski sürümle üzerine yazma = çakışma); sunucu zaman damgası; fiziksel silme yok (tombstone); izinsiz koleksiyon/aşırı büyük metin reddi; `private/*` istemciden yazılamaz; purchaseTokens kapalı; dosya tür/ad/boyut denetimi; ücretsiz 1 GB kota |
| `deleteAccount.int.test` — `firebase emulators:exec` ile (Auth + Firestore + Storage emülatörü) | **4/4** | hesap silme Firestore ağacını, jetonları, Storage dosyalarını ve Auth kullanıcısını kaldırır, diğer kullanıcılara dokunmaz; kısmi hatadan sonra tekrar çağrı başarılı (idempotent); eşzamanlı isteklerde bir jeton yalnızca tek hesaba bağlanır; eşzamanlı AI isteklerinde kota aşılmaz |

### Derleme

- `./gradlew :app:bundleRelease` (R8 + kaynak daraltma) başarılı: `app-release.aab` 13,7 MB, **imzasız**
  (`keystore.properties` sizde). `google-services.json` olmadan derlendi → bulut/Premium/AI kapalı sürüm.
- Birleşik release manifesti: INTERNET, ACCESS_NETWORK_STATE, POST_NOTIFICATIONS, RECORD_AUDIO, alarm izinleri;
  AD_ID, reklam servisleri, install referrer kaldırıldı (PLAY_DATA_SAFETY.md ile uyumlu).

### Elle / gerçek ortamda doğrulanacaklar (burada çalıştırılmadı)

- Gerçek Firebase projesinde Google ile giriş, yedekleme, ikinci cihazda geri yükleme, çakışma ekranı.
- Play lisans test hesabıyla: abonelik, ücretsiz deneme, bekleyen ödeme, iptal, ek süre, askı, iade, geri yükleme;
  fiyatların 6 dilde ve farklı para birimlerinde doğru görünmesi.
- Gerçek AI yanıtlarının kalitesi, gecikmesi ve "AI tarafından oluşturuldu" etiketiyle görünümü.
- Firebase Console'da analitik/çökme raporlarının yalnızca izin verilince geldiği.
- Sistem ayarlarından uygulama dilini değiştirme (Android 13+), RTL olmayan 6 dilde büyük yazı tipi (%130+).
