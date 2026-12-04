// =====================================================================================
//  HaritaGorunumu.cs
//  ---------------------------------------------------------------------------------
//  Haritayı ve harita üzerindeki her şeyi (sancaklar, hedef halkası, işaretler) yönetir.
//
//  KOORDİNAT SİSTEMİ
//    Bütün haritalar 1536 x 1024 piksel. Oyundaki her nokta (Söğüt, Bursa, İstanbul ...)
//    bu resim üzerindeki piksel konumuyla yazılır: x sağa, y AŞAĞIYA doğru artar.
//    Unity arayüzünde ise y YUKARI doğru artar. Bu yüzden bir noktayı yerleştirirken
//    y değerinin işaretini çeviririz:   Unity konumu = (x, -y)   → Konum() fonksiyonu.
//
//  NESNE AĞACI
//    Gorunum (bu bileşen, RectMask2D ile taşan kısımları gizler)
//      └─ Sahne (1536x1024, ekrana sığacak kadar küçültülür/büyütülür)
//           ├─ Zemin        : şu anki harita
//           ├─ Acilim       : yeni haritanın dairesel maskeyle açıldığı katman
//           ├─ Rumeli       : harita dışındaki Balkan savaşları için işaret
//           ├─ Sancaklar
//           ├─ Isaretler    : harita sorusunda dokunulan yer / doğru bölge
//           ├─ HedefHalkasi : yürüyüşte hedefi gösteren yanıp sönen halkalar
//           └─ (Piyon ve savaş efektleri kendi katmanlarını buraya ekler)
//
//  EKRANA SIĞDIRMA
//    * Bilgisayar / tablet: haritanın TAMAMI görünür ("contain", kenarlarda boşluk kalabilir).
//    * Telefon (geniş-alçak ekran): harita ekran genişliğini doldurur ("cover"), alt-üst
//      kırpılır ve kamera komutanı takip eder. Harita sorularında yine tamamı gösterilir.
// =====================================================================================
using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.UI;

namespace KurulustanFethe
{
    public class HaritaGorunumu : MonoBehaviour, IPointerClickHandler
    {
        public const float W = 1536, H = 1024;
        // Harita dışındaki Balkan savaşlarının yapıldığı nokta (veri dosyasındaki ile aynı)
        public static readonly Vector2 RUMELI = new Vector2(36, 132);

        public RectTransform Sahne { get; private set; }
        RectTransform gorunum;
        Image zemin, yeniHarita, acilimKenari, karartma;
        RectTransform acilimMaskesi, sancakKatmani, isaretKatmani, halkaKok;
        Image[] halkalar = new Image[2];

        /// <summary>Haritaya dokunulunca çağrılır (harita sorusu ve geliştirici modu için). Değer: harita koordinatı.</summary>
        public event Action<Vector2> Tiklandi;

        // ---- kamera durumu ----
        bool kaplama;           // telefon modu (cover)
        bool tamami;            // harita sorusu: tamamını göster
        Vector2 odak = new Vector2(W / 2, H / 2);
        float olcek = 1;        // şu anki büyütme
        Vector2 kayma;          // şu anki kayma (sol-üst köşenin görünüm içindeki yeri)
        float yumusakKalan;     // >0 iken kamera hedefe yumuşakça kayar
        Vector2 sarsinti; float sarsintiGuc, sarsintiKalan;

        // =============================================================== KURULUM
        public static HaritaGorunumu Olustur(RectTransform ebeveyn)
        {
            var rt = Arayuz.Kutu("HaritaGorunumu", ebeveyn);
            var h = rt.gameObject.AddComponent<HaritaGorunumu>();
            h.Kur(rt);
            return h;
        }

        void Kur(RectTransform rt)
        {
            gorunum = rt;
            gorunum.gameObject.AddComponent<RectMask2D>();
            // Tıklamaları yakalamak için görünmez (saydam) bir arka plan
            var tik = gorunum.gameObject.AddComponent<Image>();
            tik.color = new Color(0.08f, 0.05f, 0.02f, 1f); // haritanın kenarındaki boşluk: koyu kahve

            Sahne = Arayuz.Kutu("Sahne", gorunum);
            Sahne.anchorMin = Sahne.anchorMax = new Vector2(0, 1);
            Sahne.pivot = new Vector2(0, 1);           // sol-üst köşe = (0,0) noktası
            Sahne.sizeDelta = new Vector2(W, H);

            zemin = Arayuz.Resim(Sahne, null, Color.white, "Zemin");
            Arayuz.Doldur(zemin.rectTransform);

            // --- dairesel açılma katmanı ---
            acilimMaskesi = Arayuz.Kutu("Acilim", Sahne);
            Arayuz.SolUst(acilimMaskesi, Vector2.zero);
            var maskeResmi = acilimMaskesi.gameObject.AddComponent<Image>();
            maskeResmi.sprite = Varliklar.Daire;
            maskeResmi.raycastTarget = false;
            var maske = acilimMaskesi.gameObject.AddComponent<Mask>();
            maske.showMaskGraphic = false; // daire yalnızca "pencere" olsun, kendisi görünmesin
            yeniHarita = Arayuz.Resim(acilimMaskesi, null, Color.white, "YeniHarita");
            var yh = yeniHarita.rectTransform;
            yh.anchorMin = yh.anchorMax = new Vector2(0.5f, 0.5f); // dairenin merkezine bağlı
            yh.pivot = new Vector2(0, 1);
            yh.sizeDelta = new Vector2(W, H);
            acilimKenari = Arayuz.Resim(Sahne, Varliklar.Halka, new Color(1f, 0.85f, 0.45f, 0.8f), "AcilimKenari");
            Arayuz.SolUst(acilimKenari.rectTransform, Vector2.zero);
            acilimMaskesi.gameObject.SetActive(false);
            acilimKenari.gameObject.SetActive(false);

            // --- Rumeli işareti (haritanın sol üst köşesinde, harita dışı savaşlar için) ---
            var rum = Arayuz.Resim(Sahne, Varliklar.Gorsel("rumeli_isareti"), Color.white, "Rumeli");
            Arayuz.SolUst(rum.rectTransform, new Vector2(112, 85));
            rum.rectTransform.anchoredPosition = Konum(RUMELI) + new Vector2(30, 0);
            var rumYazi = Arayuz.Yazi(rum.transform, "Rumeli", 20, Varliklar.ButonYazisi, TextAnchor.MiddleCenter, true);
            Arayuz.Doldur(rumYazi.rectTransform);
            Arayuz.Golge(rumYazi);

            sancakKatmani = Arayuz.Kutu("Sancaklar", Sahne); Arayuz.Doldur(sancakKatmani);
            isaretKatmani = Arayuz.Kutu("Isaretler", Sahne); Arayuz.Doldur(isaretKatmani);

            // --- hedef halkası: iki halka sırayla büyüyüp söner ---
            halkaKok = Arayuz.Kutu("HedefHalkasi", Sahne);
            Arayuz.SolUst(halkaKok, new Vector2(68, 68));
            halkalar[0] = Arayuz.Resim(halkaKok, Varliklar.Halka, Varliklar.AltinAcik, "Halka1");
            halkalar[1] = Arayuz.Resim(halkaKok, Varliklar.Halka, Varliklar.Renk("#e0482f"), "Halka2");
            foreach (var h in halkalar) Arayuz.Doldur(h.rectTransform);
            halkaKok.gameObject.SetActive(false);

            // --- yenilgide haritayı karartan perde (görünümün tamamını kaplar) ---
            karartma = Arayuz.Renkli(gorunum, new Color(0.1f, 0, 0, 0), "Karartma");
            Arayuz.Doldur(karartma.rectTransform);
            karartma.gameObject.SetActive(false);
        }

        /// <summary>Harita koordinatını (x sağa, y aşağı) Sahne içindeki Unity konumuna çevirir.</summary>
        public static Vector2 Konum(Vector2 p) { return new Vector2(p.x, -p.y); }
        public static Vector2 Konum(Nokta p) { return new Vector2(p.x, -p.y); }

        /// <summary>Sahneye eklenen bir nesneyi harita noktasına yerleştirir.</summary>
        public static void Yerlestir(RectTransform rt, Vector2 haritaNoktasi)
        {
            rt.anchorMin = rt.anchorMax = new Vector2(0, 1);
            rt.anchoredPosition = Konum(haritaNoktasi);
        }

        /// <summary>Efekt ve piyon gibi bileşenlerin kendi katmanlarını açması için.</summary>
        public RectTransform KatmanEkle(string ad)
        {
            var k = Arayuz.Kutu(ad, Sahne);
            Arayuz.Doldur(k);
            // Karartma perdesi Sahne'nin değil görünümün çocuğu olduğu için her zaman üstte kalır.
            return k;
        }

        // =============================================================== HARİTA DEĞİŞTİRME
        /// <summary>Haritayı hemen değiştirir. yol: "Haritalar/osmanli_1326" gibi.</summary>
        public void HaritaKoy(string yol)
        {
            var s = Varliklar.Harita(yol);
            zemin.sprite = s;
            zemin.color = s != null ? Color.white : Varliklar.Parsomen2; // harita yoksa düz parşömen
        }

        /// <summary>Yeni harita, merkezden dışa doğru büyüyen bir daire içinde açılır.
        /// Coroutine'dir: "yield return harita.Ac(...)" ile bitmesi beklenir.</summary>
        public IEnumerator Ac(string yol, Vector2 merkez, float sure)
        {
            var s = Varliklar.Harita(yol);
            if (s == null) { yield break; }
            yeniHarita.sprite = s;
            acilimMaskesi.anchoredPosition = Konum(merkez);
            acilimKenari.rectTransform.anchoredPosition = Konum(merkez);
            // Haritanın sol-üst köşesi (0,0) noktasında kalsın: dairenin merkezine göre ters kaydır
            yeniHarita.rectTransform.anchoredPosition = new Vector2(-merkez.x, merkez.y);
            acilimMaskesi.gameObject.SetActive(true);
            acilimKenari.gameObject.SetActive(true);

            // Dairenin ulaşması gereken en büyük yarıçap: merkezden en uzak köşeye uzaklık
            float enBuyuk = 0;
            foreach (var k in new[] { new Vector2(0, 0), new Vector2(W, 0), new Vector2(0, H), new Vector2(W, H) })
                enBuyuk = Mathf.Max(enBuyuk, Vector2.Distance(k, merkez));
            enBuyuk += 60;

            try
            {
                yield return Animasyon.Gecis(sure, t =>
                {
                    float r = t * enBuyuk;
                    acilimMaskesi.sizeDelta = Vector2.one * r * 2;
                    acilimKenari.rectTransform.sizeDelta = Vector2.one * r * 2.04f;
                    acilimKenari.color = new Color(1f, 0.85f, 0.45f, 0.8f * (1 - t));
                }, Animasyon.YumusakGirisCikis);
            }
            finally
            {
                // Bitince (ya da iptal edilince) yeni haritayı zemine taşı ve maskeyi gizle
                zemin.sprite = s; zemin.color = Color.white;
                acilimMaskesi.gameObject.SetActive(false);
                acilimKenari.gameObject.SetActive(false);
            }
        }

        /// <summary>Açılma animasyonu yarıda kesilirse (ana menüye dönülünce) maskeyi gizler.
        /// Not: Unity bir coroutine'i durdurduğunda "finally" bloklarını her zaman çalıştırmaz;
        /// bu yüzden temizliği ayrıca yapan bir fonksiyon gerekir.</summary>
        public void AcilimiIptalEt()
        {
            acilimMaskesi.gameObject.SetActive(false);
            acilimKenari.gameObject.SetActive(false);
        }

        // =============================================================== HEDEF HALKASI
        public void HalkaGoster(Vector2 p)
        {
            halkaKok.anchoredPosition = Konum(p);
            halkaKok.gameObject.SetActive(true);
        }
        public void HalkaGizle() { halkaKok.gameObject.SetActive(false); }

        // =============================================================== SANCAKLAR
        class Sancak { public RectTransform rt; public string konumAnahtari; public bool buyuk; }
        readonly Dictionary<string, Sancak> sancaklar = new Dictionary<string, Sancak>();

        /// <summary>Fethedilen yere sancak diker. anahtar: durak yılı. Aynı noktadaki eski sancak kaldırılır.</summary>
        public void SancakDik(Vector2 p, string anahtar, bool buyuk = false)
        {
            string konumAnahtari = p.x + "," + p.y;
            foreach (var k in new List<string>(sancaklar.Keys))
                if (sancaklar[k].konumAnahtari == konumAnahtari) { Destroy(sancaklar[k].rt.gameObject); sancaklar.Remove(k); }

            var kok = Arayuz.Kutu("Sancak_" + anahtar, sancakKatmani);
            Yerlestir(kok, p);
            kok.sizeDelta = Vector2.zero;
            // Sancak görseli: direğin dibi (sol-alt) tam noktaya otursun
            var img = Arayuz.Resim(kok, Varliklar.Gorsel("sancak"), Color.white, "Gorsel");
            var irt = img.rectTransform;
            Vector2 boyut = buyuk ? new Vector2(94, 130) : new Vector2(45, 62);
            irt.anchorMin = irt.anchorMax = new Vector2(0.5f, 0.5f);
            irt.pivot = new Vector2(buyuk ? 5f / 94 : 3f / 45, 0); // dönme noktası direğin dibi
            irt.sizeDelta = boyut;
            irt.anchoredPosition = Vector2.zero;
            Arayuz.Golge(img, 3, 0.45f);
            sancaklar[anahtar] = new Sancak { rt = kok, konumAnahtari = konumAnahtari, buyuk = buyuk };

            // Dikilme animasyonu: yerden fırlayıp hafifçe sallanarak yerine oturur
            Animasyon.Baslat(Animasyon.Gecis(0.7f, t =>
            {
                if (irt == null) return;
                float z = Animasyon.Ziplama(t);
                irt.localScale = new Vector3(z, z, 1);
                irt.localRotation = Quaternion.Euler(0, 0, (1 - t) * -25f);
            }));
        }

        /// <summary>Verilen yıllardaki sancakları devirir (toprak kaybedildiğinde).</summary>
        public void SancakDevir(IEnumerable<int> yillar)
        {
            foreach (var y in yillar)
            {
                Sancak s;
                if (!sancaklar.TryGetValue(y.ToString(), out s)) continue;
                sancaklar.Remove(y.ToString());
                var img = s.rt.GetComponentInChildren<Image>();
                var rt = img.rectTransform;
                Animasyon.Baslat(Animasyon.Gecis(0.9f, t =>
                {
                    if (rt == null) return;
                    rt.localRotation = Quaternion.Euler(0, 0, -95 * Animasyon.YumusakGiris(t));
                    img.color = new Color(1, 1, 1, 1 - t);
                }));
                Destroy(s.rt.gameObject, 0.95f);
            }
        }

        /// <summary>Küçük sancakları yavaşça kaldırır (büyük zafer sancağı kalır).
        /// Yeni harita fethedilen yerleri zaten gösterdiği için eski sancaklar gereksizdir.</summary>
        public void SancaklariSoldur()
        {
            foreach (var k in new List<string>(sancaklar.Keys))
            {
                var s = sancaklar[k];
                if (s.buyuk) continue;
                sancaklar.Remove(k);
                var img = s.rt.GetComponentInChildren<Image>();
                Animasyon.Baslat(Animasyon.Gecis(0.7f, t => { if (img != null) img.color = new Color(1, 1, 1, 1 - t); }));
                Destroy(s.rt.gameObject, 0.75f);
            }
        }

        public void SancaklariTemizle()
        {
            Arayuz.Temizle(sancakKatmani);
            sancaklar.Clear();
        }

        // =============================================================== HARİTA SORUSU İŞARETLERİ
        public enum IsaretTuru { Dogru, Yanlis, Cevap }

        /// <summary>Haritaya işaret koyar. Cevap türünde r yarıçaplı doğru bölge ve adı gösterilir.</summary>
        public void Isaretle(Vector2 p, IsaretTuru tur, float r = 0, string etiket = null)
        {
            var kok = Arayuz.Kutu("Isaret", isaretKatmani);
            Yerlestir(kok, p);
            if (tur == IsaretTuru.Cevap)
            {
                kok.sizeDelta = Vector2.one * r * 2;
                var dolgu = Arayuz.Resim(kok, Varliklar.Daire, new Color(0.95f, 0.84f, 0.49f, 0.28f), "Bolge");
                Arayuz.Doldur(dolgu.rectTransform);
                var kenar = Arayuz.Resim(kok, Varliklar.Halka, Varliklar.AltinAcik, "Kenar");
                Arayuz.Doldur(kenar.rectTransform);
                if (!string.IsNullOrEmpty(etiket))
                {
                    var y = Arayuz.Yazi(kok, etiket, 26, Varliklar.AltinAcik, TextAnchor.LowerCenter, true);
                    Arayuz.Yerlestir(y.rectTransform, new Vector2(0.5f, 1), new Vector2(0, 40), new Vector2(420, 40));
                    Arayuz.Kontur(y, new Color(0.15f, 0.08f, 0.02f, 0.95f), 2);
                }
            }
            else
            {
                kok.sizeDelta = new Vector2(30, 30);
                var renk = tur == IsaretTuru.Dogru ? Varliklar.DogruRengi : Varliklar.YanlisRengi;
                var nokta = Arayuz.Resim(kok, Varliklar.Daire, renk, "Nokta");
                Arayuz.Doldur(nokta.rectTransform);
                var halka = Arayuz.Resim(kok, Varliklar.Halka, Color.white, "Halka");
                Arayuz.Doldur(halka.rectTransform, -6);
            }
            // Belirme animasyonu
            Animasyon.Baslat(Animasyon.Gecis(0.35f, t => { if (kok != null) kok.localScale = Vector3.one * Animasyon.Ziplama(t); }));
        }

        public void IsaretleriTemizle() { Arayuz.Temizle(isaretKatmani); }

        // =============================================================== KAMERA
        public void KaplamaModu(bool acik) { kaplama = acik; }
        public bool Kaplama { get { return kaplama; } }

        /// <summary>Kamerayı bir noktaya çevirir (yalnızca telefon modunda etkisi görülür).</summary>
        public void Odakla(Vector2 p, bool yumusak = false)
        {
            odak = p;
            if (yumusak) yumusakKalan = 0.7f;
        }

        /// <summary>Haritanın tamamını göster (harita sorusu).</summary>
        public void TamaminiGoster(bool acik, bool yumusak = false)
        {
            tamami = acik;
            if (yumusak) yumusakKalan = 0.7f;
        }

        /// <summary>Haritayı sarsar (savaş darbeleri). guc: piksel cinsinden genlik.</summary>
        public void Sars(float guc = 8, float sure = 0.4f)
        {
            sarsintiGuc = guc; sarsintiKalan = sure;
        }

        /// <summary>Yenilgide haritayı kırmızımsı karanlığa boğar.</summary>
        public void Karart(bool acik)
        {
            if (!acik) { karartma.gameObject.SetActive(false); return; }
            karartma.gameObject.SetActive(true);
            karartma.transform.SetAsLastSibling();
            Animasyon.Baslat(Animasyon.Gecis(1.4f, t => karartma.color = new Color(0.1f, 0, 0, 0.65f * t)));
        }

        // Ebeveynden büyükse ortalamayıp odak noktasını ortaya getirmeye çalışır (kenarları aşmadan)
        float Kaydir(float gorunen, float boyut, float f, float s)
        {
            if (boyut <= gorunen) return (gorunen - boyut) / 2;
            return Mathf.Min(0, Mathf.Max(gorunen - boyut, gorunen / 2 - f * s));
        }

        void LateUpdate()
        {
            // Her karede ekran boyutuna göre haritanın ölçeğini ve konumunu hesapla
            var r = gorunum.rect;
            if (r.width <= 0 || r.height <= 0) return;
            float sigdir = Mathf.Min(r.width / W, r.height / H);
            float hedefOlcek = kaplama && !tamami ? Mathf.Max(sigdir, Mathf.Min(r.width / W, sigdir * 1.9f)) : sigdir;
            var hedefKayma = new Vector2(Kaydir(r.width, W * hedefOlcek, odak.x, hedefOlcek), Kaydir(r.height, H * hedefOlcek, odak.y, hedefOlcek));

            if (yumusakKalan > 0)
            {
                // Hedefe doğru yumuşakça yaklaş (her karede kalan yolun bir kısmı)
                yumusakKalan -= Time.unscaledDeltaTime;
                float k = 1 - Mathf.Exp(-Time.unscaledDeltaTime * 7f);
                olcek = Mathf.Lerp(olcek, hedefOlcek, k);
                kayma = Vector2.Lerp(kayma, hedefKayma, k);
            }
            else { olcek = hedefOlcek; kayma = hedefKayma; }

            // Sarsıntı: rastgele küçük kaymalar, zamanla azalır
            if (sarsintiKalan > 0)
            {
                sarsintiKalan -= Time.unscaledDeltaTime;
                float g = sarsintiGuc * Mathf.Clamp01(sarsintiKalan / 0.4f);
                sarsinti = new Vector2(UnityEngine.Random.Range(-g, g), UnityEngine.Random.Range(-g, g) * 0.6f);
            }
            else sarsinti = Vector2.zero;

            Sahne.localScale = new Vector3(olcek, olcek, 1);
            Sahne.anchoredPosition = new Vector2(kayma.x, -kayma.y) + sarsinti;

            // Hedef halkalarının nabız gibi atması (1,3 saniyelik döngü, ikinci halka yarım tur geride)
            if (halkaKok.gameObject.activeSelf)
            {
                for (int i = 0; i < 2; i++)
                {
                    float t = Mathf.Repeat(Time.unscaledTime / 1.3f - i * 0.5f, 1f);
                    halkalar[i].rectTransform.localScale = Vector3.one * Mathf.Lerp(0.35f, 1.5f, t);
                    var c = halkalar[i].color; c.a = Mathf.Sin(t * Mathf.PI) * 0.95f; halkalar[i].color = c;
                }
            }
        }

        /// <summary>Ekrandaki bir noktayı (piksel) harita koordinatına çevirir.</summary>
        public Vector2 EkrandanHaritaya(Vector2 ekranNoktasi, Camera kamera)
        {
            Vector2 yerel;
            RectTransformUtility.ScreenPointToLocalPointInRectangle(Sahne, ekranNoktasi, kamera, out yerel);
            return new Vector2(Mathf.Round(yerel.x), Mathf.Round(-yerel.y));
        }

        public void OnPointerClick(PointerEventData e)
        {
            if (Tiklandi != null) Tiklandi(EkrandanHaritaya(e.position, e.pressEventCamera));
        }
    }
}
