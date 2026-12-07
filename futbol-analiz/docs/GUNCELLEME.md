# Günlük veri güncellemesi

Uygulama (Android APK ya da statik web çıktısı) verilerini sunucu gerekmeden her gün kendiliğinden günceller.
Veriyi GitHub Actions üretir ve depodaki herkese açık `futbol-analiz-veri` dalında yayımlar; uygulama bu dalın
`manifest.json` dosyasını okur, daha yeni bir paket varsa indirir, doğrular ve kullanır. CI'da API anahtarı
yoktur: tek veri kaynağı football-data.co.uk'tur (bkz. [VERI_KAYNAKLARI.md](VERI_KAYNAKLARI.md)).

> Sistem olasılık tahmini üretir; kesin sonuç iddia etmez ve **bahis tavsiyesi değildir**.

## 1. Uçtan uca akış

```
football-data.co.uk  (sonuçlar, fikstür, oranlar; CSV)
        │
        ▼  her gün 03:17 UTC (06:17 TSİ) · elle "Run workflow" · bu iş akışı dosyası değişince
GitHub Actions: "Futbol Analiz günlük veri"  (.github/workflows/futbol-analiz-veri.yml, ubuntu-24.04)
   ├─ PostgreSQL 16 servisi  ◄── önceki çalıştırmanın durumu (actions/cache: backend/data + pg_dump)
   ├─ python -m futbol_analiz daily-update
   │     init-db → collect-odds (ilk kurulumda ingest) → features → [tam hat] → train-live
   │     → export-snapshot → pack-bundle
   ├─ varsayılan dalda: futbol-analiz-veri dalına tek commit olarak zorla it
   │     (başka dalda ya da "Yayımla" kapalıyken: deneme, 3 gün saklanan Actions yapıtı)
   └─ pg_dump + durum önbelleğini kaydet (hat başarılıysa, yayından bağımsız; eski önbellekler silinir)
        │
        ▼
futbol-analiz-veri dalı (herkese açık)
   manifest.json · bundles/fa-<DAMGA>.tar.gz (güncel + bir önceki) · README.md
        │  https://raw.githubusercontent.com/<sahip>/<depo>/futbol-analiz-veri/manifest.json
        │  (CORS: *, önbellek ~5 dk)
        ▼
Uygulama (Ayarlar › Güncellemeler)
   manifest → paketi indir → boyut + SHA-256 → gzip aç → tar oku → meta/leagues denetimi
   → IndexedDB'de yeni yuva → etkin paketi tek işlemde çevir → eski yuvayı sil
```

Paket biçimi ve `manifest.json` alanları: [API.md §9](API.md). Paket, `export-snapshot` çıktısının (≈ 1.240 JSON
dosyası) deterministik gzip'li tar arşividir; gerçek veriyle ≈ 9 MB (açılmış ≈ 42 MB).

## 2. Her gün ne çalışır, haftada bir ne çalışır

| Adım | Günlük hat (`daily`) | Tam hat (`full`) |
|---|---|---|
| Veri toplama | `collect-odds`: güncel sezon sonuçları/oranları + fikstür | aynı; veritabanı boşsa (ilk kurulum) tüm ligler ve sezonlar `ingest` ile indirilir |
| Özellikler (`features`) | yeniden üretilir (Elo ayarı yalnızca `elo_params.json` yoksa) | aynı |
| `model-a-oos` → `odds-research` → `odds-oos` → `model-b-backtest` | çalışmaz (önceki tam hattın çıktıları kullanılır) | çalışır |
| Canlı modeller (`train-live`) | her gün | her gün |
| `export-snapshot` + `pack-bundle` | her gün | her gün |

Tam hat şu durumlarda çalışır: **Pazartesi** (UTC) günü yapılan her çalıştırma, elle tetiklemede **"Tam yeniden
hesaplama"**, durum önbelleği boşken (ilk kurulum) ya da gerekli geriye dönük test dosyalarından biri eksikken
(`daily-update` bunu kendisi denetler). Hat türü `manifest.json` dosyasındaki `pipeline` alanında görünür.

Sonuçları:
* **Gelecek maçlar** her gün güncel oranlarla ve yeniden eğitilmiş canlı modellerle analiz edilir.
* **Yeni oynanmış maçlar**, football-data.co.uk sonucu yayımladıktan sonraki ilk çalıştırmayla listede görünür; bu maçların örneklem dışı analizi ("modeller bu maçta ne
  demişti") ancak sonraki tam hatta üretilir. Anlık görüntüdeki oynanmış maç analizleri, örneklem dışı tahmini
  olan en yeni maçlardır.
* **Doğrulama** ve **Örüntüler** sayfaları (geriye dönük test, oran araştırması) haftada bir güncellenir.

Süre: günlük hat tam hattan çok daha kısadır (en uzun adımlar çalışmaz). Tam hat ve ilk kurulum (önbellek boş:
tüm veri indirilir) ≈ 1,5–2,5 saat sürer; iş için üst sınır 330 dakikadır. Çalıştırma özeti (Actions › çalıştırma ›
Summary) her adımın süresini, sürümü, veri kesim tarihini ve paket boyutunu gösterir.

## 3. Etkinleştirme

1. **İş akışı dosyalarını deponun varsayılan dalına birleştirin.** Zamanlanmış çalıştırmalar yalnızca varsayılan
   daldaki iş akışı dosyasından başlar. Dosyayı içeren ilk birleştirme (itme) hemen bir çalıştırma başlatır: önbellek
   boş olduğundan ilk kurulum yapılır (≈ 1,5–2,5 saat) ve sonunda `futbol-analiz-veri` dalı oluşturulur.
2. **Actions açık olmalı** (Settings › Actions › General) ve GitHub'ın kendi eylemlerine (`actions/checkout`,
   `actions/setup-python`, `actions/cache`, `actions/upload-artifact`) izin verilmelidir. Gizli değişken gerekmez;
   iş akışı `GITHUB_TOKEN` için gereken izinleri (`contents: write`, `actions: write`) kendisi ister.
3. Tüm dalları kapsayan bir **dal koruma kuralı / ruleset** zorla itmeyi engelliyorsa `futbol-analiz-veri` dalını
   kapsam dışı bırakın (dal her yayında tek commit olarak yeniden yazılır).
4. Uygulamanın varsayılan manifest adresi
   `https://raw.githubusercontent.com/yorulmaz26/yorulmaz26/futbol-analiz-veri/manifest.json`'dur. CI'da derlenen
   APK bu adresi derlendiği deponun adıyla alır (`NEXT_PUBLIC_UPDATE_URL`); çatallanan (fork) bir depo kendi
   dalını kullanır.

Başka bir daldaki itme (bu dosya değiştiğinde) **deneme çalıştırmasıdır**: hiçbir şey yayımlanmaz, üretilen yayın
dizini `futbol-analiz-veri-deneme` yapıtı olarak 3 gün saklanır.

## 4. Elle tetikleme

GitHub › **Actions** › **"Futbol Analiz günlük veri"** › **Run workflow**:

* **Branch**: varsayılan dal (yalnızca varsayılan dalda yayımlanır; başka dal = deneme).
* **Tam yeniden hesaplama**: örneklem dışı tahminleri, oran araştırmasını ve geriye dönük testi de yeniden üretir
  (≈ 1,5–2,5 saat). İşaretlenmezse günlük hat çalışır (Pazartesi ise yine tam hat).
* **Yayımla**: kapatılırsa yalnızca deneme çıktısı (yapıt) üretilir.

Her dalda aynı anda tek çalıştırma olur (`concurrency: futbol-analiz-veri-<dal>`); yenisi öncekinin bitmesini
bekler, bekleyen birden çok çalıştırmadan yalnızca en yenisi kalır. Başka daldaki deneme çalıştırmaları varsayılan
daldaki yayını bekletmez.

Yerel deneme (veritabanı ve modeller hazırken):

```bash
cd futbol-analiz/backend
python -m futbol_analiz daily-update --snapshot-out /tmp/fa-snapshot --publish-dir /tmp/fa-yayin [--full]
# yalnızca paketleme (var olan bir anlık görüntüden):
python -m futbol_analiz pack-bundle --snapshot /tmp/fa-snapshot --out /tmp/fa-yayin
```

## 5. Uygulamada kullanım (Ayarlar › Güncellemeler)

* **Kullanılan veri**: *Gömülü veri* (APK ile gelen), *İndirilen güncelleme* ya da *Canlı sunucu*; ayrıca verinin
  üretim zamanı, son oynanmış maç tarihi, indirilen paket, sunucudaki son paket ve son denetimin sonucu.
  Gömülü ve indirilen veriden hangisi daha yeniyse (`generated_at`) o kullanılır; indirilen paket etkinken tüm
  dosyalar ondan okunur, gömülü dosyalarla karıştırılmaz.
* **Verileri otomatik güncelle** (varsayılan açık): uygulama açıldığında ve yeniden öne geldiğinde, son denetimin
  üzerinden 20 saat geçtiyse sessizce denetler; daha yeni paket varsa indirir, doğrular ve kurar, ardından
  "Veriler güncellendi" bildirimini gösterir. Hiç veri yoksa (gömülü anlık görüntüsüz CI APK'sının ilk açılışı)
  hemen denetler. Canlı sunucu kullanılırken denetlenmez.
* **Şimdi güncelle**: elle denetim ve kurulum; ilerleme gösterilir (indiriliyor %, doğrulanıyor, açılıyor,
  kaydediliyor).
* **Gömülü veriye dön**: indirilen paketi siler; otomatik güncelleme açıksa daha yeni veri bir sonraki denetimde
  yeniden indirilir. Gömülü anlık görüntüsü olmayan bir derlemede (CI APK'sı) veri yeniden indirilene kadar
  gösterilemez; otomatik güncelleme açıksa hiç veri kalmadığı için hemen yeniden indirilir.
* **Gelişmiş: güncelleme adresi**: başka bir manifest adresi (http/https) girilebilir; boş bırakılırsa ya da
  "Varsayılana dön" ile varsayılan kullanılır. Kendi sunucunuzda yayın dizinini (`manifest.json`, `bundles/`)
  sunuyorsanız sunucu `Access-Control-Allow-Origin` başlığı vermelidir (uygulamanın kökeni `https://localhost`).

Güvenlik ve sağlamlık: paket boyutu ve SHA-256'sı manifestle, `meta.json` (`data_mode = "snapshot"`,
`generated_at` manifestle aynı) ve `leagues.json` içerikle karşılaştırılır. Dosyalar yeni bir IndexedDB yuvasına
yazılır ve etkin paket ancak hepsi yazıldıktan sonra çevrilir: başarısız bir güncelleme mevcut veriyi bozmaz,
hata yalnızca bu kartta gösterilir. Manifestteki `min_app_version` yüklü sürümden yeniyse paket kurulmaz ve
"Yeni veri paketi bu uygulama sürümüyle uyumsuz" uyarısı çıkar. Her güncelleme ≈ 9 MB indirir.

**Yeni APK bildirimi**: manifestteki `app.version` yüklü sürümden yeniyse kartta "Yeni uygulama sürümü yayımlandı"
görünür; **APK'yı indir** doğrudan dosyayı, **Sürüm sayfası** GitHub sürümünü açar (APK'nın SHA-256'sı da yazılır).

## 6. APK güncellemeleri

* `.github/workflows/futbol-analiz-apk.yml` her `futbol-analiz/**` değişikliğinde APK derler ve Actions yapıtı
  olarak yükler. CI APK'sına anlık görüntü gömülmez; uygulama ilk açılışta verileri güncelleme adresinden indirir.
* **Yayın anahtarı gizli değişkenleri tanımlıysa** ve çalıştırma varsayılan daldaysa APK ayrıca
  **`futbol-analiz-v<sürüm>`** GitHub sürümü olarak yayımlanır (APK + `.sha256`; depodaki diğer projelerin
  sürümlerini etkilememek için "en son sürüm" olarak işaretlenmez). Günlük veri iş akışı en yeni
  `futbol-analiz-v*` sürümünü `manifest.app` olarak yayımlar; uygulama yeni sürümü bu yayından sonraki ilk
  denetiminde (otomatik denetim en çok 20 saatte bir; ya da **Şimdi güncelle**) bildirir. Hemen duyurmak için veri
  iş akışını elle tetikleyin.
* Yeni sürüm için `mobile/package.json` ve `frontend/package.json` içindeki `version` birlikte artırılmalıdır
  (iş akışı ikisi farklıysa sürüm yayımlamaz). Sürüm artırılmazsa aynı sürümün dosyaları üzerine yazılır ve
  uygulama bildirim göstermez.
* **Yayın anahtarı oluşturma** (bir kez, depo dışında):
  ```bash
  futbol-analiz/mobile/scripts/make-release-keystore.sh            # varsayılan: ~/anahtarlar/cift-model-futbol-release.jks
  ```
  Betik anahtar deposunu üretir (depo içine yazmayı reddeder) ve GitHub'a girilecek dört gizli değişkeni yazdırır:
  `FA_KEYSTORE_BASE64`, `FA_KEYSTORE_PASSWORD`, `FA_KEY_ALIAS`, `FA_KEY_PASSWORD` (Settings › Secrets and
  variables › Actions › New repository secret). Anahtar dosyasını ve şifreyi yedekleyin: kaybolursa aynı
  uygulamaya güncelleme yayımlanamaz.
* **Gizli değişkenler yoksa** CI APK'ları debug anahtarıyla imzalanır ve GitHub sürümü yayımlanmaz. GitHub Actions
  her çalıştırmada yeni bir debug anahtarı üretir; Android bir uygulamayı yalnızca aynı anahtarla imzalı bir APK ile
  günceller. Farklı anahtarla imzalı bir APK'yı kurmadan önce eski uygulamayı **kaldırmanız** gerekir (ayarlar ve
  indirilen veri silinir; veri bir sonraki açılışta yeniden indirilir). Debug sürümden yayın anahtarlı sürüme geçiş
  de bir kerelik kaldırma gerektirir.

## 7. Gizlilik, lisans ve sorumluluk

* Depo herkese açık olduğundan **`futbol-analiz-veri` dalı ve paketler de herkese açıktır.** Paketler kişisel veri
  ya da API anahtarı içermez; football-data.co.uk verisinden türetilmiş analizleri ve bu kaynaktaki oran değerlerini
  (şirket bazında erken/kapanış oranları, piyasa ortalaması, marjsız piyasa olasılıkları, benzer maçların oranları)
  içerir. Ham CSV dosyaları yayımlanmaz.
* Kaynak: football-data.co.uk (verileri ücretsiz yayınlar, doğruluk garantisi vermez). Bu dal kişisel, ticari
  olmayan kullanım içindir; ticari kullanım ya da yeniden dağıtım için kaynağın koşullarını kendiniz denetleyin.
* Uygulama güncelleme için yalnızca manifest ve paket adreslerine `GET` isteği yapar; kullanıcı verisi göndermez.
  Barındırıcı (raw.githubusercontent.com) her web isteğinde olduğu gibi IP adresini ve tarayıcı bilgisini görür.
* Depo özel (private) yapılırsa raw adresleri kimlik doğrulaması ister ve uygulama indiremez; bu durumda yayın
  dizinini herkese açık başka bir adreste sunun ve uygulamada adresi değiştirin.
* Olasılık tahminidir, bahis tavsiyesi değildir. Oran örüntüleri geçmişte gözlenen ilişkilerdir; gerçek veride
  doğrulanan örüntü sayısı şu an 0'dır (bkz. [DOGRULAMA.md](DOGRULAMA.md)).

## 8. Sınırlar ve sorun giderme

* **60 gün kuralı**: herkese açık depolarda 60 gün boyunca depoda etkinlik olmazsa GitHub zamanlanmış iş akışlarını
  devre dışı bırakır. Actions › "Futbol Analiz günlük veri" sayfasında uyarı görürseniz **Enable workflow** ile
  yeniden açın.
* **Önbellek**: 7 gün kullanılmayan önbellekler silinir (depo başına toplam sınır da vardır, varsayılan 10 GB).
  Durum önbelleği silinmişse sonraki çalıştırma ilk kurulumu yapar (≈ 1,5–2,5 saat, tam hat). Önbellekler dala
  bağlıdır: başka bir daldaki deneme varsayılan dalın önbelleğini okuyabilir, tersi olmaz.
* **Yayın gecikmesi**: raw.githubusercontent.com dosyaları ≈ 5 dakika önbellekte tutar; yeni yayın uygulamaya
  birkaç dakika gecikmeyle yansıyabilir. GitHub zamanlanmış çalıştırmaları yoğunlukta gecikebilir.
* **Kaynağın güncellenme sıklığı**: football-data.co.uk dosyalarını sürekli değil, belirli aralıklarla günceller
  (erken oranlar hafta sonu maçları için Cuma, hafta içi maçları için Salı öğleden sonra; sonuçlar maçlardan sonra).
  Bu yüzden "son oynanmış maç" tarihi birkaç gün aynı kalabilir; yine de her gün yeni bir paket yayımlanır.
* **Bağımlılıklar**: `requirements.txt` alt sınırlarla yazılıdır; CI her çalıştırmada en güncel uyumlu sürümleri
  kurar (sürümler günlükte yazılır). Yeni bir kütüphane sürümü hattı bozarsa `requirements.txt`'ye üst sınır ekleyin.
* **Çalıştırma başarısız olduysa**:
  1. Yayın yalnızca hat başarıyla bitince yapılır: başarısız çalıştırmada `futbol-analiz-veri` değişmez, uygulamalar
     önceki veriyi kullanmaya devam eder.
  2. Çalıştırma özetine ve günlüğe bakın: `daily-update` her adımı `==> adım` / `<== adım (N sn)` ile yazar,
     başarısız adım `!! <adım> başarısız` satırıyla görünür.
  3. Ağ ya da kaynak kaynaklı geçici hatalarda (football-data.co.uk'a erişilemedi vb.) **Re-run failed jobs** ya
     da ertesi günün çalıştırmasını bekleyin.
  4. `pack-bundle` "yayındaki veri daha yeni" gerekçesiyle reddettiyse (çıkış kodu 2) üretilen veri yayındakinden
     eskidir; yayın dalını kim/ne değiştirdi denetleyin. Yayın dalı bozulduysa ya da elle düzenlendiyse dalı silin:
     sonraki çalıştırma yeniden oluşturur (uygulamalar yalnızca daha yeni veriyi kurar).
  5. Durum bozulduysa Actions › **Caches** altındaki `fa-state-v1-…` önbelleklerini silin ve iş akışını elle
     çalıştırın: ilk kurulum baştan yapılır.
  6. "PostgreSQL sürümü" hatası: döküm PostgreSQL 16 istemcisiyle alınıp geri yüklenir; `runs-on: ubuntu-24.04` ve
     `services.postgres.image: postgres:16` birlikte değiştirilmelidir (sonra önbellekleri silin).
