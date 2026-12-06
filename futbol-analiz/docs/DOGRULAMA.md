# Geriye dönük test ve doğrulama protokolü

## 1. Kronolojik ayrım

* **Katman (fold)** = tarih penceresi: katman *Y* = [Y-07-01, (Y+1)-07-01). Sezon etiketleri yalnızca
  raporlama içindir; takvim yılı ligleri (Brezilya, İsveç …) da aynı tarih pencerelerine düşer.
* Katman *Y*'nin tahminleri için kullanılan **her** parametre yalnızca Y-07-01'den önceki veriden gelir:

| Bileşen | Yenileme | Kullandığı veri |
|---|---|---|
| Özellikler (form, Elo, sxG, lig ortalamaları) | maç başına | `match_date` < hedef maç tarihi |
| sxG regresyonu, Elo parametre ayarı | katman başına | katman başlangıcından önce |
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

## 4. Örüntü anlamlılığı ve çoklu test

* Aday örüntü sayısı binlerce olduğundan tek tek p < 0,05 eşiği **kullanılmaz**: keşif penceresindeki
  tüm testlere Benjamini–Hochberg FDR (q < 0,05) uygulanır; Bonferroni sonuçları da raporlanır.
* n < 150 olan hücreler en fazla "yetersiz örnek" olabilir; güçlü örüntü olarak sunulmaz.
* Keşiften **sonraki** bağımsız holdout döneminde aynı yönde, tek yönlü p < 0,05 ve etki ≥ keşif etkisinin
  yarısı değilse örüntü "doğrulanamadı" sayılır ve Model B'ye girmez.
* Sıfır hipotezi denetimi: sonuçlar marjsız olasılıklardan yeniden örneklenerek aynı tarama çalıştırılır;
  doğrulanan örüntü sayısının ~0 çıkması beklenir (rapora yazılır).
* Doğrulanmış bir örüntü bile birleştiricide ancak örneklem dışı katkı sağlıyorsa ağırlık alır.

## 5. Yorumlama

* Piyasa oranları çok bilgilidir; Model B'nin Model A'yı geçmesi beklenen bir sonuçtur ve tek başına
  "oran örüntüsü işe yarıyor" anlamına gelmez. Asıl soru Model B'nin **piyasa referansına** ve
  **"yalnızca A + piyasa"** varyantına göre ek katkısıdır (ablasyon).
* Hiçbir tahmin kesin değildir; arayüz her analizde belirsizlik ve veri kalitesi göstergelerini gösterir.
