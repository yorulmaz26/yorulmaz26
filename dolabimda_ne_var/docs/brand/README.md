# ClosetNexa marka varlıkları

Kaynak: kullanıcının onayladığı "ClosetNexa Claude Hazır Görsel Paketi".
`source/` içindeki dosyalar **değiştirilmeden** saklanır; diğer tüm varlıklar
bunlardan türetilir (oran korunur, esnetme yok, yeni logo üretilmez).

| Kaynak | Türetilen | Not |
|---|---|---|
| `closetnexa_icon_orijinal_1254.png` | Android uyarlanabilir simge (ön plan, monokrom, eski tip), iOS AppIcon, Android 12+ açılış simgesi, Android ≤11 / iOS açılış görseli | Askı + gardırop-telefon sanatı, kelime markası olmadan; krem `#F9EFE4` zemin. Ön plan 108dp tuvalin %50 yüksekliğinde → daire/squircle/kare maskelerde kesilmez. Altın çerçeve ve koyu köşeler tam kare/maske uyumu için krem ile değiştirildi. |
| `closetnexa_icon_orijinal_1254.png` | `docs/store/icon_512.png` | Kelime markası korunur, tam kare krem zemin. |
| `closetnexa_marka_logo_1536x1024.png` | `assets/branding/closetnexa_logo.jpg` (1200x800), `docs/store/feature_graphic_1024x500.png` | Destek ekranında 3:2 oranla. Öne çıkan görselde logo yükseklikte sığdırılır, yanlar aynı görselin bulanık kopyası. |
| `closetnexa_splash_1024x1536.png` | `assets/branding/closetnexa_splash.jpg` | Flutter açılışında `BoxFit.contain`; slogan ve şirket adı yerelleştirilmiş canlı metin. Ek bekleme yok. |

Renkler (`lib/core/design_system/brand.dart`, nötr/varsayılan palet):
krem `#FAF6EE`, antrasit `#302D2A`, altın `#B58A4A` (yalnızca dekor; kremde
2.9:1 olduğundan küçük metinde kullanılmaz), taupe `#B8A79A`. Kadın/erkek
paletleri değişmedi.
