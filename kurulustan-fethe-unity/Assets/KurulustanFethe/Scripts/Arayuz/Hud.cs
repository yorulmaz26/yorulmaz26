// =====================================================================================
//  Hud.cs
//  ---------------------------------------------------------------------------------
//  HUD (Heads-Up Display): oyun sırasında haritanın üstünde duran bilgi göstergeleri.
//    * Sol üst plaka : YIL (büyük) ve HÜKÜMDAR
//    * Sağ üst plaka : PUAN, ses düğmesi, menü düğmesi
//    * Üst şerit     : yürüyüş sırasında "1326 – Bursa'ya sefer" yazan kurdele
//    * Zaman çizelgesi (alt): 1299'dan 1453'e bütün duraklar; geçilenler yeşil, kaybedilenler kırmızı
//    * Bilgi kartı   : her fetihten sonra çıkan "1326 – Bursa fethedildi / Hükümdar / Sıradaki" kartı
//    * Harita sorusu çubuğu: "Haritada işaretle: ..." yönergesi
// =====================================================================================
using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

namespace KurulustanFethe
{
    public class Hud : MonoBehaviour
    {
        RectTransform solPlaka, sagPlaka, serit, cizelge, cizelgeDolgu, haritaSoruCubugu;
        Text yilYazisi, hukumdarYazisi, puanYazisi, seritYazisi, haritaSoruYazisi;
        Dugme sesDugmesi, menuDugmesi;
        CanvasGroup ustGrup, seritGrup;
        readonly List<Image> durakIkonlari = new List<Image>();
        readonly List<Text> durakYillari = new List<Text>();
        int simdikiDurak = -1;
        public float CizelgeYuksekligi { get; private set; }

        public event Action MenuIstendi;

        // ---- bilgi kartı ----
        RectTransform kart; CanvasGroup kartGrup;
        Text kartYil, kartOlay, kartHukumdar, kartBilgi, kartSonraki;
        Image kartCubuk; Dugme kartDugme;

        public static Hud Olustur(RectTransform ekran)
        {
            var kok = Arayuz.Kutu("Hud", ekran);
            Arayuz.Doldur(kok);
            var h = kok.gameObject.AddComponent<Hud>();
            h.Kur(kok);
            return h;
        }

        void Kur(RectTransform kok)
        {
            // ---------------- Sol üst: yıl + hükümdar ----------------
            var ust = Arayuz.Kutu("Ust", kok); Arayuz.Doldur(ust);
            ustGrup = Arayuz.Grup(ust.gameObject);
            ustGrup.blocksRaycasts = true;

            var sp = Arayuz.Resim(ust, Varliklar.Gorsel("plaka"), Color.white, "SolPlaka");
            Arayuz.KoseBoyutu(sp, 16);
            solPlaka = sp.rectTransform;
            Arayuz.Yerlestir(solPlaka, new Vector2(0, 1), new Vector2(10, -8), new Vector2(230, 92));
            Arayuz.Golge(sp, 5, 0.5f);
            yilYazisi = Arayuz.Yazi(solPlaka, "1299", 46, Varliklar.Bordo, TextAnchor.MiddleCenter, true);
            Arayuz.Yerlestir(yilYazisi.rectTransform, new Vector2(0.5f, 1), new Vector2(0, -10), new Vector2(210, 48));
            hukumdarYazisi = Arayuz.Yazi(solPlaka, "", 17, Varliklar.Yesil, TextAnchor.MiddleCenter, true);
            Arayuz.Yerlestir(hukumdarYazisi.rectTransform, new Vector2(0.5f, 0), new Vector2(0, 10), new Vector2(214, 28));
            hukumdarYazisi.resizeTextForBestFit = true; hukumdarYazisi.resizeTextMinSize = 11; hukumdarYazisi.resizeTextMaxSize = hukumdarYazisi.fontSize;

            // ---------------- Sağ üst: puan + düğmeler ----------------
            var sg = Arayuz.Resim(ust, Varliklar.Gorsel("plaka"), Color.white, "SagPlaka");
            Arayuz.KoseBoyutu(sg, 16);
            sagPlaka = sg.rectTransform;
            Arayuz.Yerlestir(sagPlaka, new Vector2(1, 1), new Vector2(-10, -8), new Vector2(150, 74));
            Arayuz.Golge(sg, 5, 0.5f);
            var puanBaslik = Arayuz.Yazi(sagPlaka, "PUAN", 14, Varliklar.MurekkepAcik, TextAnchor.MiddleCenter, true);
            Arayuz.Yerlestir(puanBaslik.rectTransform, new Vector2(0.5f, 1), new Vector2(0, -10), new Vector2(140, 20));
            puanYazisi = Arayuz.Yazi(sagPlaka, "0", 32, Varliklar.Bordo, TextAnchor.MiddleCenter, true);
            Arayuz.Yerlestir(puanYazisi.rectTransform, new Vector2(0.5f, 0), new Vector2(0, 8), new Vector2(140, 40));

            menuDugmesi = Arayuz.Dugme(ust, "☰", DugmeTuru.Madalyon, () => { if (MenuIstendi != null) MenuIstendi(); }, 52, 52, 24);
            menuDugmesi.Etiket.font = Varliklar.YaziTipi(); menuDugmesi.Yazi = "Menü"; menuDugmesi.Etiket.fontSize = 13;
            Arayuz.Yerlestir((RectTransform)menuDugmesi.transform, new Vector2(1, 1), new Vector2(-168, -18), new Vector2(56, 56));
            sesDugmesi = Arayuz.Dugme(ust, "Ses", DugmeTuru.Madalyon, SesYoneticisi.SesAcKapa, 56, 56, 13);
            Arayuz.Yerlestir((RectTransform)sesDugmesi.transform, new Vector2(1, 1), new Vector2(-230, -18), new Vector2(56, 56));
            SesYoneticisi.SesDegisti += SesDugmesiniGuncelle;
            SesDugmesiniGuncelle();

            // ---------------- Üst şerit (kurdele) ----------------
            var kurdele = Arayuz.Resim(kok, Varliklar.Gorsel("kurdele"), Color.white, "Serit");
            Arayuz.KoseBoyutu(kurdele, 84);
            serit = kurdele.rectTransform;
            Arayuz.Yerlestir(serit, new Vector2(0.5f, 1), new Vector2(0, -14), new Vector2(560, 62));
            seritGrup = Arayuz.Grup(serit.gameObject);
            seritYazisi = Arayuz.Yazi(serit, "", 25, Varliklar.ButonYazisi, TextAnchor.MiddleCenter, true);
            Arayuz.Doldur(seritYazisi.rectTransform).offsetMin = new Vector2(90, 6);
            seritYazisi.rectTransform.offsetMax = new Vector2(-90, -4);
            seritYazisi.horizontalOverflow = HorizontalWrapMode.Overflow;
            Arayuz.Golge(seritYazisi, 2, 0.8f);
            serit.gameObject.SetActive(false);

            // ---------------- Harita sorusu çubuğu ----------------
            var hsc = Arayuz.Renkli(kok, new Color(0.23f, 0.14f, 0.07f, 0.92f), "HaritaSorusu");
            haritaSoruCubugu = hsc.rectTransform;
            Arayuz.Yerlestir(haritaSoruCubugu, new Vector2(0.5f, 1), new Vector2(0, -10), new Vector2(760, 70));
            Arayuz.Kontur(hsc, Varliklar.Altin, 2);
            haritaSoruYazisi = Arayuz.Yazi(haritaSoruCubugu, "", 21, Varliklar.Parsomen, TextAnchor.MiddleCenter, true);
            Arayuz.Doldur(haritaSoruYazisi.rectTransform, 10);
            haritaSoruCubugu.gameObject.SetActive(false);

            // ---------------- Zaman çizelgesi ----------------
            var cz = Arayuz.Kutu("ZamanCizelgesi", kok);
            cizelge = cz;
            cz.anchorMin = new Vector2(0, 0); cz.anchorMax = new Vector2(1, 0);
            cz.pivot = new Vector2(0.5f, 0);
            var czArka = Arayuz.Renkli(cz, new Color(0.13f, 0.08f, 0.04f, 1), "Arka");
            Arayuz.Doldur(czArka.rectTransform);
            var cubuk = Arayuz.Resim(cz, Varliklar.Gorsel("cizelge_cubuk"), Color.white, "Cubuk");
            Arayuz.KoseBoyutu(cubuk, 48);
            var crt = cubuk.rectTransform;
            crt.anchorMin = new Vector2(0, 0.5f); crt.anchorMax = new Vector2(1, 0.5f);
            crt.offsetMin = new Vector2(8, 0); crt.offsetMax = new Vector2(-8, 0);
            crt.sizeDelta = new Vector2(-16, 30);
            crt.anchoredPosition = new Vector2(0, 8);

            // Dolgu: geçilen kısım altın renginde
            var dolguKok = Arayuz.Kutu("DolguKok", cz);
            dolguKok.anchorMin = new Vector2(0, 0.5f); dolguKok.anchorMax = new Vector2(1, 0.5f);
            dolguKok.offsetMin = new Vector2(56, 0); dolguKok.offsetMax = new Vector2(-56, 0);
            dolguKok.sizeDelta = new Vector2(-112, 6); dolguKok.anchoredPosition = new Vector2(0, 8);
            var dolgu = Arayuz.Renkli(dolguKok, Varliklar.AltinAcik, "Dolgu");
            cizelgeDolgu = dolgu.rectTransform;
            cizelgeDolgu.anchorMin = new Vector2(0, 0); cizelgeDolgu.anchorMax = new Vector2(0, 1);
            cizelgeDolgu.pivot = new Vector2(0, 0.5f);
            cizelgeDolgu.offsetMin = cizelgeDolgu.offsetMax = Vector2.zero;

            // Duraklar: 1299 + her durağın yılı, eşit aralıklarla
            var yillar = new List<int> { Veri.Baslangic != null ? Veri.Baslangic.year : 1299 };
            foreach (var d in Veri.Duraklar) yillar.Add(d.year);
            for (int i = 0; i < yillar.Count; i++)
            {
                float x = yillar.Count > 1 ? (float)i / (yillar.Count - 1) : 0;
                var dk = Arayuz.Kutu("Durak_" + yillar[i], dolguKok);
                dk.anchorMin = dk.anchorMax = new Vector2(x, 0.5f);
                dk.sizeDelta = Vector2.zero;
                var ikon = Arayuz.Resim(dk, Varliklar.Gorsel("durak_bos"), Color.white, "Ikon");
                Arayuz.Yerlestir(ikon.rectTransform, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(22, 22));
                ikon.preserveAspect = true;
                var yy = Arayuz.Yazi(dk, yillar[i].ToString(), 14, Varliklar.Parsomen, TextAnchor.UpperCenter, true);
                Arayuz.Yerlestir(yy.rectTransform, new Vector2(0.5f, 0.5f), new Vector2(0, -24), new Vector2(60, 20));
                Arayuz.Golge(yy, 2, 0.8f);
                durakIkonlari.Add(ikon); durakYillari.Add(yy);
            }

            // ---------------- Bilgi kartı ----------------
            KartKur(kok);
            Boyutlandir(false);
        }

        void SesDugmesiniGuncelle()
        {
            if (sesDugmesi == null) return;
            sesDugmesi.Arka.sprite = Varliklar.Gorsel(SesYoneticisi.Sessiz ? "madalyon_kirmizi" : "madalyon_yesil");
            sesDugmesi.Yazi = SesYoneticisi.Sessiz ? "Kapalı" : "Ses";
        }

        void OnDestroy() { SesYoneticisi.SesDegisti -= SesDugmesiniGuncelle; }

        /// <summary>Telefon (alçak ekran) için daha küçük göstergeler.</summary>
        public void Boyutlandir(bool telefon)
        {
            CizelgeYuksekligi = telefon ? 50 : 66;
            cizelge.sizeDelta = new Vector2(0, CizelgeYuksekligi);
            float o = telefon ? 0.72f : 1f;
            solPlaka.localScale = sagPlaka.localScale = Vector3.one * o;
            ((RectTransform)menuDugmesi.transform).anchoredPosition = new Vector2(-168 * o, -18 * o);
            ((RectTransform)sesDugmesi.transform).anchoredPosition = new Vector2(-230 * o, -18 * o);
            menuDugmesi.transform.localScale = sesDugmesi.transform.localScale = Vector3.one * o;
            serit.localScale = Vector3.one * o;
            // Çizelgede telefonda her ikinci yılı göster (yazılar üst üste binmesin)
            for (int i = 0; i < durakYillari.Count; i++)
                durakYillari[i].gameObject.SetActive(!telefon || i % 2 == 0 || i == durakYillari.Count - 1);
        }

        // =============================================================== GÖSTERGELER
        /// <summary>Oyun sırasında üst göstergeler görünsün mü (menüde gizlenir).</summary>
        public void OyunGostergeleri(bool acik)
        {
            ustGrup.alpha = acik ? 1 : 0;
            ustGrup.blocksRaycasts = acik;
            if (!acik) { SeritGizle(); HaritaSorusu(null); }
        }

        public void Yil(int y) { yilYazisi.text = y.ToString(); }
        public void Hukumdar(string h) { hukumdarYazisi.text = Arayuz.Kacis(h); }

        int gosterilenPuan; Coroutine puanAnimasyonu;
        /// <summary>Puanı yazar. aninda=false ise eski değerden yeniye sayarak artar ve plaka zıplar.</summary>
        public void Puan(int v, bool aninda = false)
        {
            if (puanAnimasyonu != null) Zamanlayici.Ornek.StopCoroutine(puanAnimasyonu);
            if (aninda) { gosterilenPuan = v; puanYazisi.text = v.ToString(); return; }
            int bas = gosterilenPuan;
            puanAnimasyonu = Animasyon.Baslat(Animasyon.Gecis(0.7f, t =>
            {
                gosterilenPuan = Mathf.RoundToInt(Mathf.Lerp(bas, v, t));
                puanYazisi.text = gosterilenPuan.ToString();
                sagPlaka.localScale = Vector3.one * solPlaka.localScale.x * (1 + 0.12f * Mathf.Sin(t * Mathf.PI));
            }));
        }

        public void Serit(string metin)
        {
            seritYazisi.text = Arayuz.Kacis(metin);
            serit.sizeDelta = new Vector2(Mathf.Max(420, seritYazisi.preferredWidth + 200), 62);
            serit.gameObject.SetActive(true);
            Animasyon.Baslat(Animasyon.Gecis(0.4f, t =>
            {
                seritGrup.alpha = t;
                serit.anchoredPosition = new Vector2(0, -14 + 30 * (1 - Animasyon.YumusakCikis(t)));
            }));
        }
        public void SeritGizle() { serit.gameObject.SetActive(false); }

        /// <summary>Harita sorusunda üstte yönerge gösterir; null verilince gizler.</summary>
        public void HaritaSorusu(string soru)
        {
            haritaSoruCubugu.gameObject.SetActive(soru != null);
            if (soru != null)
            {
                haritaSoruYazisi.text = "Haritada işaretle: " + Arayuz.Kacis(soru);
                haritaSoruCubugu.sizeDelta = new Vector2(Mathf.Min(((RectTransform)transform).rect.width - 40, 900), 74);
            }
        }

        // =============================================================== ZAMAN ÇİZELGESİ
        /// <summary>gecilen: bu sıraya kadar (dahil) duraklar geçildi. simdiki: parlayan durak.
        /// ilerleme: yürüyüş sırasında iki durak arasındaki dolgu oranı (0..1).</summary>
        public void Cizelge(int gecilen, int simdiki, float ilerleme = 0)
        {
            simdikiDurak = simdiki;
            for (int i = 0; i < durakIkonlari.Count; i++)
            {
                bool kayip = i > 0 && Veri.Duraklar[i - 1].type == "defeat" && i <= gecilen;
                string ad = i == simdiki ? "durak_simdiki" : kayip ? "durak_kaybedildi" : i <= gecilen ? "durak_gecildi" : "durak_bos";
                durakIkonlari[i].sprite = Varliklar.Gorsel(ad);
                durakIkonlari[i].rectTransform.sizeDelta = i == simdiki ? new Vector2(28, 28) : new Vector2(22, 22);
            }
            int n = durakIkonlari.Count - 1;
            float taban = Mathf.Max(0, gecilen);
            float oran = n > 0 ? (taban + ilerleme * (simdiki > taban ? simdiki - taban : 0)) / n : 0;
            cizelgeDolgu.anchorMax = new Vector2(Mathf.Clamp01(oran), 1);
        }

        void Update()
        {
            // Şimdiki durak ikonu parlayıp söner
            if (simdikiDurak >= 0 && simdikiDurak < durakIkonlari.Count)
            {
                float p = 0.75f + 0.25f * Mathf.Sin(Time.unscaledTime * Mathf.PI / 0.6f);
                durakIkonlari[simdikiDurak].color = new Color(1, 1, 1, p);
                durakIkonlari[simdikiDurak].rectTransform.localScale = Vector3.one * (0.95f + 0.1f * p);
            }
        }

        // =============================================================== BİLGİ KARTI
        void KartKur(RectTransform kok)
        {
            var perde = Arayuz.Renkli(kok, new Color(0, 0, 0, 0.35f), "BilgiKarti");
            kart = perde.rectTransform; Arayuz.Doldur(kart);
            perde.raycastTarget = true;
            kartGrup = Arayuz.Grup(kart.gameObject);

            var k = Arayuz.Resim(kart, Varliklar.Gorsel("parsomen"), Color.white, "Kart");
            var krt = k.rectTransform;
            Arayuz.Yerlestir(krt, new Vector2(0.5f, 0.5f), Vector2.zero, new Vector2(560, 0));
            Arayuz.Kontur(k, new Color(0.36f, 0.21f, 0.09f, 0.8f), 3);
            Arayuz.Golge(k, 10, 0.5f);
            Arayuz.DikeyDuzen(k.gameObject, 6, new RectOffset(34, 34, 22, 24));
            Arayuz.IcerigeSigdir(k.gameObject);

            kartYil = Arayuz.Yazi(krt, "", 54, Varliklar.Bordo, TextAnchor.MiddleCenter, true);
            kartOlay = Arayuz.Yazi(krt, "", 26, Varliklar.Murekkep, TextAnchor.MiddleCenter, true);
            var h = Arayuz.Kutu("HukumdarSatiri", krt);
            Arayuz.YatayDuzen(h.gameObject, 6);
            var hb = Arayuz.Yazi(h, "Hükümdar:", 19, Varliklar.MurekkepAcik, TextAnchor.MiddleRight, false, true);
            kartHukumdar = Arayuz.Yazi(h, "", 21, Varliklar.Yesil, TextAnchor.MiddleLeft, true);
            hb.horizontalOverflow = kartHukumdar.horizontalOverflow = HorizontalWrapMode.Overflow;
            kartBilgi = Arayuz.Yazi(krt, "", 19, Varliklar.Murekkep, TextAnchor.MiddleCenter, false, true);
            var cizgi = Arayuz.Renkli(krt, new Color(0.36f, 0.21f, 0.09f, 0.3f), "Cizgi");
            Arayuz.Boyut(cizgi.gameObject, -1, 2);
            kartSonraki = Arayuz.Yazi(krt, "", 19, Varliklar.MurekkepAcik, TextAnchor.MiddleCenter);

            var cubukKok = Arayuz.Renkli(krt, new Color(0.36f, 0.21f, 0.09f, 0.18f), "SureCubugu");
            Arayuz.Boyut(cubukKok.gameObject, -1, 6);
            kartCubuk = Arayuz.Renkli(cubukKok.transform, Varliklar.Altin, "Dolgu");
            var kc = kartCubuk.rectTransform;
            kc.anchorMin = Vector2.zero; kc.anchorMax = new Vector2(0, 1); kc.offsetMin = kc.offsetMax = Vector2.zero;

            var dk = Arayuz.Kutu("DugmeSatiri", krt);
            Arayuz.YatayDuzen(dk.gameObject, 0);
            kartDugme = Arayuz.Dugme(dk, "Devam", DugmeTuru.Yesil, null, 200, 66, 22);
            kart.gameObject.SetActive(false);
        }

        static string DurumMetni(Durak s)
        {
            switch (s.type)
            {
                case "peace": return s.place + " barış yoluyla Osmanlı topraklarına katıldı";
                case "defeat": return s.place + " – ağır yenilgi";
                case "interlude": return s.place;
                default: return s.place + " fethedildi";
            }
        }

        /// <summary>Durak bilgi kartını gösterir; "Devam"a basılınca ya da süre dolunca kapanır.</summary>
        public IEnumerator BilgiKarti(Durak s, Durak sonraki, float saniye)
        {
            kartYil.text = s.year.ToString();
            kartOlay.text = Arayuz.Kacis(DurumMetni(s));
            kartOlay.color = s.type == "defeat" ? Varliklar.Kirmizi : Varliklar.Murekkep;
            kartHukumdar.text = Arayuz.Kacis(s.ruler);
            kartBilgi.gameObject.SetActive(s.type == "interlude");
            kartBilgi.text = Arayuz.Kacis(s.info);
            kartSonraki.text = sonraki != null ? "Sıradaki: <b>" + sonraki.year + " – " + Arayuz.Kacis(sonraki.YuruyusYazisi) + "</b>" : "";
            kart.gameObject.SetActive(true);
            kart.SetAsLastSibling();

            bool basildi = false;
            kartDugme.Buton.onClick.RemoveAllListeners();
            kartDugme.Tiklama(() => basildi = true);
            kartDugme.Etkin = true;

            yield return Animasyon.Gecis(0.25f, t => { kartGrup.alpha = t; kart.GetChild(0).localScale = Vector3.one * Mathf.Lerp(0.9f, 1, t); });
            float t0 = Time.time;
            while (!basildi)
            {
                float t = (Time.time - t0) / saniye;
                kartCubuk.rectTransform.anchorMax = new Vector2(Mathf.Clamp01(t), 1);
                if (t >= 1) break;
                if (Girdi.Basildi(Tus.Enter)) { SesYoneticisi.Cal("click"); break; }
                yield return null;
            }
            yield return Animasyon.Gecis(0.25f, t => kartGrup.alpha = 1 - t);
            kart.gameObject.SetActive(false);
        }

        public void KartiGizle() { kart.gameObject.SetActive(false); }
    }
}
