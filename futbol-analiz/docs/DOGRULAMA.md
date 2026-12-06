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
  KG B−A kararını (ham p 0,039, Holm p 0,117), ablasyonlarda erken mod "örüntüler olmadan" kararını (ham p 0,028,
  Holm p 0,111) değiştirir. Otomatik sonuç cümleleri de bu kararlara göre koşullu üretilir.
* **Kapsam dışı**: Üst/Alt 1.5, Üst/Alt 3.5 ve skor olasılıkları geriye dönük testte değerlendirilmez; arayüz
  bunu skor ve gol piyasası kartlarında belirtir. Model B'nin skor matrisi, Model A'nın Dixon-Coles matrisinin
  Model B'nin 1X2, Üst 2.5 ve KG olasılıklarına IPF ile uyarlanmasıdır.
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
* **Mevcut araştırma dosyaları eski ölçütle üretildi** (holdout'ta düzeltmesiz tek yönlü p < 0,05).
  `research_early.json` üzerinde: keşifte BH sonrası anlamlı 178 örüntünün holdout'ta yalnızca **10/178'i
  (%5,6) p < 0,05** verdi; hiçbir gerçek etki olmasaydı beklenen ≈ **8,9**. Holdout etkisi keşifle aynı yönde
  olan yalnızca 82/178 (%46); holdout p medyanı 0,54 (düzgün dağılıma uygun). BH düzeltmesiyle holdout'u geçen
  örüntü **0** (en küçük q ≈ 0,52). Yani eski ölçütle "doğrulandı" sayılan 10 örüntü şans düzeyinden ayırt
  edilemez; arayüz bunları "Doğrulandı (düzeltmesiz holdout)" uyarısıyla gösterir. Kapanış modunda keşifte
  anlamlı örüntü yoktur. Yeni ölçüt `research_*`, `odds_oos` ve Model B yeniden üretildiğinde uygulanır
  (bu ağır yeniden eğitim henüz yapılmadı).
* Sıfır hipotezi denetimi: aynı tarama iki yapay veriyle tekrarlanır. (1) **Yeniden örnekleme** (kesin sıfır):
  sonuçlar maçların kendi marjsız olasılıklarından çekilir; erken modda keşifte 0 anlamlı, 0 doğrulanan.
  Keşifte hiçbir aday geçmediği için bu denetim holdout aşamasını **hiç sınamaz**. (2) **Karıştırma**
  (kesin sıfır değil): sonuçlar aynı katmanda neredeyse aynı olasılıklı maçlar arasında karıştırılır; olasılığa
  bağlı gerçek kalibrasyon (favori–sürpriz yanlılığı) korunur. Erken modda 71 anlamlı (Bonferroni 26) ve eski
  holdout ölçütüyle **4 doğrulanan** örüntü verdi — gerçek veride doğrulanan 10 örüntünün önemli bir kısmı
  bilinen kalibrasyon etkisiyle ya da şansla açıklanabilir.
* Doğrulanmış bir örüntü bile birleştiricide ancak örneklem dışı katkı sağlıyorsa ağırlık alır (öğrenilmiş γ
  katsayısı; kapanış modunda tüm sezonlarda 0, erken modda 2012/13–2014/15 arasında ≈ 0).
* **Örüntü sapmalarının birleştirilme biçimi** (bir maça uyan doğrulanmış örüntülerin beklenen sapmalarının
  toplamı yerine **ortalaması**) erken moddaki 2010–2026 katmanlarının örneklem dışı sonuçlarına bakılarak
  seçildi; bu aralık Model B'nin değerlendirme katmanlarını (2012/13+) kapsadığından tasarım düzeyinde bir
  ileriye bakıştır. Etkisi ihmal edilebilir: ablasyonda "örüntüler olmadan" varyantı ile Model B arasındaki
  log-loss farkı erken modda 6,2·10⁻⁷ (%95 GA 7·10⁻⁸ … 1,2·10⁻⁶; ham p 0,028, Holm p 0,111 → anlamlı değil),
  kapanış modunda 0.

## 5. Yorumlama

* Piyasa oranları çok bilgilidir; Model B'nin Model A'yı geçmesi beklenen bir sonuçtur ve tek başına
  "oran örüntüsü işe yarıyor" anlamına gelmez. Asıl soru Model B'nin **piyasa referansına** ve
  **"yalnızca A + piyasa"** varyantına göre ek katkısıdır (ablasyon).
* Hiçbir tahmin kesin değildir; arayüz her analizde belirsizlik ve veri kalitesi göstergelerini gösterir.
