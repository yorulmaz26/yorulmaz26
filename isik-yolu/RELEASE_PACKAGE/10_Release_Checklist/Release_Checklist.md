# Yayın kontrol listesi — Prismway (Işık Yolu) 1.9.0

> 23.12.2026: paket adı `com.magiclumossoftware.prismway` oldu, Google Play uygulama içi satın almaları (Reklamsız
> Sürüm, Can Doldurma Paketi) eklendi; AAB mevcut yükleme anahtarıyla imzalandı. Güncelleme adımları:
> `Prismway_Guncelleme_Rehberi.docx` (teslim zipinde ve `11_Final_Report/` içinde).

İşaretli [x] maddeler bu çalışmada yapıldı ve doğrulandı. İşaretsiz [ ] maddeler **senin hesabınla / senin kararınla**
yapılmalı. Hiçbir şey Play Console'a, YouTube'a ya da başka bir platforma yüklenmedi.

## A. Derleme ve imza
- [x] Sürüm 1.9.0 (versionCode 13). Paket adı **`com.magiclumossoftware.prismway`** (kullanıcının isteğiyle; eski
      `com.isikyolu.game` yerine). Play'de **yeni uygulama** olarak oluşturulur; ilk yüklemeden sonra değişmez.
- [x] Hedef API 36 (Android 16). minSdk 26.
- [x] Release APK ve AAB derlendi (R8 küçültme, kaynak küçültme, 6 dil filtresi).
- [x] Yerel (.so) kütüphane yok. 16 KB hizalama doğrulandı.
- [x] **Yükleme anahtarı:** sahibinin mevcut `prismway-upload.jks` anahtarı (sertifika SHA-256 `D2:CA:4F:6B:…:31:AA`). Anahtar ve
      şifresi depoda yok, yalnızca teslim zipinde (`02_IMZA_ANAHTARI_GIZLI`). Play'e yüklenecek dosya:
      `01_Game_Build/AAB/Prismway-IsikYolu-1.9.0-upload-signed-test-ads.aab` (test reklamlı; dahili/kapalı test).
      Yeni paket Play'de yeni uygulama olduğu için bu anahtar ilk yüklemede yeniden kaydolur.
      Sonraki sürümler için anahtarı `~/.gradle/gradle.properties` dosyasına ekle:
  ```
  # ~/.gradle/gradle.properties:
  uploadStoreFile=/home/<sen>/prismway-upload.jks
  uploadStorePassword=…
  uploadKeyAlias=upload
  uploadKeyPassword=…
  ./gradlew :app:bundleRelease   # → app/build/outputs/bundle/release/app-release.aab
  ```
- [ ] Play Console'da **Play App Signing**'i kabul et (yeni uygulamalarda varsayılan).
- [ ] Gerçek AdMob kimliklerini (dördü birlikte) `~/.gradle/gradle.properties` dosyasına yaz:
      `admobAppId`, `admobBanner`, `admobInterstitial`, `admobRewarded`. Verilmezse test kimlikleri kullanılır, gelir
      gelmez.
- [x] Gizlilik politikası adresi derlemede varsayılan: `https://yorulmaz26.github.io/yorulmaz26/prismway/privacy/`. Oyun içindeki "Web'de Aç" seçili
      dilin sayfasını açar (…/tr.html, …/en.html …). Başka adres gerekirse `privacyPolicyUrl=https://…` ver.
- [ ] **AdMob › Gizlilik ve mesajlaşma:** bu uygulama için bir **GDPR (AB/İngiltere/İsviçre) izin mesajı** oluştur ve
      yayımla. İstersen ABD eyaletleri mesajını da ekle.
  - Mesaj yoksa izin formu (UMP) hiç görünmez ve "Reklam Gizlilik Seçenekleri" düğmesi çıkmaz.
  - Google, Ocak 2024'ten beri AEA/İngiltere trafiği için sertifikalı bir izin platformu şart koşuyor.
  - UMP'nin hata ayıklama coğrafyası (EEA) ile dene.
- [ ] **Uygulama içi ürünler** (Play Console › Play ile para kazanma › Ürünler › Tek seferlik ürünler): önce ödeme
      profili (satıcı hesabı) kur, ilk AAB'yi yükle, sonra iki ürünü oluştur ve **Etkinleştir**:
  - `remove_ads`: Reklamsız Sürüm (oyun bunu bir kez alınan, tüketilmeyen ürün olarak işler).
  - `lives_refill`: Can Doldurma Paketi (oyun tüketir; çoklu miktar satın almayı açma).
  - Ürün kimlikleri oluşturulduktan sonra değiştirilemez ve yeniden kullanılamaz.
- [ ] **Lisans testçileri** (Play Console › Ayarlar › Lisans testi): kendi Google hesabını ekle; test kartıyla
      gerçek para ödemeden satın almayı dene (onay, iptal, yavaş kart = bekleyen ödeme, iade).
- [ ] **app-ads.txt:** AdMob'un verdiği satırı Play'de bildirdiğin geliştirici web sitesinin kök dizinine
      (`https://alanadin/app-ads.txt`) koy.

## B. Mağaza girişi (Play Console › Store presence)
- [ ] Varsayılan dil: İngilizce (en-US) ya da Türkçe (tr-TR). Diğer 5 dili "Çeviri ekle" ile ekle.
- [ ] Her dil için `06_Store_Descriptions/<DİL>/` klasöründeki metinleri yapıştır:
      `title.txt`, `short_description.txt`, `full_description.txt`.
- [ ] Simge: `04_PlayStore/App_Icon/app_icon_512.png`.
- [ ] Öne çıkan görsel: `feature_graphic_tr.png` (Türkçe), `feature_graphic_en.png` (diğer diller).
- [ ] Telefon ekran görüntüleri: `04_PlayStore/Phone_Screenshots/<DİL>/` (8 adet). İlk 3'ü oynanış.
- [ ] Tablet ekran görüntüleri: `Tablet_7_Inch/<DİL>/` ve `Tablet_10_Inch/<DİL>/` (her birinde 5 adet).
- [ ] Görsel alternatif metinleri: `store_listing.md` içindeki "alt text" sütunu.
- [ ] Tanıtım videosu:
  1. `trailer_tr_vertical.mp4` / `trailer_en_vertical.mp4` (ya da yatay sürüm) dosyasını YouTube'a "Herkese açık" ya
     da "Liste dışı" olarak yükle.
  2. **Para kazanmayı kapat**, yerleştirmeye izin ver, yaş kısıtlaması koyma.
  3. URL'yi "Preview video" alanına gir. Oynatma listesi ya da kanal bağlantısı olmasın.
- [ ] Kategori: Oyun › Bulmaca. Etiketler: `store_listing.md` içinde.
- [ ] İletişim e-postası (`magiclumossoftware@gmail.com`) ve gizlilik politikası URL'si (`https://yorulmaz26.github.io/yorulmaz26/prismway/privacy/`).

## C. Uygulama içeriği (Play Console › App content)
- [ ] Gizlilik politikası URL'si: `https://yorulmaz26.github.io/yorulmaz26/prismway/privacy/`
  - Yayında (GitHub Pages, `gh-pages` dalı): İngilizce sayfa ve 6 dilin bağlantıları; iletişim `magiclumossoftware@gmail.com`.
  - Metin değişirse: `privacy_policy_<dil>.md` dosyalarını güncelle, `tools/magaza/privacy_site.py` ile üret,
    `gh-pages` dalına gönder.
- [ ] Reklamlar: **Evet**.
- [ ] Reklam kimliği: **Evet** (reklam ve analiz).
- [ ] Uygulama içi satın alma: **Evet** (mağaza girişinde "Uygulama içi satın alma içerir" etiketi çıkar).
- [ ] Veri güvenliği: `Data_Safety_Form.md` yanıtları (§5 satın almalar).
- [ ] İçerik derecelendirmesi (IARC): `Content_Rating_and_Audience.md`.
- [ ] Hedef kitle: 13+ (öneri; açıklaması aynı dosyada).
- [ ] Ön plan hizmeti beyanı sorulursa: oyun ön plan hizmeti kullanmaz.

## D. Test
- [x] 169 otomatik test geçti, 0 hata, 4 atlandı (ayrıntı: `08_Test_Reports/Test_Report.md`). Satın alma mantığı
      (`ShopTest`, 9 test) ve arayüzü (`PurchaseUiTest`, 5 test) sahte faturalandırmayla denendi; gerçek satın alma
      yapılmadı.
- [x] 6 dilde ekran ve pencerelerde metin taşması yok (`LocalizedUiTest`; Premium sekmesi, reklamsız Ayarlar ve
      gizlilik penceresi dahil).
- [ ] **Gerçek cihazda kısa deneme** (bu ortamda emülatör ya da cihaz yok):
  - ilk açılış dili,
  - Ayarlar'dan dil değiştirme,
  - can sayacı ve saat değiştirme,
  - test reklamları ("Test Ad" etiketi),
  - AB'de izin formu,
  - Play'den (dahili test kanalı) kurulan sürümde lisans testçisi hesabıyla iki ürünü satın alma, "Satın Alımları Geri
    Yükle", iade sonrası reklamların geri gelmesi.
- [ ] Dahili test kanalında birkaç kişiyle 1–2 gün oynatma.
- [ ] Kişisel geliştirici hesabı 13.11.2023'ten sonra açıldıysa: üretime çıkmadan önce **en az 12 testçiyle, aralıksız
      en az 14 gün süren kapalı test** zorunlu (Play Console Yardım, "App testing requirements for new personal
      developer accounts").

## E. İsim ve marka
- [x] İngilizce ad: **Prismway**. Türkçe ad korundu. Araştırma: `02_Game_Name_Research`.
- [ ] Tescil başvurusundan önce bir marka vekilinden görüş al (EUIPO/WIPO/TÜRKPATENT bu ortamda sorgulanamadı;
      komşu marka "PRISM: LIGHT THE WAY").
- [ ] Sosyal medya kullanıcı adlarının (@prismway…) uygunluğunu kontrol et.

## F. Yayın sonrası
- [ ] Sosyal medya CTA sürümlerini ("Hemen Oyna!", "Play Now!") **oyun yayına girdikten sonra** paylaş.
- [ ] Google Mobile Ads SDK v25'in kullanımdan kalkma tarihi 30.06.2027: o tarihten önce GMA Next-Gen SDK'ya geç.
- [ ] Play Faturalandırma Kitaplığı 9: yeni sürüm ve güncellemeler için son tarih 31.08.2028 (Google'ın kullanımdan
      kaldırma tablosu). O tarihten önce kitaplığı yükselt.
