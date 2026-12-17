# V3 performans raporu

Bu rapor V3 sözleşmesinin "Performans" maddesi için ölçümle yapılan
iyileştirmeleri belgeler. Uydurma kullanıcı istatistiği yoktur. Yayınlanmış
sürüme ait gerçek kullanıcı ölçümü (çökme/performans telemetrisi) **yoktur**;
bu nedenle aşağıdaki sayılar tekrarlanabilir bir benchmark'tan gelir.

## Ölçüm yöntemi

- Benchmark: `test/perf/wardrobe_benchmark_test.dart`. Uygulamanın **gerçek
  depo yöntemleri** (WardrobeRepository, OutfitRepository, CalendarRepository,
  HomeSummaryReader, WardrobeV2Repository, SyncEngine) dosya tabanlı SQLite
  veritabanında çalıştırılır.
- Veri (sabit tohumlu rastgele): n kıyafet (%80 fotoğraf kaydı, %6 arşiv),
  kıyafet başına 0–12 (ort. 6) giyilme kaydı 2 yıla yayılmış, n/4 kombin
  (3–4 parça), 2 yıl + 60 gün günlük takvim planı; ayrıca aynı veritabanında
  başka bir kullanıcının n/2 boyutlu verisi (sahip filtresinin gerçekçi
  olması için). n = 5000'de ≈30.000 giyilme ve ≈4.400 kombin parçası vardır.
- Her işlem 1 ısınma + 5 koşu; **medyan** ms. Tam senkron taraması 1 ısınma +
  2 koşu (uzun sürdüğü için).
- Komut:

  ```
  flutter test test/perf/wardrobe_benchmark_test.dart \
    --dart-define=BENCH_SIZES=500,2000,5000 --dart-define=BENCH_RUNS=5 \
    --dart-define=BENCH_OUT=build/bench.json
  ```

  Varsayılan koşu (CI dahil) n = 200 ile kısa bir duman testidir.

### Ortam (dürüst beyan)

- Linux CI/geliştirme kapsayıcısı, Intel Xeon @ 2.10 GHz, 4 çekirdek, 15 GB
  RAM, Dart VM (JIT, `flutter test`), masaüstü SQLite.
- **Gerçek telefon değildir.** Orta/düşük donanımlı Android cihazda AOT
  derlemesi ve flash depolama ile mutlak süreler farklı olur (genellikle daha
  yavaş disk, daha yavaş CPU). Oranlar (önce/sonra) yol göstericidir.
- "Önce" ölçümü sırasında aynı makinede başka işler de çalışıyordu (yük
  ortalaması ≈2); ±%20'ye kadar farklar gürültü sayılmalıdır.

## Önce / sonra (medyan ms)

| İşlem (gerçek yöntem) | n=500 önce | n=500 sonra | n=2000 önce | n=2000 sonra | n=5000 önce | n=5000 sonra |
|---|---:|---:|---:|---:|---:|---:|
| Dolap listesi (`watchAll().first`) | 30.3 | 29.0 | 51.8 | 53.4 | 192.5 | 141.7 |
| Liste + kategori/arama filtresi | 15.3 | 15.0 | 49.5 | 53.6 | 168.7 | 163.9 |
| Kıyafet detayı (`byId`) | 13.9 | **0.6** | 58.4 | **0.4** | 172.5 | **0.4** |
| Kombin listesi (`all`) | 21.0 | 15.6 | 76.2 | 74.8 | 230.3 | 228.4 |
| Kombin detayı (`byId`) | 14.8 | **1.2** | 57.7 | **1.1** | 205.3 | **1.6** |
| Takvim ayı (`range`) | 19.2 | **6.3** | 74.8 | **6.2** | 209.0 | **11.0** |
| Takvim günü (`planForDay`) | 18.5 | **1.5** | 76.6 | **1.2** | 226.9 | **1.8** |
| Ana sayfa haftalık plan | 7.5 | 7.0 | 2.9 | 3.3 | 2.8 | 3.2 |
| Temel istatistik | 15.4 | 14.2 | 57.0 | 46.7 | 139.4 | 168.0 |
| Gelişmiş analiz (sağlık puanı vb.) | 87.1 | 85.4 | 226.4 | 205.7 | 583.7 | 523.6 |
| İlk tam senkron taraması | 6 448 | **721** | 43 121 | **2 590** | 180 428 | **6 354** |
| Toplu ekleme (50 kıyafet) | 24.5 | 27.0 | 18.9 | 22.2 | 22.8 | 19.7 |

Kalın satırlar gürültünün çok üstünde, doğrudan bu çalışmanın değişikliklerine
bağlı iyileşmelerdir. Diğer satırlar gürültü aralığındadır.

## Yapılan değişiklikler (küçük, geri alınabilir)

1. **Senkron taraması tek işlemde** (`lib/core/sync/sync_engine.dart`):
   `scanLocalChanges` her tabloyu bir veritabanı işleminde kuyruğa alır.
   Önceden her kuyruk yazımı ayrı bir diske yazma (fsync) idi ve
   `sync_queue` üzerinde varlık araması tam tarama yapıyordu (O(n²)).
   Kesinti olursa tablo damgası yazılmadığından tarama yeniden yapılır;
   `enqueue` idempotenttir. **n=5000: 180 sn → 6,4 sn (≈28×).** İlk bulut
   eşitlemesinde kullanıcının beklediği yerel hazırlık süresi budur.
2. **Hedefli yükleme**:
   - `WardrobeRepository.byId/watchById` artık tüm dolabı yükleyip süzmek
     yerine tek kaydı (ve yalnız onun giyilme sayısını) sorgular
     (yeni `byIds`).
   - `OutfitRepository` yalnız kombin parçalarının referans verdiği
     kıyafetleri yükler (400'den fazla referansta tek seferde tüm dolap
     okunur; IN listesi büyümez). Yeni `byIds`.
   - `CalendarRepository` yalnız planlarda geçen kombinleri yükler
     (önceden her gün/ay görünümünde tüm kombinler ve tüm dolap okunuyordu).
3. **Şema 3: indeksler** (`lib/core/persistence/database.dart`,
   `_v2ToV3`, yalnız `CREATE INDEX IF NOT EXISTS`; veri/sütun değişmez):
   - `garments(owner_id, deleted_at, created_at)` – dolap listesi sırası
   - `wear_events(owner_id, deleted_at, garment_id)` – giyilme sayıları
   - `outfits(owner_id, deleted_at, updated_at)` – kombin listesi
   - `sync_queue(entity_table, entity_id, status)` – kuyruk tekilleştirme
   - `garments/wear_events/outfit_items/calendar_plans(owner_id, updated_at)`
     – artımlı senkron taraması (`owner_id = ? AND updated_at > ?`)

   Kullanımları `test/drift/v3_migration_test.dart` içinde `EXPLAIN QUERY
   PLAN` ile doğrulanır. Dolap sırası için `rowid` ikincil sıralaması
   eklendi: aynı anda eklenen kayıtlar ekleme sırasını korur (indeks
   seçiminden bağımsız, belirlenimci).
4. **Görsel çözme boyutu**: Izgara/kart görselleri zaten `GarmentImage`
   üzerinden `cacheWidth: 400` ile küçük resimden çözülüyordu (değişmedi).
   Tam çözünürlükte çözülen iki önizleme düzeltildi: renk analizi ekranı
   (`cacheWidth: 1080`; renk örneklemesi ayrı çözülen görüntüden yapıldığı
   için sonuç değişmez) ve sanal deneme fotoğraf önizlemesi
   (`cacheHeight: 540`, 180 dp × 3x). 12 MP bir telefon fotoğrafı tam
   çözünürlükte ≈48 MB bellek tutar; artık ≈2–3 MB.
5. **Görsel önbellek sınırı**: Flutter varsayılanı (100 MB / 1000 görsel)
   korunmuştur; ızgara küçük resimleri ≈400×533 (≈0,85 MB) olduğundan bu
   sınır ≈120 küçük resme denk gelir ve uzun listede bellek tavanını korur.
   Ayrı bir ayar eklenmedi (ölçülmüş bir sorun yok).

## Geçiş (migration) güvencesi

- `test/drift/v3_migration_test.dart`: yayınlanmış V1 (şema 1) ve V2 (şema 2)
  dosyalarından **doğrudan** V3'e yükseltme; kullanıcı verisi (kıyafet,
  fotoğraf yolları, kombin, plan, giyilme, para birimi, beden sistemi,
  cm/in, kg/lb, °C/°F, ülke, öğrenme tercihi, gezi, senkron kuyruğu) korunur,
  V3 indeksleri oluşur, geçirilmiş şema sıfırdan oluşturulan şemayla aynıdır,
  ikinci açılışta geçiş tekrar çalışmaz.
- Şema kaydı: `drift_schemas/app/schema_v3.sql`.
- Geri alma: şema 3 yalnız indeks eklediği için eski uygulama sürümü veriyi
  okuyabilir; ancak SQLite `user_version` 3 olduğundan eski kod "aşağı
  geçiş" yapmaz. Gerekirse indeksler `DROP INDEX` ile veri kaybı olmadan
  silinebilir. Mağazada sürüm düşürme desteklenmez; geri alma yeni bir
  yama sürümüyle yapılmalıdır.

## Bilinen sınırlar ve kalan işler

- **Gerçek cihaz ölçümü yapılmadı** (bu ortamda Android cihaz/emülatör
  profilleme yok). Yayın öncesi elle: orta/düşük donanımlı bir Android
  cihazda `flutter run --profile` ile açılış süresi (soğuk/sıcak), 2000+
  kıyafetli dolapta ızgara kaydırma (DevTools frame grafiği, jank oranı),
  fotoğraf ekleme/sıkıştırma süresi, ilk senkron süresi ve pil tüketimi
  ölçülmeli; sonuçlar bu tabloya cihaz adıyla eklenmelidir.
- Dolap listesi, temel/gelişmiş istatistik ve kombin listesi n'e doğrusal
  ölçeklenir (5000 kıyafet + 30.000 giyilmede 0,15–0,5 sn). Maliyet satır
  okuma/eşleme ve JSON alan çözmedir; karesel bir hata yoktur. 5000+ kıyafet
  gerçekçi üst sınırın üstündedir; gerekirse sayfalı liste ve istatistiklerin
  arka plan isolate'ında hesaplanması sonraki adımdır.
- Akış tabanlı ekranlar (dolap, kombin) her ilgili tablo değişikliğinde
  listeyi yeniden okur; tek kayıt değişikliğinde artımlı güncelleme
  yapılmaz. Ölçülen süreler bu yaklaşımı şimdilik kabul edilebilir kılıyor.
