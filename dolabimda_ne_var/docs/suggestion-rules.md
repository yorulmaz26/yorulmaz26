# V1 kombin önerisi kuralları

Kaynak: `lib/features/outfits/domain/suggestion_engine.dart` ve
`lib/features/wardrobe/domain/color_rules.dart`. Testler:
`test/features/outfits/suggestion_engine_test.dart`.

V1 önerisi **tamamen yerel, çevrimdışı ve kurallara dayalıdır**. Yapay zekâ,
uzak API veya rastgele "stil puanı" yoktur. Her aday, hangi kurallardan
geçtiğini gösteren açıklamalarla (i18n anahtarları `rule.*`) birlikte gelir.

## Girdi

- Kullanıcının aktif dolabı (arşivlenmemiş parçalar)
- Tarih → varsayılan mevsim (kullanıcı değiştirebilir)
- İsteğe bağlı: etkinlik/kullanım alanı, sabit ("bu parçayla") parça
- Son 7 günde giyilen kombinlerin parça setleri
- Kayıtlı kombinlerin parça setleri

## Kurallar (sırayla)

| # | Kural | Ayrıntı |
|---|-------|---------|
| 1 | Uygunluk | Yalnızca `status = clean` ve arşivlenmemiş parçalar. Yıkamada, terzide, ödünç verilmiş parçalar önerilmez. |
| 2 | Mevsim | Seçilen mevsime uyan parçalar. Mevsimi girilmemiş parça her mevsime uygun sayılır. |
| 3 | Etkinlik | Kullanım alanı girilmemiş parça her etkinliğe uygundur. |
| 4 | Kategori tamlığı | (Üst + alt) **veya** tek parça (elbise/tulum) **ve** ayakkabı zorunlu. Sonbahar/kışta uygun dış giyim varsa eklenir. Aksesuar isteğe bağlıdır. |
| 5 | Renk uyumu | Nötrler (düşük doygunluk, çok koyu/açık, lacivert) serbesttir. En fazla iki vurgu renk ailesi olabilir. İki aile varsa ton farkı ≤ 60° (analog) veya ≥ 150° (tamamlayıcı) olmalıdır. Arada kalanlar "çatışma" sayılır ve elenir. |
| 6 | Sabit parça | Kullanıcı bir parça seçtiyse her adayda bulunur. Sabit parça uygun değilse (ör. yıkamada) neden açıklanır. |
| 7 | Tekrar engeli | Son 7 günde giyilenle aynı set önerilmez. Kayıtlı bir kombinle aynı set "zaten kayıtlı" olarak işaretlenir ve sona alınır. |
| 8 | Çeşitlilik | Aynı gövde parçası adaylar arasında olabildiğince az tekrarlanır (kademeli sınır). **En fazla 5 aday.** |
| 9 | Sıralama | Deterministik: önce az giyilen parçalar (rotasyon), eşitlikte favoriler, sonra kimlik sırası. |

## Yetersiz dolap

Aday çıkmazsa geçersiz bir kombinle doldurulmaz. Bunun yerine eksikler
açıklanır, örneğin "temiz ayakkabı yok", "üst + alt veya tek parça gerekli",
"tüm adaylar son 7 günde giyildi" ya da "renk uyumlu kombin bulunamadı".
Kullanıcı bu ekrandan parça ekleme akışına yönlendirilir.

## V2'ye bırakılanlar

Hava durumu, yapay zekâ tabanlı stil önerisi ve vücut tipine göre öneri V2
kapsamındadır (bkz. `v2-interfaces-and-migration.md`). V1'de bu rotalar
"Yakında" ekranını gösterir.
