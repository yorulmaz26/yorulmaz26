# Kuruluştan Fethe – Unity Sürümü

Osmanlı Devleti'nin kuruluşundan İstanbul'un fethine (1299–1453) uzanan eğitsel harita oyununun Unity'ye aktarılmış hâli.
Bütün kodlar `Assets/KurulustanFethe/Scripts` klasöründedir ve her dosyada ayrıntılı Türkçe açıklamalar vardır.

## Projeyi açma (adım adım)

1. **Unity Hub**'ı açın → **New project** → **2D (Built-In Render Pipeline)** ya da **Universal 2D** şablonunu seçin.
   Önerilen sürüm: **Unity 2022.3 LTS** veya **Unity 6**.
2. Proje oluşunca bu klasördeki `Assets/KurulustanFethe` klasörünü yeni projenin `Assets` klasörüne kopyalayın.
3. Unity'ye dönün; görseller içe aktarılırken `Editor/GorselAyarlari.cs` onları kendiliğinden Sprite yapar.
   Emin olmak için üst menüden **Kuruluştan Fethe → Görselleri Yeniden Ayarla**'yı çalıştırın.
4. Herhangi bir sahneyi (örneğin boş `SampleScene`) açıp **Play**'e basın. Sahneye hiçbir şey eklemenize gerek yok:
   `OyunYoneticisi` kendiliğinden oluşur ve bütün arayüzü kodla kurar.

## Derleme (Build)

- **Android:** File → Build Settings → Android → *Switch Platform*. Player Settings'te
  *Default Orientation* = **Landscape Left** (ya da Auto Rotation, yalnızca yatay yönler), sonra **Build**.
- **Windows / macOS:** File → Build Settings → *Windows, Mac, Linux* → **Build**.

## Klavye / Girdi

Kod hem eski Input Manager'ı hem de yeni **Input System** paketini destekler
(Project Settings → Player → *Active Input Handling*: hangisi seçiliyse o kullanılır).

| Tuş | Görev |
|---|---|
| Esc / Android Geri | Pencereyi kapat, geri dön, oyundan çıkmayı sor |
| Enter | Cevabı gönder / devam |
| 1–4 | Kolay modda şık seç |
| D | Geliştirici modu (N = soruyu atla, haritaya dokun = koordinat göster) |

## Klasör yapısı

| Klasör | İçerik |
|---|---|
| `Scripts/Oyun` | `OyunYoneticisi` (oyunun akışı, başlatıcı), `GirisAnimasyonu` (açılış sinematiği) |
| `Scripts/Harita` | Harita görünümü, kaydırma/yakınlaştırma, sancaklar, yürüyen piyon |
| `Scripts/Arayuz` | Ortak arayüz yardımcıları, renkler/görseller, ferman (soru penceresi), HUD, girdi |
| `Scripts/Ekranlar` | Ana menü, ayarlar, zafer/yenilgi, rapor, test, tekrar, ansiklopedi, şeref defteri, öğretmen paneli |
| `Scripts/Efekt` | Savaş, duman, havai fişek, kor parçacıkları |
| `Scripts/Ses` | Kodla üretilen ses efektleri, müzik, sesli okuma (Android) |
| `Scripts/Veri` | Oyun verisinin okunması, cevap kontrolü, kayıt (PlayerPrefs) |
| `Resources` | Haritalar, görseller, müzikler, yazı tipi ve JSON veri dosyaları |
| `Editor` | Görsel içe aktarma ayarları (yalnızca Unity editöründe çalışır) |

Soruları ve durakları değiştirmek için `Resources/Veri/oyun_verisi.json`, ansiklopedi için
`Resources/Veri/ansiklopedi.json` dosyasını düzenlemek yeterlidir; kodu değiştirmeye gerek yoktur.

Yazı tipi: EB Garamond (SIL Open Font License – `Resources/Yazitipi/OFL_lisans.txt`).
