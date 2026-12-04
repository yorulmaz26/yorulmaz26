// =====================================================================================
//  Varliklar.cs
//  ---------------------------------------------------------------------------------
//  "Varlık" (asset): oyunun kullandığı görseller, yazı tipleri ve renkler.
//  Bu sınıf hepsini TEK bir yerden verir; böylece diğer kodlar dosya adlarıyla uğraşmaz:
//
//      Image.sprite = Varliklar.Gorsel("sancak");
//      Text.font    = Varliklar.YaziTipi(kalin: true);
//
//  Neden Resources klasörü?
//    Unity'de "Assets/.../Resources" adlı klasörlerdeki dosyalar oyun içinden adıyla
//    yüklenebilir (Resources.Load). Böylece sahneye elle sürükleyip bırakma gerekmez;
//    proje kopyalanıp "Play" tuşuna basıldığında her şey kendiliğinden bulunur.
//
//  Neden görseller Texture2D olarak yüklenip Sprite'a çevriliyor?
//    Unity bir PNG'yi "Sprite" olarak görebilmek için içe aktarma (import) ayarının
//    "Sprite (2D and UI)" olmasını ister. Proje yeni kopyalandığında bu ayar henüz
//    yapılmamış olabilir. Texture2D ise HER durumda yüklenir. Biz de Texture2D'yi
//    yükleyip Sprite.Create ile kendimiz Sprite yapıyoruz. (Editor/GorselAyarlari.cs
//    yine de ayarları düzeltir: mipmap kapalı, boyut sınırı 4096 vb.)
//
//  "9 dilim" (9-slice) nedir?
//    Plaka, kurdele, rulo gibi süslü çerçeveler esnetilince köşeleri bozulmasın diye
//    görsel 9 parçaya bölünür: köşeler sabit kalır, kenarlar ve orta esner.
//    Sprite.Create'e verilen "border" (kenar payı) bu bölmeyi tanımlar.
// =====================================================================================
using System.Collections.Generic;
using UnityEngine;

namespace KurulustanFethe
{
    public static class Varliklar
    {
        // ------------------------------------------------------------------ RENKLER
        // Web sürümündeki CSS renkleriyle aynı tutuldu (style.css :root bölümü).
        public static readonly Color Murekkep     = Renk("#3b2412");  // koyu kahve yazı rengi
        public static readonly Color MurekkepAcik = Renk("#5c3c1f");
        public static readonly Color Parsomen     = Renk("#f1e2bf");  // açık parşömen
        public static readonly Color Parsomen2    = Renk("#e3c995");
        public static readonly Color Altin        = Renk("#c9a043");
        public static readonly Color AltinAcik    = Renk("#f3d77d");
        public static readonly Color Yesil        = Renk("#1d6b3c");
        public static readonly Color YesilAcik    = Renk("#2f9a58");
        public static readonly Color Kirmizi      = Renk("#9e1b1b");
        public static readonly Color KirmiziAcik  = Renk("#c8302f");
        public static readonly Color Bordo        = Renk("#5a1a0e");  // yıl yazısı
        public static readonly Color Ahsap        = Renk("#5b3518");
        public static readonly Color ButonYazisi  = Renk("#fff4d4");

        /// <summary>"#rrggbb" biçimindeki renk kodunu Unity Color'a çevirir.</summary>
        public static Color Renk(string hex)
        {
            Color c;
            return ColorUtility.TryParseHtmlString(hex, out c) ? c : Color.magenta;
        }

        // Renk körü modu açıkken yeşil yerine mavi, kırmızı yerine turuncu kullanılır.
        public static bool RenkKoru;
        public static Color DogruRengi { get { return RenkKoru ? Renk("#1f5fbf") : Renk("#1b7a3f"); } }
        public static Color YanlisRengi { get { return RenkKoru ? Renk("#d9730d") : Renk("#b01d1d"); } }

        // ------------------------------------------------------------------ YAZI TİPLERİ
        static Font normal, kalin, italik;

        /// <summary>EB Garamond yazı tipini verir (Türkçe harflerin hepsi vardır).
        /// Dosya bulunamazsa Unity'nin yerleşik yazı tipine düşer ki oyun yine çalışsın.</summary>
        public static Font YaziTipi(bool kalinMi = false, bool italikMi = false)
        {
            if (normal == null)
            {
                normal = Resources.Load<Font>("Yazitipi/EBGaramond-400-normal");
                kalin = Resources.Load<Font>("Yazitipi/EBGaramond-700-normal");
                italik = Resources.Load<Font>("Yazitipi/EBGaramond-400-italic");
                if (normal == null) normal = YedekYaziTipi();
                if (kalin == null) kalin = normal;
                if (italik == null) italik = normal;
            }
            return italikMi ? italik : kalinMi ? kalin : normal;
        }

        static Font YedekYaziTipi()
        {
            // Unity 2022.2 ve sonrasında yerleşik yazı tipinin adı "LegacyRuntime.ttf", öncesinde "Arial.ttf".
            Font f = null;
            try { f = Resources.GetBuiltinResource<Font>("LegacyRuntime.ttf"); } catch { }
            if (f == null) { try { f = Resources.GetBuiltinResource<Font>("Arial.ttf"); } catch { } }
            return f;
        }

        // ------------------------------------------------------------------ GÖRSELLER
        /// <summary>9 dilimli görsellerin kenar payları. Değerler görselin ORİJİNAL
        /// piksel boyutuna göredir (sol, alt, sağ, üst) – web sürümündeki border-image değerleri.</summary>
        class Dilim { public float ow, oh; public Vector4 kenar; public Dilim(float ow, float oh, float sol, float alt, float sag, float ust) { this.ow = ow; this.oh = oh; kenar = new Vector4(sol, alt, sag, ust); } }

        static readonly Dictionary<string, Dilim> DILIMLER = new Dictionary<string, Dilim>
        {
            { "plaka",         new Dilim(600, 385, 66, 66, 66, 66) },     // HUD plakası: dört köşe sabit
            { "kurdele",       new Dilim(1000, 183, 200, 0, 200, 0) },    // üst şerit: çatallı uçlar sabit
            { "rulo",          new Dilim(1000, 81, 150, 0, 150, 0) },     // ferman rulosu: tokmaklar sabit
            { "cizelge_cubuk", new Dilim(1600, 133, 200, 0, 200, 0) },    // zaman çizelgesi çubuğu
        };

        // Aynı görseli tekrar tekrar yüklememek için önbellek (cache)
        static readonly Dictionary<string, Sprite> onbellek = new Dictionary<string, Sprite>();

        /// <summary>Resources/Gorseller klasöründeki bir görseli Sprite olarak verir.
        /// ad: uzantısız dosya adı (ör. "sancak", "parsomen").</summary>
        public static Sprite Gorsel(string ad)
        {
            return SpriteYukle("Gorseller/" + ad, ad);
        }

        /// <summary>Resources/Haritalar klasöründeki bir haritayı verir (ör. "Haritalar/osmanli_1326").</summary>
        public static Sprite Harita(string yol)
        {
            return SpriteYukle(yol, null);
        }

        static Sprite SpriteYukle(string yol, string dilimAdi)
        {
            Sprite s;
            if (onbellek.TryGetValue(yol, out s)) return s;

            var tex = Resources.Load<Texture2D>(yol);
            if (tex == null)
            {
                Debug.LogWarning("Görsel bulunamadı: Resources/" + yol);
                onbellek[yol] = null;
                return null;
            }
            // Kenarların yumuşak görünmesi için "Bilinear" süzme, kenarda tekrar etmesin diye "Clamp"
            tex.filterMode = FilterMode.Bilinear;
            tex.wrapMode = TextureWrapMode.Clamp;

            Vector4 kenar = Vector4.zero;
            Dilim d;
            if (dilimAdi != null && DILIMLER.TryGetValue(dilimAdi, out d))
            {
                // Unity görseli küçültmüş olabilir (ör. 4096 sınırı); kenar paylarını orantılı çeviriyoruz.
                float kx = tex.width / d.ow, ky = tex.height / d.oh;
                kenar = new Vector4(d.kenar.x * kx, d.kenar.y * ky, d.kenar.z * kx, d.kenar.w * ky);
            }
            // pixelsPerUnit = 100 (Unity varsayılanı). Arayüzde boyutu RectTransform belirlediği için önemi yok.
            s = Sprite.Create(tex, new Rect(0, 0, tex.width, tex.height), new Vector2(0.5f, 0.5f), 100f, 0, SpriteMeshType.FullRect, kenar);
            s.name = yol;
            onbellek[yol] = s;
            return s;
        }

        /// <summary>Görselin en/boy oranı (genişlik / yükseklik). Görsel yoksa 1.</summary>
        public static float Oran(Sprite s)
        {
            return s == null ? 1f : s.rect.width / s.rect.height;
        }

        // ------------------------------------------------------------------ KODLA ÇİZİLEN GÖRSELLER
        // Daire, halka ve parıltı gibi basit şekiller için ayrı PNG dosyası gerekmez:
        // piksel piksel hesaplanıp bir kez üretilir.

        static Sprite beyaz, daire, halka, parilti, yumusakDaire, duman;

        /// <summary>Düz beyaz kare (renkli dikdörtgenler, karartma perdesi vb. için).</summary>
        public static Sprite Beyaz
        {
            get
            {
                if (beyaz == null) beyaz = Uret(8, (x, y) => 1f, "beyaz");
                return beyaz;
            }
        }

        /// <summary>Kenarı keskin dolu daire (harita maskesi, noktalar).</summary>
        public static Sprite Daire
        {
            get
            {
                if (daire == null) daire = Uret(256, (x, y) => Mathf.Clamp01((1f - Uzak(x, y)) * 128f), "daire");
                return daire;
            }
        }

        /// <summary>İnce halka (hedef halkası, fetih şok dalgası).</summary>
        public static Sprite Halka
        {
            get
            {
                if (halka == null) halka = Uret(256, (x, y) =>
                {
                    float r = Uzak(x, y);                               // merkezden uzaklık (0 merkez, 1 kenar)
                    return Mathf.Clamp01(1f - Mathf.Abs(r - 0.88f) * 14f); // 0.88 civarında parlak bir bant
                }, "halka");
                return halka;
            }
        }

        /// <summary>Merkezi parlak, kenara doğru sönen ışık (kıvılcım, alev, parıltı).</summary>
        public static Sprite Parilti
        {
            get
            {
                if (parilti == null) parilti = Uret(128, (x, y) => { float r = 1f - Uzak(x, y); return Mathf.Clamp01(r * r); }, "parilti");
                return parilti;
            }
        }

        /// <summary>Kenarı yumuşak daire (gölge, toz bulutu).</summary>
        public static Sprite YumusakDaire
        {
            get
            {
                if (yumusakDaire == null) yumusakDaire = Uret(128, (x, y) => Mathf.SmoothStep(0f, 1f, Mathf.Clamp01((1f - Uzak(x, y)) * 2.2f)), "yumusak");
                return yumusakDaire;
            }
        }

        /// <summary>Düzensiz kenarlı duman bulutu.</summary>
        public static Sprite Duman
        {
            get
            {
                if (duman == null) duman = Uret(128, (x, y) =>
                {
                    float r = Uzak(x, y);
                    float aci = Mathf.Atan2(y - 0.5f, x - 0.5f);
                    // kenarı dalgalı yapmak için açıya göre değişen yarıçap
                    float sinir = 0.75f + 0.12f * Mathf.Sin(aci * 5f) + 0.08f * Mathf.Sin(aci * 9f + 1.3f);
                    return Mathf.SmoothStep(0f, 1f, Mathf.Clamp01((sinir - r) * 3f)) * 0.9f;
                }, "duman");
                return duman;
            }
        }

        // (x, y) 0..1 aralığında; dairenin merkezine göre normalleştirilmiş uzaklık (kenarda 1)
        static float Uzak(float x, float y)
        {
            float dx = x - 0.5f, dy = y - 0.5f;
            return Mathf.Sqrt(dx * dx + dy * dy) * 2f;
        }

        /// <summary>Verilen formüle göre beyaz renkli, saydamlığı değişen bir doku üretir.
        /// formul(x, y) -> 0 (tam saydam) ile 1 (tam opak) arasında bir değer döndürür.</summary>
        static Sprite Uret(int boyut, System.Func<float, float, float> formul, string ad)
        {
            var tex = new Texture2D(boyut, boyut, TextureFormat.RGBA32, false);
            tex.wrapMode = TextureWrapMode.Clamp;
            tex.filterMode = FilterMode.Bilinear;
            var pikseller = new Color32[boyut * boyut];
            for (int y = 0; y < boyut; y++)
                for (int x = 0; x < boyut; x++)
                {
                    float a = formul((x + 0.5f) / boyut, (y + 0.5f) / boyut);
                    pikseller[y * boyut + x] = new Color32(255, 255, 255, (byte)(Mathf.Clamp01(a) * 255));
                }
            tex.SetPixels32(pikseller);
            tex.Apply();
            var s = Sprite.Create(tex, new Rect(0, 0, boyut, boyut), new Vector2(0.5f, 0.5f), 100f);
            s.name = ad;
            return s;
        }
    }
}
