# Geriye dönük test ve doğrulama protokolü

## 1. Kronolojik ayrım

* **Katman (fold)** = tarih penceresi: katman *Y* = [Y-07-01, (Y+1)-07-01). Sezon etiketleri yalnızca
  raporlama içindir; takvim yılı ligleri (Brezilya, İsveç …) da aynı tarih pencerelerine düşer.
* Katman *Y*'nin tahminleri için kullanılan **her** parametre yalnızca Y-07-01'den önceki veriden gelir:

| Bileşen | Yenileme | Kullandığı veri |
|---|---|---|
| Özellikler (form, Elo, sxG, lig ortalamaları) | maç başına | `match_date` < hedef maç tarihi |
| sxG regresyonu | katman başına | katman başlangıcından önce |
| Elo parametre ayarı (k, ev avantajı, sezon gerilemesi, lig farkı) | **bir kez** | yalnızca 2008-07-01 öncesi maçlar (ilk Model A değerlendirme katmanından önce) |
| Poisson / Dixon-Coles | haftalık | hafta başlangıcından önceki ~3 yıl |
| LightGBM | katman başına | katman başlangıcından önceki tüm maçlar (son katman erken durdurma doğrulaması) |
| Model A stacking + kalibrasyon | katman başına | önceki katmanların örneklem dışı tahminleri |
| Marj yöntemi / konsensüs şirketi seçimi | katman başına | katman başlangıcından önce |
| kNN indeksi | aylık | ay başından önce oynanmış maçlar |
| Örüntü kaydı | katman başına | keşif < (Y−2)-07-01 ≤ holdout < Y-07-01 |
| Model B birleştiricisi | katman başına | önceki katmanların örneklem dışı tahminleri |

* **Erken analiz modunda** hedef maçın kapanış oranı, oran hareketi ve sonucu hiçbir hesaba girmez.
* Model A oran tablolarına hiç erişmez (kod düzeyinde izolasyon testi).

## 2. Sızıntı testleri

* Gelecekteki maçların sonuçları/istatistikleri rastgele bozulduğunda geçmiş maçların özellikleri,
  Model A OOS tahminleri, kNN komşuları ve Model B tahminleri **değişmemelidir**.
* Aynı gün oynanan maçlar birbirinin özelliklerine girmez.
* kNN'de hedef maç kendisini ya da daha sonraki bir maçı komşu olarak alamaz.

## 3. Ölçüler

* **1X2**: çok sınıflı Brier (0–2), Log Loss, RPS (sıralı), isabet, ECE (10 kova).
* **Üst 2.5, KG**: ikili Brier, Log Loss, ECE.
* **Kalibrasyon**: güvenilirlik eğrileri (kova başına ortalama tahmin, gözlenen sıklık, Wilson %95 GA).
* **Karşılaştırma**: aynı maç kümesinde Model A, Model B ve **yalnızca piyasa oranlarına dayalı referans**
  (seçilen yöntemle marjdan arındırılmış konsensüs olasılığı). Farklar için lig × ISO hafta blokları üzerinden
  bootstrap %95 GA ve Diebold–Mariano tipi z testi.
* **Ablasyon**: Model B'den benzer maçlar, örüntüler veya piyasa çıkarıldığında kayıp nasıl değişiyor —
  oran analizinin gerçek katkısı bu şekilde sayısal olarak raporlanır.
* **Çoklu karşılaştırma**: her modda log-loss karşılaştırmaları (B−A, B−piyasa, A−piyasa × 1X2/OU25/BTTS) bir
  aile, ablasyonlar ayrı bir aile olarak Holm ile düzeltilir. Bir fark ancak %95 GA 0'ı dışlarsa **ve** Holm
  p < 0,05 ise "anlamlı" sayılır; aksi hâlde karar "Anlamlı fark yok (Holm düzeltmesi sonrası)" olur ve
  düzeltmesiz karar ayrıca saklanır. Mevcut sonuçlarda bu kural karşılaştırmalarda yalnızca kapanış modu
  KG B−A kararını (ham p 0,039, Holm p 0,117), ablasyonlarda erken mod "örüntüler olmadan" kararını (ham p 0,014,
  Holm p 0,055) değiştirir. Otomatik sonuç cümleleri de bu kararlara göre koşullu üretilir.
* **Gol pazarları ve kesin skor** (`backtest/goal_markets.py`, `backtest.json → goal_markets`): maç ekranındaki
  Üst/Alt 1.5, Üst/Alt 3.5 ve en olası skorlar, Dixon-Coles matrisinin modelin 1X2, Üst 2.5 ve KG olasılıklarına IPF
  ile uydurulmasından okunur (Model B'nin matrisi = Model A'nın DC matrisi → Model B marjinalleri). Aynı hesap Model
  B'nin değerlendirme kümesindeki her oynanmış maç için (A, B ve ham DC'nin örneklem dışı tahmini olan maçlar: erken
  modda 2012/13+, kapanışta 2016/17+; Model A'nın 2009/10–2011/12 maçları ve oran satırı olmayan maçlar bu kümeye
  girmez) yeniden kurulur ve dört kaynak karşılaştırılır: Model A, Model B, ham
  Dixon-Coles ve **lig taban frekansı** (ligin önceki sezonlarındaki skor sıklıkları; tüm liglerin önceki sezon
  sıklıklarına doğru sabit α = 200 düzgünleştirme — test verisine bakılarak ayarlanmadı). Kesin skor uzayı 0–10 gol;
  piyasa referansı yoktur (kaynakta bu pazarların oranı yok). Bu ailedeki 18 karşılaştırma (2 mod × 3 pazar × 3
  çift) ayrı bir Holm ailesidir. Gerçek veride (log-loss; erken / kapanış):

  | Pazar | Model A | Model B | Ham DC | Lig tabanı |
  |---|---|---|---|---|
  | Alt/Üst 1.5 | 0,5595 / 0,5570 | 0,5583 / 0,5557 | 0,5629 / 0,5600 | 0,5647 / 0,5624 |
  | Alt/Üst 3.5 | 0,5829 / 0,5826 | 0,5807 / 0,5806 | 0,5863 / 0,5859 | 0,5903 / 0,5901 |
  | Kesin skor | 2,8820 / 2,8858 | 2,8711 / 2,8718 | 2,8928 / 2,8953 | 2,9712 / 2,9719 |

  Tüm farklar Holm düzeltmesi sonrası anlamlı (p < 0,001): IPF uyarlaması ham DC'yi iyileştirir (kalibrasyon hatası
  ECE ham DC'de ≈ 0,016–0,020, A ve B'de ≤ 0,006), Model B her üç pazarda da Model A'dan iyidir (Ü1.5 −0,0012/−0,0013;
  Ü3.5 −0,0022/−0,0020; skor −0,011/−0,014). **En olası skor maçların yalnızca ≈ %13'ünde gerçekleşir** (lig tabanı
  %12,2; ilk üç skor ≈ %34) — tek bir skor tahmini doğası gereği çoğunlukla tutmaz. n: erken 110.667, kapanış
  126.105 maç.

  Kesin skor kalibrasyonu ayrıca üç biçimde ölçülür (en olası skorun olasılığı ≈ 0,10–0,18 aralığında toplandığı
  için eşit doluluklu 10 kova kullanılır; eşit genişlikli kovalarda maçların ≈ %97'si tek kovaya düşüyordu):
  * **En olası skora verilen ortalama olasılık − tutma oranı** (lig × hafta blok bootstrap %95 GA): Model A erken
    −0,05 puan (GA −0,26 … +0,15), kapanış −0,005 puan (GA −0,18 … +0,17) → anlamlı sapma yok. Model B erken +0,14
    puan (GA −0,06 … +0,34) → anlamlı değil; **kapanış +0,28 puan (GA +0,09 … +0,47) → hafif aşırı güvenli**; en üst
    kovada (en olası skora ≈ %18 verdiği maçlar) tahmin %17,9, gözlenen %16,1.
  * **Tekil skorlar** (en sık 8 skor; tahmin − gözlenen, düzeltmesiz GA, betimleyici): her iki modelde ve modda
    0-0 ≈ +0,4–0,5 puan fazla, 1-0 ≈ −0,4–0,5, 2-2 ≈ −0,2–0,3 ve 2-1 ≈ −0,1–0,4 puan az tahmin ediliyor; kapanışta
    2-0 ≈ +0,3–0,4 puan fazla. Sapmalar küçüktür (tek skor olasılıkları %5–12 düzeyinde) ama sistematiktir; Dixon-Coles
    ρ düzeltmesinin 0-0'ı biraz fazla, 1-0'ı biraz az ağırlıklandırdığına işaret eder.
  * Eşit doluluklu kovalarla en olası skor ECE: A 0,0029 / 0,0023, B 0,0038 / 0,0060 (erken / kapanış).
* **Ek ligler**: geçmişlerinde erken oran olmadığından erken modda geriye dönük test edilmezler; gelecek
  maçlarında (fikstür dosyasındaki erken oranla) Model B hesaplanır ama yanıt `validation.evaluated = false`
  taşır ve arayüz "doğrulanmadı" uyarısı gösterir.

## 4. Örüntü anlamlılığı ve çoklu test

* Aday örüntü sayısı binlerce olduğundan tek tek p < 0,05 eşiği **kullanılmaz**: keşif penceresindeki
  tüm testlere Benjamini–Hochberg FDR (q < 0,05) uygulanır; Bonferroni sonuçları da raporlanır.
* n < 150 olan hücreler en fazla "yetersiz örnek" olabilir; güçlü örüntü olarak sunulmaz.
* **Holdout aşaması da çoklu testtir.** Keşiften **sonraki** bağımsız holdout döneminde bir örüntü ancak
  (a) etkisi keşifle aynı yönde, (b) etkisi ≥ keşif etkisinin yarısı ve (c) holdout'a taşınan tüm adaylar
  arasında Benjamini–Hochberg düzeltmeli **q < 0,05** (tek yönlü test) ise "doğrulandı" sayılır; aksi hâlde
  "doğrulanamadı" olur ve Model B'ye girmez. Raporlar holdout'a taşınan aday sayısını, düzeltmesiz p < 0,05
  sayısını ve bunun şans beklentisini (aday × 0,05) birlikte verir.
* **Sonuç (6 Aralık 2026, düzeltilmiş ölçütle yeniden üretildi).** Erken modda 10.536 aday testinden keşifte
  BH sonrası 178'i anlamlı çıktı (Bonferroni 27; beklenen yanlış keşif ≈ 8,9). Holdout'ta bu 178 adayın yalnızca
  **10'u (%5,6) düzeltmesiz p < 0,05** verdi — hiçbir gerçek etki olmasaydı beklenen ≈ **8,9**. Holdout etkisi
  keşifle aynı yönde olan yalnızca 82/178 (%46); holdout p medyanı 0,54 (düzgün dağılıma uygun). BH düzeltmesiyle
  holdout'u geçen örüntü **0** (en küçük q ≈ 0,52) → **doğrulanan örüntü sayısı 0**. Kapanış modunda (19.154 test)
  keşifte hiçbir aday anlamlı çıkmadı. Bu nedenle Model B'nin örüntü terimi şu anda hiçbir maçta etkin değildir
  (`pat_c = 0`); örüntü listeleri yalnızca açıklayıcı/keşif amaçlı gösterilir. Önceki sürüm (holdout'ta düzeltmesiz
  p < 0,05) aynı keşif sonuçlarından 10 örüntüyü "doğrulandı" sayıyordu; bu sayı şans beklentisinden ayırt
  edilemediği için ölçüt düzeltildi.
* **Katman bazında (walk-forward) tablo — erken mod.** Her test katmanı Y için keşif (Y−2)-07-01 öncesi, holdout
  sonraki iki sezondur. "p<0,05" sütunu holdout'ta düzeltmesiz p < 0,05 veren aday sayısı, "şans" bunun gerçek
  etki yokken beklenen değeri (aday × 0,05):

  | Katman (test sezonu) | Keşifte anlamlı | Holdout'ta p<0,05 / şans | Aynı yön | BH ile doğrulanan |
  |---|---|---|---|---|
  | 2014/15 | 5 | 2 / 0,2 | 3/4 | 2 |
  | 2015/16 | 8 | 4 / 0,4 | 7/8 | 1 |
  | 2016/17 | 60 | 17 / 3,0 | 53/59 | 0 |
  | 2019/20 | 101 | 38 / 5,0 | 78/100 | 0 |
  | 2020/21 | 121 | 30 / 5,8 | 88/116 | 0 |
  | 2023/24 | 122 | 31 / 5,8 | 95/116 | 0 |
  | 2024/25 | 156 | 11 / 7,7 | 110/154 | 0 |
  | 2025/26 | 188 | 6 / 9,4 | 94/187 | 0 |
  | 2026/27 | 178 | 10 / 8,9 | 82/178 | 0 |

  (Tüm katmanlar `odds_oos_early_meta.json` → `patterns_by_fold`.) Yorum: 2016/17–2023/24 test katmanlarında
  (holdout dönemleri 2014/15–2022/23) örüntüler **toplu olarak** şanstan belirgin biçimde fazla tekrarlandı (ör. 38'e karşı 5), ama hiçbiri tek başına
  holdout BH düzeltmesini geçecek kadar güçlü değildi (p değerleri 0,05'in altında yayılmış, çok küçük değil).
  Bunlar büyük olasılıkla olasılığa bağlı kalibrasyon etkileridir (favori–sürpriz yanlılığı; karıştırma denetimi
  aynı tür bulguları üretir). **Son üç katmanda (holdout 2022/23–2025/26) tekrar sayısı şans düzeyine indi** (11'e karşı
  7,7; 6'ya karşı 9,4; 10'a karşı 8,9) ve son ikisinde aynı yön payı ≈ %50'ye düştü: eskiden var olan zayıf örüntüler güncel piyasada artık görülmüyor. Model B'ye etkisi:
  eski (düzeltmesiz) ölçütle bu örüntüleri kullanan Model B'nin ablasyon kazancı 6,2·10⁻⁷ log-loss idi; düzeltilmiş
  ölçütle 9,3·10⁻⁸ — her iki durumda da pratikte sıfır. Yani daha sıkı ölçüt ölçülebilir hiçbir tahmin gücü
  kaybettirmedi.
* Sıfır hipotezi denetimi: aynı tarama iki yapay veriyle tekrarlanır. (1) **Yeniden örnekleme** (kesin sıfır):
  sonuçlar maçların kendi marjsız olasılıklarından çekilir; erken modda keşifte 0 anlamlı, 0 doğrulanan.
  Keşifte hiçbir aday geçmediği için bu denetim holdout aşamasını **hiç sınamaz**. (2) **Karıştırma**
  (kesin sıfır değil): sonuçlar aynı katmanda neredeyse aynı olasılıklı maçlar arasında karıştırılır; olasılığa
  bağlı gerçek kalibrasyon (favori–sürpriz yanlılığı) korunur. Erken modda 71 anlamlı (Bonferroni 26), düzeltilmiş
  holdout ölçütüyle **0 doğrulanan** örüntü verdi (eski, düzeltmesiz ölçütle 4 idi — eski ölçütün şansla
  "doğrulama" ürettiğinin bir başka göstergesi).
* Doğrulanmış bir örüntü bile birleştiricide ancak örneklem dışı katkı sağlıyorsa ağırlık alır (öğrenilmiş γ
  katsayısı; kapanış modunda tüm sezonlarda 0, erken modda 2012/13–2014/15 arasında 0). Düzeltilmiş ölçütle
  güncel (canlı) araştırmada doğrulanmış örüntü olmadığından canlı analizlerde örüntü terimi her maçta 0'dır.
* **Örüntü sapmalarının birleştirilme biçimi** (bir maça uyan doğrulanmış örüntülerin beklenen sapmalarının
  toplamı yerine **ortalaması**) erken moddaki 2010–2026 katmanlarının örneklem dışı sonuçlarına bakılarak
  seçildi; bu aralık Model B'nin değerlendirme katmanlarını (2012/13+) kapsadığından tasarım düzeyinde bir
  ileriye bakıştır. Etkisi ihmal edilebilir: ablasyonda "örüntüler olmadan" varyantı ile Model B arasındaki
  log-loss farkı erken modda 9,3·10⁻⁸ (%95 GA 1,9·10⁻⁸ … 1,7·10⁻⁷; ham p 0,014, Holm p 0,055 → anlamlı değil),
  kapanış modunda 0 (düzeltilmiş holdout ölçütüyle; yalnızca 2014/15 ve 2015/16 katmanlarında doğrulanmış örüntü
  var, öğrenilen γ 2015/16'dan itibaren 0,0015–0,015).

## 5. Yorumlama

* Piyasa oranları çok bilgilidir; Model B'nin Model A'yı geçmesi beklenen bir sonuçtur ve tek başına
  "oran örüntüsü işe yarıyor" anlamına gelmez. Asıl soru Model B'nin **piyasa referansına** ve
  **"yalnızca A + piyasa"** varyantına göre ek katkısıdır (ablasyon).
* Hiçbir tahmin kesin değildir; arayüz her analizde belirsizlik ve veri kalitesi göstergelerini gösterir.
