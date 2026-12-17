# V3 erişilebilirlik raporu

## Otomatik denetimler (CI)

| Denetim | Kapsam | Sonuç | Dosya |
|---|---|---|---|
| Android dokunma hedefi ≥ 48×48 dp | /home, /wardrobe, /outfits, /calendar, /profile, /style-world, /profile/settings × 3 görünüm (nötr, kadın, erkek) × açık/koyu | Geçti (6/6) | `test/a11y/guidelines_test.dart` |
| Etiketli dokunma hedefi (ekran okuyucu adı) | aynı | Geçti | aynı |
| Metin kontrastı WCAG AA (render edilmiş piksel) | aynı, /style-world hariç (aşağıda) | Geçti | aynı |
| Token kontrast çiftleri ≥ 4.5:1 | 6 palet × 10 çift | Geçti | `test/core/design_tokens_test.dart` |
| Büyük yazı (2.0) + dar ekran (320 dp) taşmasız | ana sekmeler | Geçti | `test/goldens/screens_golden_test.dart` |
| 320 dp × 6 dil × 2 görünüm taşmasız | ana sekmeler + Ayarlar | Geçti | `test/regression/v3_matrix_test.dart` |
| Azaltılmış hareket | sayfa geçişleri animasyonsuz; açılış beklemesi yok (test saatinde ölçüm: 340 ms, normal 1360 ms; gerçek cihaz süresi değildir) | Geçti | `test/a11y/reduced_motion_test.dart` |

**/style-world kontrast istisnası:** Yakında ekranı ortalanmış bir kaydırma
görünümünde; flutter_test'in kontrast kılavuzu bu düzende düğüm konumunu
yanlış eşleyip (rozet y≈422 iken y=193 ölçüyor) arka planı karşılaştırıyor.
Ekran görüntüsü elle incelendi; rozet ve metinler token çiftleri testinde
≥4.5:1. Diğer iki kılavuz bu ekranda da çalışır.

## V3'te yapılan erişilebilirlik düzeltmeleri
- Dar ekranda uzun etiketli araç kartı taşması (kart ölçüsü sabit, açıklama
  satırı gerekirse gizlenir) — ekran okuyucu etiketi değişmedi.
- Yeni varsayılan palette altın (#B58A4A) yalnızca dekor; kremde 2.9:1
  olduğundan küçük metinde kullanılmaz (`lib/core/design_system/brand.dart`).
- Bildirim kanalı adı uygulama dilinde.

## Manuel (gerçek cihaz) — yapılmadı, yayın öncesi gerekli
TalkBack ile tam akış, Switch Access, sistem en büyük yazı + ekran
yakınlaştırma, renk körlüğü simülasyonu. Liste: `docs/v3-regression-matrix.md`
(M10–M12).
