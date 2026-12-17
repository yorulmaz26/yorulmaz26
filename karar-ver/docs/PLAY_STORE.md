# Play Store hazırlığı — 1. sürüm

## Uygulama adı
**Karar Ver** (30 karakter sınırı içinde; alternatif: “Karar Ver: Çark ve Karşılaştır”)

## Kısa açıklama (≤ 80)
Çarkı çevir, Evet/Hayır sor ya da seçeneklerini ölçütlerle karşılaştır.

## Tam açıklama (taslak)
Kararsız mı kaldın? Karar Ver iki yolla yardım eder:

🎡 Şansa bırak
• Hızlı Seçim: Seçeneklerini yaz, çarkı çevir. Her seçenek eşit şansa sahiptir.
• Evet / Hayır: Tek dokunuşla tamamen rastgele bir cevap.

⚖️ Ölçütlerle değerlendir
• Seçeneklerini, önemli ölçütlerini ve önem ağırlıklarını gir, 1–5 arasında puanla.
• Hesabın nasıl yapıldığını adım adım gör; eşitlikte uygulama zorla kazanan seçmez.
• Kendi notunu ve nihai kararını ekle. Son karar her zaman senin.

🗂 Geçmiş kararlar • 🌙 Açık/koyu tema • ♿ Büyük yazı ve ekran okuyucu desteği
🔒 Hesap yok, reklam yok, internet gerekmez. Verilerin yalnızca cihazında kalır.

Karar Ver bir karar düzenleme aracıdır; tıbbi, hukuki, finansal veya güvenlik konularında profesyonel tavsiye vermez.

## Kategori / içerik derecelendirmesi
Kategori: Verimlilik (alternatif: Yaşam Tarzı). IARC anketi: şiddet, kumar (gerçek para yok), kullanıcı etkileşimi yok → “Herkes / 3+”.
Not: Çark “şans oyunu” değildir; ödül, bahis veya para içermez — ankette bunu belirtin.

## Görsel varlık ihtiyaç listesi
| Varlık | Ölçü | Durum |
|---|---|---|
| Uygulama ikonu | 512×512 PNG (32-bit) | Uyarlanabilir vektör ikon hazır (`ic_launcher_*`); 512 PNG dışa aktarılmalı |
| Öne çıkan görsel | 1024×500 | Hazırlanacak (lacivert zemin, çark, “Karar Ver”) |
| Telefon ekran görüntüleri | en az 2, önerilen 6–8; 1080×1920+ | Ana sayfa, Hızlı Seçim (çark), Sonuç, Evet/Hayır, Karşılaştırma girdi, Karşılaştırma sonuç, Geçmiş, Koyu tema |
| 7"/10" tablet | isteğe bağlı | — |

`ScreenshotTest` ile taslak görüntüler üretilebilir; yayın için gerçek cihaz görüntüsü önerilir.

## Veri güvenliği formu (Data safety)
- Veri toplanıyor mu? **Hayır.** Uygulama hiçbir veriyi cihaz dışına göndermez (INTERNET izni yok).
- Veri paylaşılıyor mu? **Hayır.**
- Şifreleme: veri cihazdan çıkmadığı için aktarım yok.
- Silme: Ayarlar › “Tüm verilerimi sil” ile kullanıcı tüm verileri silebilir; uygulamayı kaldırmak da siler.
- Google bulut yedeği: karar verileri hariç tutulmuştur (`data_extraction_rules.xml`).

## İzinler
`VIBRATE` (sonuç titreşimi), `POST_NOTIFICATIONS` (1.1.0+: yalnızca kullanıcı bir değerlendirme hatırlatması
kurduğunda istenir; isteğe bağlı). `INTERNET` izni yoktur. Data safety formu değişmez: veri toplanmaz/paylaşılmaz
(kullanıcının kendi başlattığı Android paylaşımı, Play tanımına göre “veri paylaşımı” sayılmaz).

## Gizlilik politikası
Play Console zorunlu olarak bir URL ister: `docs/PRIVACY_POLICY.md` metnini bir web sayfasında yayımlayın.


---
# 2.0.0 güncellemesi — Veri güvenliği formu ve politikalar

6 dilde mağaza metinleri ve ekran görüntüsü yazıları: [`store/MAGAZA_METINLERI.md`](store/MAGAZA_METINLERI.md).
Ekran görüntüsü taslakları: `ScreenshotTest` → `app/build/screenshots/` (05 ayarlar, 06 hesap, 07 Premium, 08–09 AI).

## Veri güvenliği (Data safety) — 2.0.0 için yeni yanıtlar
| Soru | Yanıt |
|---|---|
| Veri toplanıyor/paylaşılıyor mu? | **Evet, toplanıyor** (yalnızca kullanıcı hesap özelliklerini açarsa). Üçüncü taraflarla **paylaşılmıyor**; Anthropic ve Google hizmet sağlayıcı (işleyen) olarak kullanılır — Play tanımında “paylaşım” sayılmaz |
| Aktarımda şifreleme | Evet (TLS) |
| Silme talebi | Evet — uygulama içi “Hesabımı sil” + web silme sayfası URL'si |
| Kişisel bilgiler › Kullanıcı kimlikleri | Toplanıyor (takma adlı hesap kimliği) · İsteğe bağlı · Amaç: hesap yönetimi, uygulama işlevi |
| Uygulama etkinliği › Diğer kullanıcı içeriği | Toplanıyor (bulut yedeği ve AI isteği için karar içerikleri) · İsteğe bağlı · Amaç: uygulama işlevi |
| Uygulama etkinliği › Uygulama etkileşimleri | Toplanıyor (anonim istatistik) · İsteğe bağlı · Amaç: analiz |
| Uygulama bilgileri ve performans › Kilitlenme günlükleri | Toplanıyor (içeriksiz özet) · İsteğe bağlı · Amaç: analiz |
| Finansal bilgiler › Satın alma geçmişi | Toplanıyor (abonelik durumu) · Amaç: uygulama işlevi |
| E-posta, ad, konum, kişiler, fotoğraf | **Toplanmıyor** |

## Diğer Play Console gereklilikleri
- Abonelik: ürün `karar_ver_premium`, planlar `monthly`/`yearly`; deneme/giriş teklifleri isteğe bağlı.
- Hesap silme politikası: uygulama içi yol + web URL (zorunlu, çünkü uygulamada hesap oluşturuluyor).
- AI tarafından üretilen içerik politikası: kullanıcıların uygunsuz AI yanıtını bildirebilmesi gerekir →
  yayından önce AI diyaloğuna “Bildir” bağlantısı (destek e-postası) eklenmeli (kontrol listesinde).
- İçerik derecelendirme anketi yeniden: AI içeriği ve kullanıcı içeriği (paylaşılmıyor) soruları.
- Hedef kitle: 13+ (hesap özellikleri nedeniyle).
