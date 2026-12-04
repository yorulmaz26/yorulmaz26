// =====================================================================================
//  Arayuz.cs
//  ---------------------------------------------------------------------------------
//  Bu oyunda bütün ekranlar (menü, ferman, bilgi kartı, ayarlar ...) KOD İLE kurulur.
//  Sahneye elle düğme sürüklemek yerine burada küçük "fabrika" fonksiyonları vardır:
//
//      var d = Arayuz.Dugme(ebeveyn, "Oyna", DugmeTuru.Yesil, () => OyunuBaslat());
//      var y = Arayuz.Yazi(ebeveyn, "Merhaba", 24, Varliklar.Murekkep);
//
//  Bunun iki faydası var:
//    1) Proje herhangi bir Unity sürümüne kopyalandığında sahne/prefab bağlantıları
//       kopmaz; "Play" tuşuna basmak yeter.
//    2) Öğrenciler her ekranın nasıl kurulduğunu kodu okuyarak adım adım görebilir.
//
//  UNITY ARAYÜZ (UGUI) TEMEL KAVRAMLARI
//    * Canvas        : bütün arayüzün çizildiği tuval.
//    * RectTransform : her arayüz nesnesinin konumu ve boyutu. "anchor" (çapa) değerleri
//                      nesnenin ebeveynin hangi noktasına bağlı olduğunu söyler:
//                      (0,0) sol-alt köşe, (1,1) sağ-üst köşe, (0.5,0.5) orta.
//    * Image / Text  : görsel ve yazı bileşenleri.
//    * Button        : tıklanabilir bileşen; onClick olayına fonksiyon eklenir.
//    * LayoutGroup   : çocukları alt alta (Vertical) ya da yan yana (Horizontal) dizer.
// =====================================================================================
using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

namespace KurulustanFethe
{
    public enum DugmeTuru { Yesil, Kirmizi, Duz, Madalyon }

    public static class Arayuz
    {
        // ------------------------------------------------------------------ TEMEL NESNE
        /// <summary>RectTransform'u olan boş bir arayüz nesnesi oluşturur.</summary>
        public static RectTransform Kutu(string ad, Transform ebeveyn)
        {
            var go = new GameObject(ad, typeof(RectTransform));
            // "Katman" (layer) 5 = UI. Kameralar ve tıklama algılama bu katmanı arayüz olarak tanır.
            go.layer = 5;
            var rt = (RectTransform)go.transform;
            if (ebeveyn != null) rt.SetParent(ebeveyn, false); // false: dünya konumunu koruma, yerel değerleri kullan
            return rt;
        }

        /// <summary>Nesneyi ebeveyninin tamamını kaplayacak şekilde gerer (kenar boşluğu verilebilir).</summary>
        public static RectTransform Doldur(RectTransform rt, float bosluk = 0)
        {
            rt.anchorMin = Vector2.zero;
            rt.anchorMax = Vector2.one;
            rt.offsetMin = new Vector2(bosluk, bosluk);
            rt.offsetMax = new Vector2(-bosluk, -bosluk);
            return rt;
        }

        /// <summary>Nesneyi ebeveyninde bir noktaya (çapa) bağlayıp boyutunu verir.
        /// cap: (0.5,0.5) orta, (0.5,1) üst-orta, (0,0) sol-alt ... konum: çapaya göre kayma.</summary>
        public static RectTransform Yerlestir(RectTransform rt, Vector2 cap, Vector2 konum, Vector2 boyut)
        {
            rt.anchorMin = rt.anchorMax = cap;
            rt.pivot = cap;
            rt.anchoredPosition = konum;
            rt.sizeDelta = boyut;
            return rt;
        }

        /// <summary>Harita gibi "sol-üst köşe (0,0)" mantığıyla çalışan katmanlarda kullanılır.</summary>
        public static RectTransform SolUst(RectTransform rt, Vector2 boyut)
        {
            rt.anchorMin = rt.anchorMax = new Vector2(0, 1);
            rt.pivot = new Vector2(0.5f, 0.5f);
            rt.sizeDelta = boyut;
            return rt;
        }

        // ------------------------------------------------------------------ GÖRSEL
        public static Image Resim(Transform ebeveyn, Sprite sprite, Color? renk = null, string ad = "Resim")
        {
            var rt = Kutu(ad, ebeveyn);
            var img = rt.gameObject.AddComponent<Image>();
            img.sprite = sprite;
            img.color = renk ?? Color.white;
            // Görsel 9 dilimliyse (kenar payı varsa) "Sliced" çiz: köşeler bozulmadan esnesin
            if (sprite != null && sprite.border != Vector4.zero) img.type = Image.Type.Sliced;
            img.raycastTarget = false; // yalnızca düğmeler tıklamayı yakalasın
            return img;
        }

        /// <summary>Düz renkli dikdörtgen (perde, çizgi, arka plan).</summary>
        public static Image Renkli(Transform ebeveyn, Color renk, string ad = "Renk")
        {
            return Resim(ebeveyn, Varliklar.Beyaz, renk, ad);
        }

        /// <summary>9 dilimli görselin köşe boyutunu ayarlar. ekranKenari: köşenin ekranda kaç birim görüneceği.</summary>
        public static void KoseBoyutu(Image img, float ekranKenari)
        {
            if (img.sprite == null) return;
            float k = Mathf.Max(img.sprite.border.x, img.sprite.border.y, img.sprite.border.z, img.sprite.border.w);
            if (k <= 0) return;
            // pixelsPerUnitMultiplier: büyüdükçe köşeler küçülür. Sprite 100 ppu, Canvas 100 referans piksel.
            img.pixelsPerUnitMultiplier = k / ekranKenari;
        }

        // ------------------------------------------------------------------ YAZI
        /// <summary>Yazı oluşturur. Zengin metin açıktır: &lt;b&gt;kalın&lt;/b&gt;, &lt;i&gt;eğik&lt;/i&gt;, &lt;color=#..&gt; kullanılabilir.</summary>
        public static Text Yazi(Transform ebeveyn, string metin, int boyut, Color renk,
            TextAnchor hiza = TextAnchor.MiddleCenter, bool kalin = false, bool italik = false, string ad = "Yazi")
        {
            var rt = Kutu(ad, ebeveyn);
            var t = rt.gameObject.AddComponent<Text>();
            t.font = Varliklar.YaziTipi(kalin, italik);
            t.text = metin;
            t.fontSize = Mathf.RoundToInt(boyut * YaziCarpani);
            yazilar.Add(new KeyValuePair<Text, int>(t, boyut)); // yazı boyutu ayarı değişince güncellenebilsin
            t.color = renk;
            t.alignment = hiza;
            t.supportRichText = true;
            t.horizontalOverflow = HorizontalWrapMode.Wrap;   // satır sonunda alta geç
            t.verticalOverflow = VerticalWrapMode.Overflow;   // kutudan taşarsa yine de göster
            t.lineSpacing = 1.05f;
            t.raycastTarget = false;
            return t;
        }

        /// <summary>Ayarlar ekranındaki "Yazı boyutu" seçeneği: 1 = normal, 1.15 = büyük, 1.3 = çok büyük.
        /// Yeni oluşturulan bütün yazılar bu çarpanla büyütülür.</summary>
        public static float YaziCarpani = 1f;

        // Oluşturulan bütün yazılar ve asıl (çarpansız) boyutları
        static readonly List<KeyValuePair<Text, int>> yazilar = new List<KeyValuePair<Text, int>>();

        /// <summary>Yazı boyutu çarpanını değiştirir ve EKRANDAKİ bütün yazılara uygular.</summary>
        public static void YaziCarpaniniUygula(float carpan)
        {
            YaziCarpani = carpan;
            yazilar.RemoveAll(k => k.Key == null); // silinmiş yazıları listeden at
            foreach (var k in yazilar)
            {
                int yeni = Mathf.RoundToInt(k.Value * carpan);
                k.Key.fontSize = yeni;
                if (k.Key.resizeTextForBestFit) k.Key.resizeTextMaxSize = yeni;
            }
        }

        /// <summary>Yazıya koyu gölge ekler (harita üzerindeki yazılar okunaklı olsun diye).</summary>
        public static void Golge(Graphic g, float uzaklik = 2f, float koyuluk = 0.75f)
        {
            var s = g.gameObject.AddComponent<Shadow>();
            s.effectColor = new Color(0, 0, 0, koyuluk);
            s.effectDistance = new Vector2(uzaklik * 0.5f, -uzaklik);
        }

        /// <summary>Yazının çevresine kontur (dış çizgi) ekler.</summary>
        public static void Kontur(Graphic g, Color renk, float kalinlik = 2f)
        {
            var o = g.gameObject.AddComponent<Outline>();
            o.effectColor = renk;
            o.effectDistance = new Vector2(kalinlik, -kalinlik);
        }

        // ------------------------------------------------------------------ DÜĞME
        /// <summary>Görsel düğme oluşturur. Yeşil/kırmızı düğmeler web sürümündeki plaka görselleridir.</summary>
        public static Dugme Dugme(Transform ebeveyn, string etiket, DugmeTuru tur, UnityAction tiklaninca,
            float genislik = 230, float yukseklik = 74, int yaziBoyutu = 21)
        {
            var rt = Kutu("Dugme_" + etiket, ebeveyn);
            rt.sizeDelta = new Vector2(genislik, yukseklik);
            var d = rt.gameObject.AddComponent<Dugme>();
            d.Kur(etiket, tur, yaziBoyutu);
            if (tiklaninca != null) d.Tiklama(tiklaninca);
            // Düzen grubunun (LayoutGroup) içinde de bu boyutu korusun
            Boyut(rt.gameObject, genislik, yukseklik);
            return d;
        }

        // ------------------------------------------------------------------ YAZI GİRİŞİ
        /// <summary>Tek satırlık yazı kutusu (öğrenci adı, cevap).</summary>
        public static InputField Giris(Transform ebeveyn, string yerTutucu, int boyut = 22, float genislik = 360, float yukseklik = 54)
        {
            var rt = Kutu("Giris", ebeveyn);
            rt.sizeDelta = new Vector2(genislik, yukseklik);
            var arka = rt.gameObject.AddComponent<Image>();
            arka.sprite = Varliklar.Beyaz;
            arka.color = new Color(1f, 0.99f, 0.94f, 0.85f);
            var kenar = rt.gameObject.AddComponent<Outline>();
            kenar.effectColor = new Color(0.43f, 0.27f, 0.12f, 0.7f);
            kenar.effectDistance = new Vector2(2, -2);

            var alan = rt.gameObject.AddComponent<InputField>();
            alan.targetGraphic = arka;

            // Yazının gösterildiği iç alan (kenarlardan 12 birim içeride)
            var yazi = Yazi(rt, "", boyut, Renk1F());
            Doldur(yazi.rectTransform, 0).offsetMin = new Vector2(14, 4);
            yazi.rectTransform.offsetMax = new Vector2(-14, -4);
            yazi.alignment = TextAnchor.MiddleLeft;
            yazi.supportRichText = false; // öğrencinin yazdığı "<" gibi işaretler biçim kodu sanılmasın
            yazi.horizontalOverflow = HorizontalWrapMode.Overflow;

            var ipucu = Yazi(rt, yerTutucu, boyut, new Color(0.36f, 0.24f, 0.12f, 0.55f), TextAnchor.MiddleLeft, false, true, "YerTutucu");
            Doldur(ipucu.rectTransform).offsetMin = new Vector2(14, 4);
            ipucu.rectTransform.offsetMax = new Vector2(-14, -4);

            alan.textComponent = yazi;
            alan.placeholder = ipucu;
            alan.caretColor = Varliklar.Kirmizi;
            alan.caretWidth = 2;
            alan.selectionColor = new Color(0.79f, 0.63f, 0.26f, 0.5f);
            alan.lineType = InputField.LineType.SingleLine;
            Boyut(rt.gameObject, genislik, yukseklik);
            return alan;
        }
        static Color Renk1F() { return Varliklar.Renk("#1f1208"); }

        // ------------------------------------------------------------------ DÜZEN (LAYOUT)
        /// <summary>Çocukları alt alta dizer. hizalama: çocukların kutu içinde nereye toplanacağı.</summary>
        public static VerticalLayoutGroup DikeyDuzen(GameObject go, float aralik, RectOffset dolgu = null,
            TextAnchor hizalama = TextAnchor.UpperCenter, bool genisligiDoldur = true)
        {
            var v = go.AddComponent<VerticalLayoutGroup>();
            v.spacing = aralik;
            v.padding = dolgu ?? new RectOffset(0, 0, 0, 0);
            v.childAlignment = hizalama;
            v.childControlWidth = genisligiDoldur;   // çocukların genişliğini düzen belirlesin
            v.childControlHeight = true;             // yüksekliği de (yazı uzunluğuna göre)
            v.childForceExpandWidth = genisligiDoldur;
            v.childForceExpandHeight = false;
            return v;
        }

        /// <summary>Çocukları yan yana dizer.</summary>
        public static HorizontalLayoutGroup YatayDuzen(GameObject go, float aralik, TextAnchor hizalama = TextAnchor.MiddleCenter)
        {
            var h = go.AddComponent<HorizontalLayoutGroup>();
            h.spacing = aralik;
            h.childAlignment = hizalama;
            h.childControlWidth = true;
            h.childControlHeight = true;
            h.childForceExpandWidth = false;
            h.childForceExpandHeight = false;
            return h;
        }

        /// <summary>Kutunun yüksekliğini içeriğine göre kendiliğinden ayarlar.</summary>
        public static ContentSizeFitter IcerigeSigdir(GameObject go, bool dikey = true, bool yatay = false)
        {
            var f = go.AddComponent<ContentSizeFitter>();
            f.verticalFit = dikey ? ContentSizeFitter.FitMode.PreferredSize : ContentSizeFitter.FitMode.Unconstrained;
            f.horizontalFit = yatay ? ContentSizeFitter.FitMode.PreferredSize : ContentSizeFitter.FitMode.Unconstrained;
            return f;
        }

        /// <summary>Düzen grubunun içindeki bir nesnenin istenen boyutu. -1 verilen değer değiştirilmez.</summary>
        public static LayoutElement Boyut(GameObject go, float genislik = -1, float yukseklik = -1, float esneGenislik = -1)
        {
            var le = go.GetComponent<LayoutElement>();
            if (le == null) le = go.AddComponent<LayoutElement>();
            if (genislik >= 0) { le.preferredWidth = genislik; le.minWidth = Mathf.Min(genislik, 120); }
            if (yukseklik >= 0) { le.preferredHeight = yukseklik; le.minHeight = yukseklik; }
            if (esneGenislik >= 0) le.flexibleWidth = esneGenislik;
            return le;
        }

        /// <summary>Kaydırılabilir liste. Dönen "icerik" kutusuna eklenen her şey alt alta dizilir;
        /// içerik kutudan uzunsa fare tekerleği / parmakla kaydırılır.</summary>
        public static ScrollRect Kaydirma(Transform ebeveyn, out RectTransform icerik, float aralik = 10)
        {
            var rt = Kutu("Kaydirma", ebeveyn);
            var sr = rt.gameObject.AddComponent<ScrollRect>();
            // Tıklama/sürükleme algılansın diye görünmez bir arka plan
            var arka = rt.gameObject.AddComponent<Image>();
            arka.color = new Color(0, 0, 0, 0);

            var pencere = Kutu("Pencere", rt);
            Doldur(pencere);
            pencere.gameObject.AddComponent<RectMask2D>(); // dışarı taşan kısmı gizler

            icerik = Kutu("Icerik", pencere);
            icerik.anchorMin = new Vector2(0, 1);
            icerik.anchorMax = new Vector2(1, 1);
            icerik.pivot = new Vector2(0.5f, 1);
            icerik.sizeDelta = Vector2.zero;
            DikeyDuzen(icerik.gameObject, aralik, new RectOffset(6, 18, 6, 12));
            IcerigeSigdir(icerik.gameObject);

            sr.viewport = pencere;
            sr.content = icerik;
            sr.horizontal = false;
            sr.vertical = true;
            sr.movementType = ScrollRect.MovementType.Clamped;
            sr.scrollSensitivity = 30;
            sr.inertia = true;

            // İnce kaydırma çubuğu
            var cubukRt = Kutu("Cubuk", rt);
            cubukRt.anchorMin = new Vector2(1, 0); cubukRt.anchorMax = Vector2.one;
            cubukRt.pivot = new Vector2(1, 0.5f);
            cubukRt.sizeDelta = new Vector2(8, 0);
            var cubukArka = cubukRt.gameObject.AddComponent<Image>();
            cubukArka.color = new Color(0.36f, 0.24f, 0.12f, 0.15f);
            var tutamak = Kutu("Tutamak", cubukRt);
            Doldur(tutamak);
            var tImg = tutamak.gameObject.AddComponent<Image>();
            tImg.color = new Color(0.36f, 0.24f, 0.12f, 0.55f);
            var sb = cubukRt.gameObject.AddComponent<Scrollbar>();
            sb.handleRect = tutamak;
            sb.targetGraphic = tImg;
            sb.direction = Scrollbar.Direction.BottomToTop;
            sr.verticalScrollbar = sb;
            sr.verticalScrollbarVisibility = ScrollRect.ScrollbarVisibility.AutoHideAndExpandViewport;
            return sr;
        }

        /// <summary>Bir kutunun bütün çocuklarını siler (liste yenilenirken).</summary>
        public static void Temizle(Transform t)
        {
            for (int i = t.childCount - 1; i >= 0; i--) UnityEngine.Object.Destroy(t.GetChild(i).gameObject);
        }

        /// <summary>Nesneye saydamlık kontrolü (CanvasGroup) ekler ya da var olanı verir.</summary>
        public static CanvasGroup Grup(GameObject go)
        {
            var g = go.GetComponent<CanvasGroup>();
            return g != null ? g : go.AddComponent<CanvasGroup>();
        }

        /// <summary>"<", ">" gibi işaretlerin zengin metin kodu sanılmasını önler.</summary>
        public static string Kacis(string s)
        {
            if (string.IsNullOrEmpty(s)) return "";
            return s.Replace("<", "‹").Replace(">", "›");
        }

        /// <summary>Rengi zengin metin koduna çevirir: &lt;color=#rrggbb&gt;</summary>
        public static string RenkKodu(Color c) { return "#" + ColorUtility.ToHtmlStringRGB(c); }
    }

    // =================================================================================
    //  Dugme: görsel + yazıdan oluşan, basılınca hafifçe küçülen düğme bileşeni.
    // =================================================================================
    public class Dugme : MonoBehaviour, UnityEngine.EventSystems.IPointerDownHandler, UnityEngine.EventSystems.IPointerUpHandler
    {
        public Button Buton;
        public Image Arka;
        public Text Etiket;
        DugmeTuru tur;

        public void Kur(string etiket, DugmeTuru tur, int yaziBoyutu)
        {
            Arka = gameObject.AddComponent<Image>();
            Buton = gameObject.AddComponent<Button>();
            Buton.targetGraphic = Arka;
            // Üzerine gelince biraz parlasın, basılınca biraz kararsın, pasifken soluk olsun
            var renkler = Buton.colors;
            renkler.normalColor = Color.white;
            renkler.highlightedColor = new Color(1.1f, 1.1f, 1.1f);
            renkler.pressedColor = new Color(0.85f, 0.85f, 0.85f);
            renkler.selectedColor = new Color(1.08f, 1.08f, 1.0f);
            renkler.disabledColor = new Color(0.6f, 0.6f, 0.6f, 0.8f);
            renkler.colorMultiplier = 1.15f;
            Buton.colors = renkler;

            Etiket = Arayuz.Yazi(transform, etiket, yaziBoyutu, Varliklar.ButonYazisi, TextAnchor.MiddleCenter, true, false, "Etiket");
            Arayuz.Doldur(Etiket.rectTransform).offsetMin = new Vector2(18, 6);
            Etiket.rectTransform.offsetMax = new Vector2(-18, -4);
            Etiket.resizeTextForBestFit = true;  // uzun yazı düğmeye sığmazsa küçülsün
            Etiket.resizeTextMinSize = 12;
            Etiket.resizeTextMaxSize = Etiket.fontSize;
            Arayuz.Golge(Etiket, 2, 0.75f);
            Tur(tur);
        }

        /// <summary>Düğmenin görünümünü değiştirir (ör. yeşil → kırmızı).</summary>
        public void Tur(DugmeTuru yeni)
        {
            tur = yeni;
            switch (tur)
            {
                case DugmeTuru.Yesil: Arka.sprite = Varliklar.Gorsel("buton_yesil"); Arka.color = Color.white; break;
                case DugmeTuru.Kirmizi: Arka.sprite = Varliklar.Gorsel("buton_kirmizi"); Arka.color = Color.white; break;
                case DugmeTuru.Madalyon: Arka.sprite = Varliklar.Gorsel("madalyon_yesil"); Arka.color = Color.white; break;
                default:
                    // Düz düğme: açık parşömen zemin + kahverengi yazı (şıklar, sekmeler)
                    Arka.sprite = Varliklar.Beyaz;
                    Arka.color = new Color(1f, 0.97f, 0.88f, 0.8f);
                    Etiket.color = Varliklar.Murekkep;
                    var g = Etiket.GetComponent<Shadow>(); if (g != null) g.enabled = false;
                    if (GetComponent<Outline>() == null)
                    {
                        var o = gameObject.AddComponent<Outline>();
                        o.effectColor = new Color(0.43f, 0.27f, 0.12f, 0.55f);
                        o.effectDistance = new Vector2(2, -2);
                    }
                    break;
            }
            Arka.type = Image.Type.Simple;
        }

        public DugmeTuru Turu { get { return tur; } }

        public void Tiklama(UnityAction f)
        {
            Buton.onClick.AddListener(() => { SesYoneticisi.Cal("click"); f(); });
        }

        public string Yazi { get { return Etiket.text; } set { Etiket.text = value; } }
        public bool Etkin { get { return Buton.interactable; } set { Buton.interactable = value; } }

        // Basılınca küçülme efekti (web'deki .btn:active { transform: scale(.96) })
        public void OnPointerDown(UnityEngine.EventSystems.PointerEventData e) { if (Buton.interactable) transform.localScale = Vector3.one * 0.96f; }
        public void OnPointerUp(UnityEngine.EventSystems.PointerEventData e) { transform.localScale = Vector3.one; }
    }

    // =================================================================================
    //  Animasyon: zamana yayılan değişimler (tween) ve yumuşatma eğrileri.
    //  Unity'de zamana yayılan işler "Coroutine" ile yapılır: IEnumerator döndüren bir
    //  fonksiyon, "yield return null" dediği yerde bir kare bekler ve kaldığı yerden sürer.
    // =================================================================================
    public static class Animasyon
    {
        /// <summary>0..1 arası "t" değerini sure saniye boyunca artırır ve her karede adim(t) çağırır.
        /// egri verilirse t önce o eğriden geçirilir (yavaş başla-hızlan-yavaşla vb.).</summary>
        public static IEnumerator Gecis(float sure, Action<float> adim, Func<float, float> egri = null)
        {
            float t0 = Time.unscaledTime;
            while (true)
            {
                float t = sure <= 0 ? 1 : Mathf.Clamp01((Time.unscaledTime - t0) / sure);
                adim(egri != null ? egri(t) : t);
                if (t >= 1) yield break;
                yield return null;
            }
        }

        /// <summary>Zamanlayıcı üzerinde bağımsız çalışan (beklenmeyen) bir animasyon başlatır.
        /// Örneğin puan sayacı ya da sancak dikme gibi "ateşle ve unut" efektleri için.</summary>
        public static Coroutine Baslat(IEnumerator is_)
        {
            return Zamanlayici.Ornek.StartCoroutine(is_);
        }

        /// <summary>Belli bir süre sonra bir işi yapar.</summary>
        public static Coroutine Sonra(float saniye, Action f)
        {
            return Baslat(SonraIs(saniye, f));
        }
        static IEnumerator SonraIs(float s, Action f) { yield return new WaitForSecondsRealtime(s); f(); }

        /// <summary>Nesneyi süre sonunda yok eder.</summary>
        public static void Yoket(GameObject go, float saniye)
        {
            UnityEngine.Object.Destroy(go, saniye);
        }

        // ---- yumuşatma eğrileri (easing). Hepsi 0→0 ve 1→1 değerini verir. ----
        public static float Dogrusal(float t) { return t; }
        public static float YumusakGirisCikis(float t) { return t < 0.5f ? 2 * t * t : 1 - Mathf.Pow(-2 * t + 2, 2) / 2; }
        public static float YumusakCikis(float t) { return 1 - (1 - t) * (1 - t) * (1 - t); }
        public static float YumusakGiris(float t) { return t * t * t; }
        /// <summary>Hedefi biraz aşıp geri gelen "zıplama" (web'deki cubic-bezier(.2,1.6,.4,1)).</summary>
        public static float Ziplama(float t)
        {
            const float c1 = 2.2f, c3 = c1 + 1f;
            return 1 + c3 * Mathf.Pow(t - 1, 3) + c1 * Mathf.Pow(t - 1, 2);
        }
    }

    /// <summary>Animasyonları çalıştıran, sahneler arasında yok olmayan gizli nesne.</summary>
    public class Zamanlayici : MonoBehaviour
    {
        static Zamanlayici ornek;
        public static Zamanlayici Ornek
        {
            get
            {
                if (ornek == null)
                {
                    var go = new GameObject("Zamanlayici");
                    DontDestroyOnLoad(go);
                    ornek = go.AddComponent<Zamanlayici>();
                }
                return ornek;
            }
        }
    }
}
